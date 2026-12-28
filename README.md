<p align="center"><img src="icon/icon_1024.png" width="180" alt="GamePing"></p>

# GamePing

**English** · [🇷🇺 Русский](README.ru.md)

> 🇷🇺 **Описание на русском языке: [README.ru.md](README.ru.md)**

A free macOS menu bar app that removes ping spikes in online games (for example, Tanks Blitz).

**Why ping spikes.** Macs run AWDL (Apple Wireless Direct Link, the wireless link behind AirDrop, Handoff and Sidecar). About every half second it briefly retunes Wi-Fi, and your in-game ping jumps by 30–100 ms. GamePing **automatically** turns AWDL off when you start a game and back on when the game closes. No clicking needed.

**Mac only:** macOS 13 or later, Apple Silicon and Intel. It does not run on Windows and is not needed there: Windows has no AWDL, so it has no such ping spikes.

## Installation

1. Download `GamePing-macOS-universal.zip` from the [latest release](../../releases/latest).
2. Unzip it and move `GamePing.app` to the Applications folder.
3. First launch: right-click the app → Open → Open.
   If macOS blocks it: System Settings → Privacy & Security → Open Anyway.
4. A tank icon appears in the menu bar. Click it → "One-time setup needed…". The command is copied for you: paste it into Terminal, press Enter and type your Mac password. You only do this once.

## How it works

**Everything is automatic — you never need to turn anything on or off.** Set it up once, and GamePing just sits in the menu bar.

1. GamePing watches which apps are running on your Mac.
2. As soon as you open a game from the list (Tanks Blitz is already there), it turns AWDL off. The tank in the menu bar turns **green** — ready to play.
3. While the game is open, GamePing checks AWDL every 2 seconds. macOS sometimes turns it back on by itself (for example, when an iPhone is nearby), and GamePing immediately turns it off again.
4. Close the game and GamePing turns AWDL back on. The tank turns **grey**, and AirDrop and Handoff work again.
5. Even if AWDL was turned off by something other than GamePing, it is turned back on after the game, so your Mac is never left "broken".

**To forget about the app completely**, enable "Launch at login" in its menu. GamePing will then start with your Mac and react to every game.

## Menu

| Item | What it does |
|---|---|
| Top line | Current state: "AWDL is off — game mode" or "AWDL is on — AirDrop works". If a listed game is running, its name is shown |
| One-time setup needed… | Shown until the permission is set up. Copies the Terminal command (see Installation, step 4) |
| Turn AWDL off / Turn AWDL on | Manual mode: AWDL stays off all the time, even without a game, until you click "Turn AWDL on". Usually not needed |
| Turn off automatically while running | Your game list. Hover a game → "Remove from list" |
| Add app… | Pick a game in the Applications folder (several at once is fine) |
| Add from running apps | Add a game that is already open — handy if you don't know where it is installed |
| Launch at login | Start GamePing automatically when your Mac starts |
| More apps by PROXED SERVICE… | Opens a page with our other apps and services |
| Quit (AWDL turns back on) | Close the app. If GamePing turned AWDL off, it turns it back on |

## Good to know

- While AWDL is off, AirDrop, Handoff, Sidecar and AirPlay screen mirroring do not work. Internet and Wi-Fi work as usual.
- GamePing does not speed up your internet or change the game server. It only removes spikes caused by the Mac itself. If your ping is high all the time, the cause is Wi-Fi or your ISP: try a 5 GHz network or a cable.
- Works with any online game, not just Tanks Blitz: add it to the list.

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
- 🖥 **PROXED CLEAN TV** — removes ads from Android TV and Google TV. [Website](https://cleantv.hotcloud.space/?s=github)
- 🆓 **[Zapret2Mac](https://github.com/ProxedService/zapret2-mac)** — another free Mac app.

All projects: [github.com/ProxedService](https://github.com/ProxedService)
