# План ручной части и записи видео

## 1. Проверка подключения и каталога

```bash
yc config list
yc resource-manager folder list
```

Показать персональный каталог `student-myurkov`, folder-id и зону `ru-central1-a`.

## 2. Создание сети и ВМ вручную

Создано:

- VPC-сеть `hw-network`;
- подсеть `hw-subnet`, CIDR `10.10.0.0/24`, зона `ru-central1-a`;
- Security Group `hw-sg`;
- правила TCP 22 для SSH и TCP 8080 для code-server;
- прерываемая ВМ с параметрами из задания: `standard-v3`, 2 vCPU, 20% CPU, 2 ГБ RAM, диск 15 ГБ network-hdd.

Проверка ресурсов:

```bash
yc vpc network list
yc vpc subnet list
yc vpc security-group get hw-sg
yc compute instance list
```

## 3. SSH-алиас

В `~/.ssh/config` добавлена секция с актуальным IP ВМ:

```sshconfig
Host yc-hw1
    HostName 51.250.71.253
    User zhmikhail
    IdentityFile ~/.ssh/id_rsa
    IdentitiesOnly yes
```

Показать подключение:

```bash
ssh yc-hw1
whoami
hostname
cat /etc/os-release
```

## 4. code-server

На ВМ установить code-server, создать `~/.config/code-server/config.yaml` с `auth: password`, включить сервис и автозапуск:

```bash
systemctl --user enable --now code-server
loginctl enable-linger "$USER"
systemctl --user status code-server
```

Открыть `http://<PUBLIC_IP>:8080`, показать авторизацию паролем.

Проверить сохранение и автозапуск:

```bash
sudo reboot
ssh yc-hw1
systemctl --user status code-server
```

## 5. Финальная демонстрация

Показать `terraform plan`, затем после демонстрации выполнить:

```bash
terraform destroy
```

Не хранить в репозитории пароль, `*.tfstate`, `.terraform/` и JSON-ключи.
