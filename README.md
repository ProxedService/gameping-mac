<p align="center"><img src="icon/icon_1024.png" width="180" alt="GamePing"></p>

# GamePing

**Русский** · [English](README.en.md)

> Free macOS menu bar app that removes ping spikes in online games by turning off AWDL (AirDrop) while you play. [Read in English →](README.en.md)

Бесплатная программа для Mac, которая убирает скачки пинга в онлайн-играх (например, Tanks Blitz).

**Почему пинг скачет.** На Mac работает AWDL (беспроводная связь для AirDrop, Handoff и «Коляски»). Каждые полсекунды он на мгновение перестраивает Wi-Fi, и в игре пинг прыгает на 30–100 мс. GamePing выключает AWDL, пока вы играете, и включает обратно, когда игра закрыта.

**macOS 13 и новее, Apple Silicon и Intel.**

## Установка

1. Скачайте `GamePing-macOS-universal.zip` из [последнего выпуска](../../releases/latest).
2. Распакуйте и перенесите `GamePing.app` в папку «Программы».
3. Первый запуск: правый клик по приложению → «Открыть» → «Открыть».
   Если macOS не даёт: «Системные настройки» → «Конфиденциальность и безопасность» → «Всё равно открыть».
4. В верхней строке появится танк. Нажмите его → «Нужна разовая настройка…». Команда скопируется сама: вставьте её в Терминал, нажмите Enter и введите пароль от Mac. Это нужно один раз.

## Как пользоваться

- **Зелёный танк** — AWDL выключен, можно играть. **Серый** — AWDL включён, AirDrop работает.
- Tanks Blitz уже в списке: запустили игру — AWDL выключился, закрыли — включился.
- Свои игры: меню → «Добавить приложение…» или «Добавить из запущенных».
- «Выключить AWDL» — выключить вручную, без игры.
- «Запускать при входе в систему» — программа стартует сама после включения Mac.

Пока AWDL выключен, не работают AirDrop, Handoff, «Коляска» и повтор экрана на Apple TV. После выхода из GamePing всё включается обратно.

## Безопасность

- Программа не ходит в интернет и ничего не собирает.
- Разовая настройка добавляет файл `/etc/sudoers.d/gameping-awdl`. Он разрешает ровно две команды без пароля: `ifconfig awdl0 down` и `ifconfig awdl0 up`. Больше ничего.
- Удалить разрешение: `sudo rm /etc/sudoers.d/gameping-awdl`.

## Сборка из исходников

Нужны Xcode Command Line Tools.

```bash
./build.sh            # собрать build/GamePing.app
./build.sh --install  # собрать и поставить в /Applications
```

Весь код — один файл `main.swift`.

## Лицензия

MIT.

---

## Другие проекты PROXED SERVICE

Пригодилась программа? Поставьте ⭐ — так её найдут другие. А ещё у нас есть:

- ⛊ **PROXED FREEDOM** — интернет без границ: мессенджеры, видео и сайты работают как надо на телефоне, компьютере и ТВ. [Бот](https://t.me/proxed_vpn_bot) · [Сайт](https://web.hotcloud.space)
- 🪼 **TELEGRAM PROXY** — Telegram снова открывается и работает быстро, подключение в одно нажатие. [Бот](https://t.me/proxed_service_bot) · [Сайт](https://tgpanel.hotcloud.space)
- 🖥 **PROXED CLEAN TV** — убирает рекламу с телевизора Android TV и Google TV. [Сайт](https://cleantv.hotcloud.space)
- 🆓 **[Zapret2Mac](https://github.com/ProxedService/zapret2-mac)** — ещё одна бесплатная программа для Mac.

Все проекты: [github.com/ProxedService](https://github.com/ProxedService)
