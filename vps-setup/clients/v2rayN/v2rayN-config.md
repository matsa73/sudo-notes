# v2rayN

## 1. Версия и обновление

- v2rayN 7.25.6 используется и на Windows 11, и на Linux;
- Обновление `Xray-core` осуществляется штатными средствами (`Help` → `Check Update`);
- Версия `Xray-core` должна быть синхронизирована с версией `Xray-core` на сервере - 26.11.9.

## 2. Обновление `geoip.dat` и `geosite.dat`

В 7.25.6 есть штатное поле под свой источник: `Settings` → `Option Settings` → `v2rayN settings` → `Geo files source (optional)`. Один URL-шаблон на оба файла, `https://github.com/hydraponique/roscomvpn-{0}/releases/latest/download/{0}.dat` (`{0}` подставляется как `geoip`/`geosite`). Но есть баг — обновление через `Help` → `Check Update` скачивает файлы в каталог загрузки, а в рабочий каталог не перемещает. Поэтому рабочий путь — свой скрипт, который скачает файлы `geosite.dat` и `geoip.dat` по прямой ссылке и подменит файлы в рабочем каталоге.

### Windows

[update-geo.ps1](update-geo.ps1) - скрипт должен лежать в рабочем каталоге, т.к. он определяется по расположению самого .ps1-файла.

Чтобы выполнить скрипт PowerShell необходимо изменить политику их запуска. В данном случае только для одного раза (без изменения глобальных настроек системы):

```powershell
powershell -ExecutionPolicy Bypass -File .\update-geo.ps1
```

`.../v2rayN/guiTemps/` - каталог загрузки файлов обновлений
`.../v2rayN/bin/` - рабочий каталог `geosite.dat` и `geoip.dat`

### Linux

[update-geo.sh](update-geo.sh)

- Исполнять от обычного пользователя, без sudo — `sudo` подменяет `$HOME` на домашний каталог `root`, и файлы улетают не туда;
- На Linux скрипту нужны права на исполнение: `chmod +x update-geo.sh`, дальше запуск `./update-geo.sh`.

`~/.local/share/v2rayN/guiTemps` - каталог загрузки файлов обновлений
`~/.local/share/v2rayN/bin/` - рабочий каталог `geosite.dat` и `geoip.dat`

#### Автообновление

Поскольку скрипт принципиально должен выполняться от обычного пользователя (а не от root), логичнее не system-юниты в `/etc/systemd/system/`, а user-юниты — так не придётся прописывать `User=` и городить пути через `%h`, который в system-юнитах не раскрывается.

1. Создать ~/.config/systemd/user/xray-geo-update.service:

    ```ini
    [Unit]
    Description=Update geoip.dat and geosite.dat for v2rayN

    [Service]
    Type=oneshot
    ExecStart=%h/.local/share/v2rayN/bin/update-geo.sh
    ```

2. Создать ~/.config/systemd/user/xray-geo-update.timer:

    ```ini
    [Unit]
    Description=Daily update of v2rayN geo databases

    [Timer]
    OnCalendar=daily
    RandomizedDelaySec=30m
    Persistent=true

    [Install]
    WantedBy=timers.target
    ```

3. Активация

    ```bash
    systemctl --user daemon-reload
    systemctl --user enable --now xray-geo-update.timer
    ```

    Чтобы таймер срабатывал, даже если пользователь не залогинен в сессию:

    ```bash
    loginctl enable-linger $USER
    ```

4. Проверка статуса и логов

    ```bash
    systemctl --user list-timers xray-geo-update.timer
    journalctl --user -u xray-geo-update.service
    ```

    `Persistent=true` в таймере гарантирует, что если машина была выключена в момент планового запуска, обновление выполнится сразу после следующей загрузки, а не будет ждать следующего `OnCalendar`.

## 3. Правила маршрутизации

- `Settings` → `Routing Settings` → `Add` → импортировать правила в формате JSON из буфера обмена → сделать набор активным.
- `domainStrategy`: `IPIfNonMatch` (указывается внутри самого набора правил при его создании).

Подробное описание самих правил (`Block`/`Direct`/`Proxy`), таблица источников geo-файлов и готовый JSON для импорта — см. [route-settings.md](/vps-setup/clients/route-settings.md) и [routing-client-rules.json](/vps-setup/clients/routing-client-rules.json).

## 4. DNS

`Settings` → `DNS Settings`

- Domestic DNS: `77.88.8.8`
- Bootstrap DNS: `77.88.8.8`

## 5. Режимы System Proxy

- `Clear system proxy` — при каждом запуске/перезапуске ядра принудительно сбрасывает системный прокси Windows в «выключено». Используется, когда прокси вам не нужен системно (например, настраиваете его только в конкретном приложении/браузере вручную);
- `Set system proxy` (он же `«Auto configure system proxy`) — при каждом запуске/перезапуске ядра принудительно прописывает системный прокси Windows на локальный порт v2rayN. Самый простой вариант «из коробки»: весь софт, который слушает системные настройки прокси (большинство браузеров, часть приложений), пойдёт через туннель;
- `Do not change system proxy` — v2rayN вообще не трогает системные настройки прокси при старте/рестарте: что было выставлено (вами вручную, другой программой или ранее) — то и остаётся. Сам v2rayN при этом всё равно поднимает локальный прокси на заданном порту, просто не прописывает его в Windows автоматически;
- `PAC mode` — системный прокси выставляется не напрямую на адрес:порт, а через PAC-скрипт (автоконфигурация). Браузер/ОС запрашивает у PAC-файла для каждого адреса: идти напрямую или через прокси. Правила PAC обычно генерируются на основе того же `geosite.dat` (по категориям доменов). Работает только там, где клиент поддерживает PAC (не все приложения это умеют, в отличие от обычного system proxy);
- `TUN` — создаёт в системе виртуальный сетевой адаптер и заворачивает через него весь IP-трафик на уровне ОС, а не только то, что явно обращается к системному прокси. Единственный режим, который перехватывает трафик приложений, игнорирующих системные настройки прокси (многие нативные/консольные программы, некоторые игры и т.п.). Требует прав администратора и отдельного совместимого ядра (sing-box/Xray с TUN-инбаундом).

## 6. Порт для локального прокси

v2rayN поднимает один локальный порт (по умолчанию `10808`), который работает одновременно и как SOCKS5, и как HTTP(S)-прокси (тип inbound — `mixed`). Поэтому в любом приложении можно указывать `127.0.0.1:10808` что для SOCKS5, что для HTTP — заводить отдельные порты не нужно.
