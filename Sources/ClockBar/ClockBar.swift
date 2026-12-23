import SwiftUI

let defaultFormat = "EEE d HH:mm"

@Observable final class Ticker {
    var now = Date()
    init() {
        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.now = Date() }
        RunLoop.main.add(t, forMode: .common) // keep ticking while the panel is open
    }
}

func format(_ date: Date, _ pattern: String, _ zone: TimeZone) -> String {
    let f = DateFormatter()
    f.dateFormat = pattern.isEmpty ? defaultFormat : pattern
    f.timeZone = zone
    return f.string(from: date)
}

func city(_ id: String) -> String {
    id.split(separator: "/").last!.replacingOccurrences(of: "_", with: " ")
}

@main
struct ClockBarApp: App {
    @AppStorage("format") var pattern = defaultFormat
    @AppStorage("zones") var zones = "America/Los_Angeles,America/New_York,Europe/London,Asia/Tokyo"
    @State var ticker = Ticker()

    var body: some Scene {
        MenuBarExtra {
            ClockMenu(pattern: pattern, zonesRaw: zones, now: ticker.now)
        } label: {
            Text(format(ticker.now, pattern, .current))
        }
        Settings {
            SettingsView(pattern: $pattern, zonesRaw: $zones, now: ticker.now)
        }
    }
}

struct ClockMenu: View {
    let pattern: String
    let zonesRaw: String
    let now: Date
    @Environment(\.openSettings) var openSettings

    var body: some View {
        ForEach(zonesRaw.split(separator: ",").map(String.init), id: \.self) { id in
            let time = format(now, pattern, TimeZone(identifier: id) ?? .current)
            Button("\(time)    \(city(id))") { // click copies the time
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(time, forType: .string)
            }
        }
        Divider()
        Button("Settings…") {
            NSApp.activate() // menu-bar apps open windows behind others otherwise
            openSettings()
        }.keyboardShortcut(",")
        Button("Quit ClockBar") { NSApp.terminate(nil) }.keyboardShortcut("q")
    }
}

struct SettingsView: View {
    @Binding var pattern: String
    @Binding var zonesRaw: String
    let now: Date
    @State var query = ""

    var zones: [String] { zonesRaw.split(separator: ",").map(String.init) }
    var matches: [String] {
        query.isEmpty ? [] : (["UTC"] + TimeZone.knownTimeZoneIdentifiers)
            .filter { $0.localizedCaseInsensitiveContains(query.replacingOccurrences(of: " ", with: "_")) && !zones.contains($0) }
            .prefix(6).map { $0 }
    }

    var body: some View {
        Form {
            Section {
                TextField("Format", text: $pattern)
                LabeledContent("Preview", value: format(now, pattern, .current))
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
                        Button { zonesRaw = zones.filter { $0 != id }.joined(separator: ",") } label: {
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
        .frame(width: 420)
        .fixedSize(horizontal: false, vertical: true)
    }
}
