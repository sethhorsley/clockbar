import SwiftUI

let defaultFormat = "EEE d HH:mm"
let defaultZones = "America/Los_Angeles,America/New_York,Europe/London,Asia/Tokyo"

func format(_ date: Date, _ pattern: String, _ zone: TimeZone) -> String {
    let f = DateFormatter()
    f.dateFormat = pattern.isEmpty ? defaultFormat : pattern
    f.timeZone = zone
    return f.string(from: date)
}

// The menu bar's zone: one picked in Settings ("barZone"), or the Mac's own when none is.
func barZone(_ id: String) -> TimeZone {
    TimeZone(identifier: id) ?? .current
}

func city(_ id: String) -> String {
    id.split(separator: "/").last!.replacingOccurrences(of: "_", with: " ")
}

// The time is drawn as an image with fixed-width digits so the item keeps one width
// (11:11 vs 08:08), and so the changing text never becomes the item's name.
func menuBarImage(_ text: String) -> NSImage {
    let font = NSFont.monospacedDigitSystemFont(ofSize: NSFont.menuBarFont(ofSize: 0).pointSize, weight: .regular)
    let str = NSAttributedString(string: text, attributes: [.font: font])
    let size = str.size()
    let image = NSImage(size: NSSize(width: ceil(size.width), height: ceil(size.height)), flipped: false) { rect in
        str.draw(in: rect)
        return true
    }
    image.isTemplate = true
    return image
}

@main
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }

    var item: NSStatusItem!
    var settingsWindow: NSWindow?
    var shown = ""

    var pattern: String { UserDefaults.standard.string(forKey: "format") ?? defaultFormat }
    var zones: [String] { (UserDefaults.standard.string(forKey: "zones") ?? defaultZones).split(separator: ",").map(String.init) }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Thaw/Bartender know an item by a fixed autosave name and accessibility identifier,
        // set before it is first shown: https://getthaw.app/docs/thaw/app-developers.md
        // SwiftUI's MenuBarExtra can't set either, which is why this is AppKit.
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.isVisible = false
        item.autosaveName = "com.mrseth.clockbar.clock"
        let button = item.button!
        button.setAccessibilityIdentifier("com.mrseth.clockbar.clock")
        button.setAccessibilityLabel("ClockBar")
        button.title = ""
        button.imagePosition = .imageOnly
        tick()
        item.isVisible = true

        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)

        // Agent apps get no menu bar of their own, so text fields need these for ⌘X/C/V/A and ⌘W.
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        edit.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        let editItem = NSMenuItem()
        editItem.submenu = edit
        NSApp.mainMenu = NSMenu()
        NSApp.mainMenu!.addItem(editItem)
    }

    func tick() {
        let text = format(Date(), pattern, barZone(UserDefaults.standard.string(forKey: "barZone") ?? ""))
        guard text != shown else { return }
        shown = text
        item.button?.image = menuBarImage(text)
        item.button?.setAccessibilityValue(text)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        for id in zones {
            let time = format(Date(), pattern, TimeZone(identifier: id) ?? .current)
            let row = NSMenuItem(title: "\(time)    \(city(id))", action: #selector(copyTime(_:)), keyEquivalent: "")
            row.target = self
            row.representedObject = time
            menu.addItem(row)
        }
        menu.addItem(.separator())
        let settings = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        settings.target = self
        menu.addItem(settings)
        menu.addItem(NSMenuItem(title: "Quit ClockBar", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc func copyTime(_ sender: NSMenuItem) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(sender.representedObject as! String, forType: .string)
    }

    @objc func openSettings() {
        if settingsWindow == nil {
            let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView()))
            window.title = "ClockBar Settings"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate()
        settingsWindow!.makeKeyAndOrderFront(nil)
        settingsWindow!.orderFrontRegardless() // macOS may refuse the activation; show it anyway
    }
}

struct SettingsView: View {
    @AppStorage("format") var pattern = defaultFormat
    @AppStorage("zones") var zonesRaw = defaultZones
    @AppStorage("barZone") var barZoneID = ""
    @State var query = ""

    var zones: [String] { zonesRaw.split(separator: ",").map(String.init) }
    var matches: [String] {
        query.isEmpty ? [] : (["UTC"] + TimeZone.knownTimeZoneIdentifiers)
            .filter { $0.localizedCaseInsensitiveContains(query.replacingOccurrences(of: " ", with: "_")) && !zones.contains($0) }
            .prefix(6).map { $0 }
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            form(now: context.date)
        }
        .frame(width: 420)
        .fixedSize(horizontal: false, vertical: true)
    }

    func form(now: Date) -> some View {
        Form {
            Section {
                TextField("Format", text: $pattern)
                Picker("Time zone", selection: $barZoneID) {
                    Text("This Mac (\(city(TimeZone.current.identifier)))").tag("")
                    ForEach(zones, id: \.self) { Text(city($0)).tag($0) }
                }
                LabeledContent("Preview", value: format(now, pattern, barZone(barZoneID)))
            } header: {
                Text("Menu bar")
            } footer: {
                Text("Unicode date pattern, such as `EEE d HH:mm`, `h:mm a` or `yyyy-MM-dd HH:mm:ss`.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Time zones") {
                ForEach(zones, id: \.self) { id in
                    HStack {
                        Text(city(id))
                        Spacer()
                        Text(format(now, pattern, TimeZone(identifier: id) ?? .current))
                            .monospacedDigit().foregroundStyle(.secondary)
                        Button {
                            zonesRaw = zones.filter { $0 != id }.joined(separator: ",")
                            if barZoneID == id { barZoneID = "" } // back to this Mac's zone
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        .buttonStyle(.borderless).foregroundStyle(.secondary)
                        .help("Remove \(city(id))")
                    }
                }
                TextField("Add", text: $query, prompt: Text("City or UTC"))
                ForEach(matches, id: \.self) { id in
                    Button {
                        zonesRaw = (zones + [id]).joined(separator: ",")
                        query = ""
                    } label: {
                        Label(id.replacingOccurrences(of: "_", with: " "), systemImage: "plus.circle")
                    }.buttonStyle(.borderless)
                }
            }
        }
        .formStyle(.grouped)
    }
}
