<p align="center"><img src="icon/icon_1024.png" width="180" alt="GamePing"></p>

# GamePing

[Русский](README.md) · **English**

A free macOS menu bar app that removes ping spikes in online games (for example, Tanks Blitz).

**Why ping spikes.** Macs run AWDL (Apple Wireless Direct Link, the wireless link behind AirDrop, Handoff and Sidecar). About every half second it briefly retunes Wi-Fi, and your in-game ping jumps by 30–100 ms. GamePing turns AWDL off while you play and turns it back on when the game closes.

**macOS 13 or later, Apple Silicon and Intel.**

## Installation

1. Download `GamePing-macOS-universal.zip` from the [latest release](../../releases/latest).
2. Unzip it and move `GamePing.app` to the Applications folder.
3. First launch: right-click the app → Open → Open.
   If macOS blocks it: System Settings → Privacy & Security → Open Anyway.
4. A tank icon appears in the menu bar. Click it → "One-time setup needed…". The command is copied for you: paste it into Terminal, press Enter and type your Mac password. You only do this once.

## Usage

- **Green tank** — AWDL is off, ready to play. **Grey tank** — AWDL is on, AirDrop works.
- Tanks Blitz is already on the list: start the game and AWDL turns off, close it and AWDL turns back on.
- Your own games: menu → "Add app…" or "Add from running apps".
- "Turn AWDL off" — turn it off by hand, without a game.
- "Launch at login" — start GamePing automatically.

While AWDL is off, AirDrop, Handoff, Sidecar and AirPlay screen mirroring do not work. Everything turns back on when you quit GamePing.

## Security

- The app makes no network connections and collects nothing.
- The one-time setup adds `/etc/sudoers.d/gameping-awdl`. It allows exactly two commands without a password: `ifconfig awdl0 down` and `ifconfig awdl0 up`. Nothing else.
- To remove the permission: `sudo rm /etc/sudoers.d/gameping-awdl`.

## Building from source

Requires Xcode Command Line Tools.

```bash
./build.sh            # build build/GamePing.app
./build.sh --install  # build and install to /Applications
```

All the code is in one file, `main.swift`.

## License

MIT.

---

## More from PROXED SERVICE

Found it useful? Give it a ⭐ so others can find it too. We also make:

- ⛊ **PROXED FREEDOM** — internet without borders: messengers, video and websites just work on your phone, computer and TV. [Bot](https://t.me/proxed_vpn_bot) · [Website](https://web.hotcloud.space)
- 🪼 **TELEGRAM PROXY** — Telegram opens again and works fast, one tap to connect. [Bot](https://t.me/proxed_service_bot) · [Website](https://tgpanel.hotcloud.space)
- 🖥 **PROXED CLEAN TV** — removes ads from Android TV and Google TV. [Website](https://cleantv.hotcloud.space)
- 🆓 **[Zapret2Mac](https://github.com/ProxedService/zapret2-mac)** — another free Mac app.

All projects: [github.com/ProxedService](https://github.com/ProxedService)
