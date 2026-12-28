import WidgetKit
import SwiftUI
import LumeaCore

/// Widgets do Lumea (item 18). O app grava o retrato no App Group; aqui o widget lê e monta o dia
/// pelo LumeaCore (`WidgetDay`), então o mural troca à meia-noite mesmo sem abrir o app.

struct LumeaEntry: TimelineEntry {
    let date: Date
    let day: WidgetDay
    let language: AILanguage
}

struct LumeaProvider: TimelineProvider {
    private var language: AILanguage { AILanguage(languageCode: Locale.preferredLanguages.first ?? "pt-BR") }

    /// Retrato do App Group; sem ele (app nunca aberto), a demonstração no lugar do desenho de espera.
    private func entry(on date: Date, placeholder: Bool = false) -> LumeaEntry {
        let today = DayKey(date: date, calendar: Calendar.current)
        if !placeholder, let snapshot = SharedStore.read() {
            return LumeaEntry(date: date, day: WidgetDay.make(snapshot: snapshot, today: today), language: language)
        }
        let demo = DemoContent.snapshot(language: language, onboardingDone: true)
        return LumeaEntry(date: date, day: WidgetDay.make(snapshot: demo, today: DemoContent.today), language: language)
    }

    func placeholder(in context: Context) -> LumeaEntry { entry(on: Date(), placeholder: true) }

    func getSnapshot(in context: Context, completion: @escaping (LumeaEntry) -> Void) {
        completion(entry(on: Date(), placeholder: context.isPreview && SharedStore.read() == nil))
    }

    /// Hoje agora e amanhã à meia-noite; depois o sistema pede de novo.
    func getTimeline(in context: Context, completion: @escaping (Timeline<LumeaEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now) ?? now)
        let entries = [entry(on: now), entry(on: midnight.addingTimeInterval(1))]
        completion(Timeline(entries: entries, policy: .after(midnight.addingTimeInterval(60))))
    }
}

struct LumeaHomeView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LumeaEntry

    var body: some View {
        switch family {
        case .systemMedium:
            // O mural, a meta do foco e o passo de hoje: abre Hoje (decisão 56).
            FocusWidgetView(day: entry.day, language: entry.language)
                .containerBackground(Palette.background, for: .widget)
                .widgetURL(AppLink.today)
        default:
            // Mural do dia: abre Murais.
            BoardWidgetView(day: entry.day)
                .containerBackground(Palette.background, for: .widget)
                .widgetURL(AppLink.boards)
        }
    }
}

/// Pequeno (mural) e médio (foco do mês).
struct LumeaBoardWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKinds.board, provider: LumeaProvider()) { entry in
            LumeaHomeView(entry: entry)
        }
        .configurationDisplayName(Text("Mural do dia"))
        .description(Text("O mural de hoje e a meta do foco do mês."))
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

/// Pequeno: a afirmação de hoje.
struct LumeaAffirmationWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKinds.affirmation, provider: LumeaProvider()) { entry in
            // "Hoje" com os passos do dia: abre Hoje.
            AffirmationWidgetView(day: entry.day)
                .containerBackground(Palette.background, for: .widget)
                .widgetURL(AppLink.today)
        }
        .configurationDisplayName(Text("Afirmação de hoje"))
        .description(Text("A afirmação do mural de hoje e as ações do dia."))
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

/// Tela de bloqueio: apelido da meta, progresso e afirmação.
struct LumeaLockWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetKinds.lock, provider: LumeaProvider()) { entry in
            // Meta do foco: abre Metas.
            LumeaLockView(entry: entry)
                .containerBackground(.clear, for: .widget)
                .widgetURL(AppLink.goals)
        }
        .configurationDisplayName(Text("Meta do foco"))
        .description(Text("O apelido e o progresso da meta do foco do mês."))
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryInline])
    }
}

struct LumeaLockView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LumeaEntry

    var body: some View {
        switch family {
        case .accessoryCircular: LockCircularView(day: entry.day)
        case .accessoryInline: LockInlineView(day: entry.day, language: entry.language)
        default: LockRectangularView(day: entry.day, language: entry.language)
        }
    }
}

@main
struct LumeaWidgetBundle: WidgetBundle {
    var body: some Widget {
        LumeaBoardWidget()
        LumeaAffirmationWidget()
        LumeaLockWidget()
    }
}
