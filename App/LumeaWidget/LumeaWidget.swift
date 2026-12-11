import WidgetKit
import SwiftUI
import LumeaCore

// Rodada 3: só o esqueleto do widget. O widget de verdade é da rodada 4.

struct LumeaEntry: TimelineEntry {
    let date: Date
}

struct LumeaProvider: TimelineProvider {
    func placeholder(in context: Context) -> LumeaEntry {
        LumeaEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (LumeaEntry) -> Void) {
        completion(LumeaEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LumeaEntry>) -> Void) {
        completion(Timeline(entries: [LumeaEntry(date: Date())], policy: .never))
    }
}

struct LumeaWidgetView: View {
    var entry: LumeaEntry

    var body: some View {
        Text(AppIdentity.name)
            .containerBackground(Color(red: 0.957, green: 0.961, blue: 0.941), for: .widget)
    }
}

struct LumeaDayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LumeaMuralDoDia", provider: LumeaProvider()) { entry in
            LumeaWidgetView(entry: entry)
        }
        .configurationDisplayName(Text(verbatim: AppIdentity.name))
        .supportedFamilies([.systemSmall])
    }
}

@main
struct LumeaWidgetBundle: WidgetBundle {
    var body: some Widget {
        LumeaDayWidget()
    }
}
