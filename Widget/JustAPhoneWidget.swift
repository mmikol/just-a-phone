import SwiftUI
import WidgetKit

@main
struct JustAPhoneWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "apps", provider: Provider()) { entry in
            AppList(shortcuts: entry.shortcuts)
                .containerBackground(.black, for: .widget)
        }
        .configurationDisplayName("Apps")
        .description("Your apps, as words.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct Entry: TimelineEntry {
    let date = Date.now
    let shortcuts: [Shortcut]
}

/// The list changes only when the app changes it, and says so.
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(shortcuts: Shortcut.first) }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(Entry(shortcuts: Storage().shortcuts))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [Entry(shortcuts: Storage().shortcuts)], policy: .never))
    }
}

struct AppList: View {
    @Environment(\.widgetFamily) private var family
    let shortcuts: [Shortcut]

    var body: some View {
        let shown = shortcuts.prefix(family == .systemMedium ? Shortcut.most / 2 : Shortcut.most)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(shown) { shortcut in
                if let link = shortcut.link {
                    Link(destination: link) {
                        Text(shortcut.name)
                            .font(family == .systemMedium ? .title3 : .title)
                            .fontWeight(.light)
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
