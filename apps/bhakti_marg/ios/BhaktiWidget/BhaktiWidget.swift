// Home Screen widget for iOS. Add it in Xcode: File > New > Target > Widget
// Extension named "BhaktiWidget", replace the generated Swift file with this
// one, and add the App Group "group.com.bhaktimarg.bhaktiMarg" to BOTH the
// Runner and BhaktiWidget targets (Signing & Capabilities). Data is written by
// lib/core/services/home_widget_service.dart.
import SwiftUI
import WidgetKit

private let appGroup = "group.com.bhaktimarg.bhaktiMarg"

struct DarshanEntry: TimelineEntry {
    let date: Date
    let deity: String
    let mantra: String
    let tithi: String
    let jaapToday: Int
    let streak: Int
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> DarshanEntry {
        DarshanEntry(date: Date(), deity: "Shri Ganesha", mantra: "ॐ गं गणपतये नमः", tithi: "", jaapToday: 108, streak: 7)
    }

    func getSnapshot(in context: Context, completion: @escaping (DarshanEntry) -> Void) {
        completion(read())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DarshanEntry>) -> Void) {
        // Refresh after midnight so the day's darshan changes even if the app is not opened.
        let tomorrow = Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400))
        completion(Timeline(entries: [read()], policy: .after(tomorrow)))
    }

    private func read() -> DarshanEntry {
        let d = UserDefaults(suiteName: appGroup)
        return DarshanEntry(
            date: Date(),
            deity: d?.string(forKey: "deity_name") ?? "🙏 Bhakti Marg",
            mantra: d?.string(forKey: "mantra") ?? "ॐ",
            tithi: d?.string(forKey: "tithi") ?? "",
            jaapToday: d?.integer(forKey: "jaap_today") ?? 0,
            streak: d?.integer(forKey: "jaap_streak") ?? 0
        )
    }
}

struct BhaktiWidgetView: View {
    var entry: DarshanEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !entry.tithi.isEmpty {
                Text(entry.tithi).font(.caption2).foregroundColor(.white.opacity(0.8)).lineLimit(1)
            }
            Text(entry.deity).font(.headline).foregroundColor(.white).lineLimit(1)
            Text(entry.mantra).font(.subheadline).foregroundColor(Color(red: 1, green: 0.88, blue: 0.51)).lineLimit(2)
            Spacer(minLength: 0)
            HStack {
                Text("📿 \(entry.jaapToday)").font(.caption).foregroundColor(.white)
                Spacer()
                Text("🔥 \(entry.streak)").font(.caption).foregroundColor(.white)
            }
        }
        .padding()
        .widgetURL(URL(string: "bhaktimarg://jaap"))
    }
}

@main
struct BhaktiWidget: Widget {
    let kind = "BhaktiWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                BhaktiWidgetView(entry: entry)
                    .containerBackground(LinearGradient(colors: [Color(red: 0.9, green: 0.32, blue: 0), Color(red: 0.56, green: 0.14, blue: 0)], startPoint: .topLeading, endPoint: .bottomTrailing), for: .widget)
            } else {
                BhaktiWidgetView(entry: entry)
                    .background(LinearGradient(colors: [Color(red: 0.9, green: 0.32, blue: 0), Color(red: 0.56, green: 0.14, blue: 0)], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
        }
        .configurationDisplayName("Daily Darshan")
        .description("Today's deity, mantra and your jaap streak.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
