// GamePing — значок в строке меню: выключает AWDL (AirDrop/Continuity) ради ровного пинга в играх.
// Автоматически выключает AWDL, пока запущено любое приложение из списка, и включает обратно после закрытия.
import Cocoa

// Язык интерфейса: русский, если система на русском, иначе английский
let isRussian = Locale.preferredLanguages.first?.hasPrefix("ru") ?? false
func L(_ ru: String, _ en: String) -> String { isRussian ? ru : en }

// MARK: - AWDL

enum AWDL {
    static let ifconfig = "/sbin/ifconfig"

    @discardableResult
    static func run(_ path: String, _ args: [String]) -> (code: Int32, out: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        do { try p.run() } catch { return (-1, "") }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return (p.terminationStatus, String(data: data, encoding: .utf8) ?? "")
    }

    /// true — интерфейс awdl0 поднят (AirDrop работает)
    static func isUp() -> Bool {
        let r = run(ifconfig, ["awdl0"])
        guard let first = r.out.split(separator: "\n").first else { return false }
        return first.contains("<UP,") || first.contains("<UP>")
    }

    /// Включить/выключить через sudo без пароля (разрешение в /etc/sudoers.d/gameping-awdl)
    @discardableResult
    static func set(up: Bool) -> Bool {
        run("/usr/bin/sudo", ["-n", ifconfig, "awdl0", up ? "up" : "down"]).code == 0
    }

    /// Есть ли разрешение sudo без пароля
    static func hasPermission() -> Bool {
        // `sudo -l <команда>` отвечает «можно» и когда нужен пароль, поэтому ищем именно NOPASSWD-правило
        run("/usr/bin/sudo", ["-n", "-l"]).out
            .split(separator: "\n")
            .contains { $0.contains("NOPASSWD") && $0.contains("\(ifconfig) awdl0 down") }
    }
}

// MARK: - Настройки

final class Store {
    private let d = UserDefaults.standard
    private let appsKey = "autoApps"      // [bundleID: имя]
    private let manualKey = "manualOff"

    init() {
        if d.object(forKey: appsKey) == nil {
            d.set(["com.tanksblitz": "Tanks Blitz"], forKey: appsKey)
        }
    }
    var apps: [String: String] {
        get { d.dictionary(forKey: appsKey) as? [String: String] ?? [:] }
        set { d.set(newValue, forKey: appsKey) }
    }
    var manualOff: Bool {
        get { d.bool(forKey: manualKey) }
        set { d.set(newValue, forKey: manualKey) }
    }
}

