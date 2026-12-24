#!/usr/bin/env python3
import json
import os
import shutil
import signal
import threading
import time
from pathlib import Path

from fastapi import FastAPI, Response
from pydantic import BaseModel
import requests
import uvicorn

BUFFER = Path('/opt/logbroker/buffer')
CLICKHOUSE = os.environ.get('CLICKHOUSE_URL', 'http://127.0.0.1:8123')
STOP = threading.Event()
app = FastAPI()

class LogEntry(BaseModel):
    message: str
    level: str = 'INFO'

def write_buffer(entry: dict) -> None:
    BUFFER.mkdir(parents=True, exist_ok=True)
    name = BUFFER / f'{time.time_ns()}.jsonl.tmp'
    final = name.with_suffix('')
    with name.open('w') as stream:
        stream.write(json.dumps(entry, ensure_ascii=False) + '\n')
        stream.flush()
        os.fsync(stream.fileno())
    name.rename(final)

def flush_once() -> None:
    files = sorted(BUFFER.glob('*.jsonl'))
    if not files:
        return
    rows = []
    for path in files:
        rows.extend(path.read_text().splitlines())
    if not rows:
        return
    query = 'INSERT INTO default.logs FORMAT JSONEachRow'
    response = requests.post(CLICKHOUSE, params={'query': query}, data='\n'.join(rows), timeout=10)
    response.raise_for_status()
    for path in files:
        path.unlink(missing_ok=True)

def worker() -> None:
    while not STOP.is_set():
        try:
            flush_once()
        except Exception as exc:
            print(f'flush failed: {exc}', flush=True)
        STOP.wait(1.0)

@app.get('/healthcheck')
def healthcheck():
    return {'status': 'ok'}

@app.get('/show_create_table')
def show_create_table():
    return Response(content='CREATE TABLE default.logs (ts DateTime, level String, message String) ENGINE=MergeTree ORDER BY ts')

@app.post('/write_log', status_code=200)
def write_log(entry: LogEntry):
    write_buffer({'ts': int(time.time()), 'level': entry.level, 'message': entry.message})
    return {'status': 'buffered'}

@app.on_event('startup')
def startup():
    threading.Thread(target=worker, daemon=True).start()

@app.on_event('shutdown')
def shutdown():
    STOP.set()
    flush_once()

if __name__ == '__main__':
    uvicorn.run(app, host='0.0.0.0', port=8080)
