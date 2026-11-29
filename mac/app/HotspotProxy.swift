// Hotspot Proxy - a small status window for iphone-hotspot-proxy.
// Open it from Spotlight ("Hotspot"). Shows whether the Mac is going through
// the iPhone, live speed, and one-click fixes. Quits when the window closes.
// Copyright (c) 2026 archi-max. MIT License.

import AppKit
import Foundation

let configPath = NSString(string: "~/.config/phoneproxy/config.yaml").expandingTildeInPath
let phoneIP = "172.20.10.1"
let phoneSSHPort = "2222"

enum State { case off, macSideDown, noStatus, viaPhone, plainHotspot }

final class App: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var window: NSWindow!
    let icon = NSImageView()
    let headline = NSTextField(labelWithString: "Checking…")
    let detail = NSTextField(wrappingLabelWithString: "")
    let speed = NSTextField(labelWithString: "")
    let total = NSTextField(labelWithString: "")
    let result = NSTextField(wrappingLabelWithString: "")
    var apiAddress = "127.0.0.1:9097", secret = ""
    var lastDown: Int64 = -1, lastUp: Int64 = -1, lastTime = Date()
    var state = State.off

    func applicationDidFinishLaunching(_ n: Notification) {
        readConfig()
        headline.font = .systemFont(ofSize: 17, weight: .semibold)
        detail.textColor = .secondaryLabelColor
        speed.font = .monospacedDigitSystemFont(ofSize: 13, weight: .regular)
        total.textColor = .secondaryLabelColor
        result.textColor = .secondaryLabelColor
        icon.symbolConfiguration = .init(pointSize: 30, weight: .regular)

        let top = NSStackView(views: [icon, headline]); top.spacing = 10
        let buttons = NSStackView(views: [
            button("Turn on phone proxy", #selector(startPhone)),
            button("Test speed", #selector(speedTest)),
            button("Help", #selector(showHelp)),
        ])
        let stack = NSStackView(views: [top, detail, speed, total, buttons, result])
        stack.orientation = .vertical; stack.alignment = .leading; stack.spacing = 10
        stack.edgeInsets = NSEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 420, height: 230),
                          styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "Hotspot Proxy"
        window.contentView = stack
        window.delegate = self
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        refresh()
        Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in self.refresh() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { true }

    func button(_ title: String, _ sel: Selector) -> NSButton {
        let b = NSButton(title: title, target: self, action: sel); b.bezelStyle = .rounded; return b
    }

    func readConfig() {
        guard let text = try? String(contentsOfFile: configPath, encoding: .utf8) else { return }
        for raw in text.split(separator: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("external-controller:") { apiAddress = value(line) }
            if line.hasPrefix("secret:") { secret = value(line) }
        }
    }
    func value(_ line: String) -> String {
        let v = line.split(separator: ":", maxSplits: 1).last.map(String.init) ?? ""
        return v.components(separatedBy: "#")[0].trimmingCharacters(in: CharacterSet(charactersIn: " \"'"))
    }

    // iPhone hotspots give the Mac an address from 172.20.10.1 to 172.20.10.15.
    func onHotspot() -> Bool {
        var addrs: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&addrs) == 0 else { return false }
        defer { freeifaddrs(addrs) }
        var p = addrs
        while let a = p {
            if let sa = a.pointee.ifa_addr, sa.pointee.sa_family == UInt8(AF_INET) {
                var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                getnameinfo(sa, socklen_t(sa.pointee.sa_len), &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST)
                let ip = String(cString: host)
                if ip.hasPrefix("172.20.10."), let last = Int(ip.split(separator: ".").last ?? ""), last <= 15 { return true }
            }
            p = a.pointee.ifa_next
        }
        return false
    }

    func mihomoRunning() -> Bool {
        let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep"); p.arguments = ["-x", "mihomo"]
        p.standardOutput = FileHandle.nullDevice
        do { try p.run(); p.waitUntilExit() } catch { return false }
        return p.terminationStatus == 0
    }

    func api(_ path: String, _ done: @escaping ([String: Any]?) -> Void) {
        guard let url = URL(string: "http://\(apiAddress)\(path)") else { return done(nil) }
        var req = URLRequest(url: url, timeoutInterval: 1.5)
        if !secret.isEmpty { req.setValue("Bearer \(secret)", forHTTPHeaderField: "Authorization") }
        URLSession.shared.dataTask(with: req) { data, _, _ in
            let json = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            DispatchQueue.main.async { done(json) }
        }.resume()
    }

    func refresh() {
        if !onHotspot() { return show(.off) }
        api("/proxies/Auto") { group in
            guard let now = group?["now"] as? String else {
                return self.show(self.mihomoRunning() ? .noStatus : .macSideDown)
            }
            self.api("/connections") { conns in
                let down = (conns?["downloadTotal"] as? NSNumber)?.int64Value ?? 0
                let up = (conns?["uploadTotal"] as? NSNumber)?.int64Value ?? 0
                let dt = max(Date().timeIntervalSince(self.lastTime), 0.5)
                let d = self.lastDown < 0 ? 0 : Double(max(down - self.lastDown, 0)) / dt
                let u = self.lastUp < 0 ? 0 : Double(max(up - self.lastUp, 0)) / dt
                self.lastDown = down; self.lastUp = up; self.lastTime = Date()
                self.show(now == "DIRECT" ? .plainHotspot : .viaPhone, down: d, up: u, total: down + up)
            }
        }
    }

    func show(_ s: State, down: Double = 0, up: Double = 0, total t: Int64 = 0) {
        state = s
        var symbol = "iphone.slash", color = NSColor.secondaryLabelColor
        switch s {
        case .off:
            headline.stringValue = "Off"
            detail.stringValue = "This Mac isn't on your iPhone hotspot."
        case .macSideDown:
            symbol = "exclamationmark.triangle.fill"; color = .systemOrange
            headline.stringValue = "Not working: the Mac side is off"
            detail.stringValue = "Fix: in Terminal run  sudo launchctl kickstart -k system/local.phoneproxy"
        case .noStatus:
            symbol = "questionmark.circle"
            headline.stringValue = "Running, but can't read its status"
            detail.stringValue = "Your internet is probably fine. To fix this screen, run in Terminal:  sudo launchctl kickstart -k system/local.phoneproxy"
        case .viaPhone:
            symbol = "iphone.radiowaves.left.and.right"; color = .systemGreen
            headline.stringValue = "On: going through your iPhone"
            detail.stringValue = "All good."
        case .plainHotspot:
            symbol = "exclamationmark.triangle.fill"; color = .systemOrange
            headline.stringValue = "Fallback: using the plain hotspot"
            detail.stringValue = "The phone proxy is off. Click \"Turn on phone proxy\"."
        }
        let live = s == .viaPhone || s == .plainHotspot
        speed.stringValue = live ? "Download \(fmt(down))/s    Upload \(fmt(up))/s" : ""
        total.stringValue = live && t > 0 ? "Data used since the Mac side started: \(fmt(Double(t)))" : ""
        icon.image = NSImage(systemSymbolName: symbol, accessibilityDescription: headline.stringValue)
        icon.contentTintColor = color
    }

    func fmt(_ b: Double) -> String {
        if b >= 1e9 { return String(format: "%.1f GB", b / 1e9) }
        if b >= 1e6 { return String(format: "%.1f MB", b / 1e6) }
        if b >= 1e3 { return String(format: "%.0f KB", b / 1e3) }
        return String(format: "%.0f B", b)
    }

    func run(_ path: String, _ args: [String], _ done: @escaping (Bool, String) -> Void) {
        DispatchQueue.global().async {
            let p = Process(); p.executableURL = URL(fileURLWithPath: path); p.arguments = args
            let pipe = Pipe(); p.standardOutput = pipe; p.standardError = pipe
            var out = "", ok = false
            do { try p.run(); p.waitUntilExit()
                 out = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
                 ok = p.terminationStatus == 0
            } catch { out = error.localizedDescription }
            DispatchQueue.main.async { done(ok, out.trimmingCharacters(in: .whitespacesAndNewlines)) }
        }
    }

    @objc func startPhone() {
        result.stringValue = "Turning on the phone proxy…"
        run("/usr/bin/ssh", ["-o", "BatchMode=yes", "-o", "ConnectTimeout=6", "-p", phoneSSHPort,
                             "root@\(phoneIP)", "/usr/local/bin/phoneproxy-start"]) { ok, out in
            self.result.stringValue = ok ? out : "Couldn't reach the phone. Open iSH and type: phoneproxy"
        }
    }

    @objc func speedTest() {
        result.stringValue = "Testing speed (10 MB)…"
        run("/usr/bin/curl", ["-sS", "-m", "60", "-o", "/dev/null", "-w", "%{speed_download}",
                              "https://speed.cloudflare.com/__down?bytes=10000000"]) { ok, out in
            guard ok, let bps = Double(out) else { self.result.stringValue = "Speed test failed. No internet?"; return }
            let via = self.state == .viaPhone ? " through your iPhone" : (self.state == .plainHotspot ? " on the plain hotspot" : "")
            self.result.stringValue = String(format: "Download speed: %.0f Mbit/s%@", bps * 8 / 1e6, via)
        }
    }

    @objc func showHelp() {
        let a = NSAlert()
        a.messageText = "Hotspot Proxy"
        a.informativeText = """
        Green phone: your Mac's internet goes through your iPhone. All good.

        Orange "Fallback": the phone proxy is off, so your Mac uses the plain \
        hotspot. Click "Turn on phone proxy", or open iSH and type: phoneproxy

        Orange "Mac side is off": in Terminal run
        sudo launchctl kickstart -k system/local.phoneproxy

        Grey: your Mac isn't on your iPhone hotspot.

        Lost internet completely? In Terminal run: phoneproxy off

        On the phone, type  phoneproxy status  in iSH for a checklist.
        """
        a.runModal()
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