// MARK: - Приложение

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let store = Store()
    var statusItem: NSStatusItem!
    var timer: Timer?
    var weTurnedOff = false
    var permissionOK = false

    let agentPath = ("~/Library/LaunchAgents/com.proxedservice.gameping.plist" as NSString).expandingTildeInPath

    func applicationDidFinishLaunching(_ n: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(self, selector: #selector(appsChanged), name: NSWorkspace.didLaunchApplicationNotification, object: nil)
        nc.addObserver(self, selector: #selector(appsChanged), name: NSWorkspace.didTerminateApplicationNotification, object: nil)

        permissionOK = AWDL.hasPermission()
        // macOS сама включает AWDL обратно (AirDrop, Handoff) — поэтому проверяем каждые 2 секунды
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.apply() }
        apply()
    }

    func applicationWillTerminate(_ n: Notification) {
        if weTurnedOff { AWDL.set(up: true) }
    }

    @objc func appsChanged(_ n: Notification) { apply() }

    // Какие приложения из списка сейчас запущены
    func runningAutoApps() -> [String] {
        let ids = Set(store.apps.keys)
        return NSWorkspace.shared.runningApplications
            .compactMap { $0.bundleIdentifier }
            .filter { ids.contains($0) }
            .map { store.apps[$0] ?? $0 }
    }

    var wantOff: Bool { store.manualOff || !runningAutoApps().isEmpty }

    func apply() {
        let up = AWDL.isUp()
        if wantOff {
            if up {
                if AWDL.set(up: false) { weTurnedOff = true; permissionOK = true }
                else { permissionOK = false }
            } else {
                weTurnedOff = true  // уже выключен — после игры всё равно вернём
            }
        } else if weTurnedOff {
            if !up { AWDL.set(up: true) }
            weTurnedOff = false
        }
        updateIcon()
    }

    /// Силуэт танка из Resources/tank-menubar.png, перекрашенный в нужный цвет, высотой 12 pt
    static func tankImage(color: NSColor) -> NSImage? {
        guard let url = Bundle.main.url(forResource: "tank-menubar", withExtension: "png"),
              let src = NSImage(contentsOf: url) else { return nil }
        let h: CGFloat = 12
        let size = NSSize(width: (src.size.width / src.size.height * h).rounded(), height: h)
        let img = NSImage(size: size, flipped: false) { rect in
            src.draw(in: rect)
            color.set()
            rect.fill(using: .sourceAtop)
            return true
        }
        img.isTemplate = false
        return img
    }

    func updateIcon() {
        let off = !AWDL.isUp()
        // Силуэт ИС-7: зелёный — AWDL выключен (играть можно), серый — AWDL включён
        let color: NSColor = off ? .systemGreen : .systemGray
        if let img = Self.tankImage(color: color) {
            statusItem.button?.image = img
            statusItem.button?.title = ""
        } else {
            statusItem.button?.title = off ? "🎮" : "📡"
        }
        statusItem.button?.toolTip = off ? L("AWDL выключен — игровой режим", "AWDL is off — game mode") : L("AWDL включён — AirDrop работает", "AWDL is on — AirDrop works")
    }

    // MARK: Меню

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let up = AWDL.isUp()
        let running = runningAutoApps()

        menu.addItem(disabled(up ? L("AWDL включён — AirDrop работает", "AWDL is on — AirDrop works") : L("AWDL выключен — игровой режим 🎮", "AWDL is off — game mode 🎮")))
        if !running.isEmpty {
            menu.addItem(disabled(L("Запущено: ", "Running: ") + running.joined(separator: ", ")))
        }

        if !permissionOK {
            menu.addItem(.separator())
            menu.addItem(item(L("⚠️ Нужна разовая настройка…", "⚠️ One-time setup needed…"), #selector(showSetup)))
        }

        menu.addItem(.separator())
        if store.manualOff {
            menu.addItem(item(L("Включить AWDL", "Turn AWDL on"), #selector(toggleManual)))
        } else {
            menu.addItem(item(L("Выключить AWDL", "Turn AWDL off"), #selector(toggleManual)))
        }

        menu.addItem(.separator())
        menu.addItem(disabled(L("Выключать автоматически, пока запущено:", "Turn off automatically while running:")))
        let apps = store.apps.sorted { $0.value.localizedCaseInsensitiveCompare($1.value) == .orderedAscending }
        if apps.isEmpty { menu.addItem(disabled(L("   (список пуст)", "   (list is empty)"))) }
        for (bid, name) in apps {
            let it = NSMenuItem(title: "   " + name, action: nil, keyEquivalent: "")
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bid) {
                let icon = NSWorkspace.shared.icon(forFile: url.path)
                icon.size = NSSize(width: 16, height: 16)
                it.image = icon
            }
            let sub = NSMenu()
            let rm = item(L("Убрать из списка", "Remove from list"), #selector(removeApp(_:)))
            rm.representedObject = bid
            sub.addItem(rm)
            it.submenu = sub
            menu.addItem(it)
        }
        menu.addItem(item(L("Добавить приложение…", "Add app…"), #selector(addAppFromDisk)))

        let runningItem = NSMenuItem(title: L("Добавить из запущенных", "Add from running apps"), action: nil, keyEquivalent: "")
        let runSub = NSMenu()
        let regular = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular && $0.bundleIdentifier != nil && store.apps[$0.bundleIdentifier!] == nil }
            .sorted { ($0.localizedName ?? "") < ($1.localizedName ?? "") }
        if regular.isEmpty { runSub.addItem(disabled(L("нет", "none"))) }
        for app in regular {
            let it = item(app.localizedName ?? app.bundleIdentifier!, #selector(addRunning(_:)))
            it.representedObject = app.bundleIdentifier
            if let ic = app.icon { ic.size = NSSize(width: 16, height: 16); it.image = ic }
            runSub.addItem(it)
        }
        runningItem.submenu = runSub
        menu.addItem(runningItem)

        menu.addItem(.separator())
        let login = item(L("Запускать при входе в систему", "Launch at login"), #selector(toggleLogin))
        login.state = FileManager.default.fileExists(atPath: agentPath) ? .on : .off
        menu.addItem(login)
        menu.addItem(.separator())
        menu.addItem(item(L("Другие программы PROXED SERVICE…", "More apps by PROXED SERVICE…"), #selector(openMoreApps)))
        menu.addItem(item(L("Выход (AWDL включится)", "Quit (AWDL turns back on)"), #selector(quit), key: "q"))
    }

    func item(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let it = NSMenuItem(title: title, action: action, keyEquivalent: key)
        it.target = self
        return it
    }
    func disabled(_ title: String) -> NSMenuItem {
        let it = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        it.isEnabled = false
        return it
    }

    // MARK: Действия

    @objc func toggleManual() {
        store.manualOff.toggle()
        apply()
    }

    @objc func removeApp(_ sender: NSMenuItem) {
        guard let bid = sender.representedObject as? String else { return }
        var a = store.apps; a.removeValue(forKey: bid); store.apps = a
        apply()
    }

    @objc func addAppFromDisk() {
        NSApp.activate(ignoringOtherApps: true)
        let panel = NSOpenPanel()
        panel.title = L("Выберите игру или приложение", "Choose a game or app")
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK else { return }
        var a = store.apps
        for url in panel.urls {
            guard let b = Bundle(url: url), let bid = b.bundleIdentifier else { continue }
            let name = (b.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
                ?? (b.object(forInfoDictionaryKey: "CFBundleName") as? String)
                ?? url.deletingPathExtension().lastPathComponent
            a[bid] = name
        }
        store.apps = a
        apply()
    }

    @objc func addRunning(_ sender: NSMenuItem) {
        guard let bid = sender.representedObject as? String else { return }
        let name = NSWorkspace.shared.runningApplications.first { $0.bundleIdentifier == bid }?.localizedName ?? bid
        var a = store.apps; a[bid] = name; store.apps = a
        apply()
    }

    @objc func toggleLogin() {
        let fm = FileManager.default
        if fm.fileExists(atPath: agentPath) {
            try? fm.removeItem(atPath: agentPath)
        } else {
            let plist: [String: Any] = [
                "Label": "com.proxedservice.gameping",
                "ProgramArguments": ["/usr/bin/open", "-a", Bundle.main.bundlePath],
                "RunAtLoad": true,
            ]
            try? fm.createDirectory(atPath: (agentPath as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
            (plist as NSDictionary).write(toFile: agentPath, atomically: true)
        }
    }

    @objc func showSetup() {
        permissionOK = AWDL.hasPermission()
        if permissionOK { apply(); return }
        NSApp.activate(ignoringOtherApps: true)
        let cmd = "sudo \"\(Bundle.main.bundlePath)/Contents/Resources/install-permission.sh\""
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(cmd, forType: .string)
        let a = NSAlert()
        a.messageText = L("Разовая настройка", "One-time setup")
        a.informativeText = L("Чтобы выключать AWDL без пароля, откройте Терминал, вставьте команду (она уже скопирована) и нажмите Enter. Терминал попросит пароль от Мака.", "To turn AWDL off without a password, open Terminal, paste the command (it is already copied) and press Enter. Terminal will ask for your Mac password.") + "\n\n\(cmd)"
        a.addButton(withTitle: L("Понятно", "OK"))
        a.runModal()
    }

    @objc func openMoreApps() {
        if let url = URL(string: "https://github.com/ProxedService") { NSWorkspace.shared.open(url) }
    }

    @objc func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
