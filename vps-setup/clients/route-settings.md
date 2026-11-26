# Настройка правил маршрутизации

## Файлы баз

Используются наборы `geosite.dat` от проекта [roscomvpn-geosite](https://github.com/hydraponique/roscomvpn-geosite) и `geoip.dat` от проекта [roscomvpn-geoip](https://github.com/hydraponique/roscomvpn-geoip).

| Файл          | Основная ссылка                                                                                  | Зеркало (jsDelivr)                                                                    |
| ------------- | ------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| `geosite.dat` | [GitHub](https://github.com/hydraponique/roscomvpn-geosite/releases/latest/download/geosite.dat) | [CDN](https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/geosite.dat) |
| `geoip.dat`   | [GitHub](https://github.com/hydraponique/roscomvpn-geoip/releases/latest/download/geoip.dat)     | [CDN](https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geoip/release/geoip.dat)     |

## Правила

[routing-client-rules.json](routing-client-rules.json)

Логика правил (сверху вниз):

1. **Block** — реклама, телеметрия Windows, торренты.
2. **Geoip Direct** — локальные и «прямые» IP.
3. **Direct** — российские и whitelist-домены, сервисы Microsoft/Apple, игровые платформы, зоны `.ru`, `.kz`, `.su`, `.рф`.
4. **dns** — UDP-запросы к публичным DNS-серверам идут через прокси.
5. **Proxy** — Google Play, GitHub, YouTube, Telegram.

`domainStrategy` = `IPifNonMatch`

## DNS

`VPN DNS (только IPv4/v6)` = `77.88.8.8`

## Клиенты для разных платформ

1. v2rayNG - Android
2. v2box - Android
3. v2rayN - Win/Linux

## Ссылки

[Маршрутизация RoscomVPN](https://4pda.to/forum/index.php?showtopic=1033788&st=3480#entry143004415)