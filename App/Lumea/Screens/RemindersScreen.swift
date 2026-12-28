import SwiftUI
import LumeaCore

/// Você → Lembretes (rodadas 9 e 10): ligar, desligar e escolher os horários, até 3 por dia, e o dia da revisão da semana.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    /// A explicação antes do aviso do iPhone (regra 5.1.1(iv)).
    @State private var asking = false

    private var times: [TimeOfDay] { model.snapshot.settings.notifications.times }
    /// A permissão dada e ao menos um horário.
    private var isOn: Bool { model.remindersAllowed && !times.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 10)
            ScreenHeading(title: "Lembretes", subtitle: "Um aviso com o passo do dia, na hora que você escolher.", size: 30)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    if model.remindersRefused { refused } else { onOff }
                    if isOn { hours }
                    if model.canReview { review }
                }
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .fullScreenCover(isPresented: $asking) {
            PermissionPrimer(kind: .notifications) {
                Task {
                    await model.askReminders()
                    if model.remindersAllowed && times.isEmpty { model.setReminderTimes([NotificationSettings.defaultTime]) }
                    asking = false
                }
            }
            .environment(model)
        }
    }

    private var onOff: some View {
        Toggle(isOn: Binding(get: { isOn }, set: { turn($0) })) {
            Text("Receber lembretes").font(Typo.sans(15.5, .medium)).foregroundStyle(Palette.ink)
        }
        .tint(Palette.accent)
        .padding(.horizontal, 16)
        .frame(minHeight: 58)
        .card()
        .accessibilityIdentifier("lembretes.ligar")
    }

    private func turn(_ on: Bool) {
        guard !model.isDemo else { return }
        if !on { return model.setReminderTimes([]) }
        if model.remindersAllowed { model.setReminderTimes([NotificationSettings.defaultTime]) } else { asking = true }
    }

    private var hours: some View {
        VStack(spacing: 0) {
            ForEach(Array(times.enumerated()), id: \.offset) { index, time in
                HStack(spacing: 12) {
                    DatePicker(selection: Binding(get: { date(time) }, set: { change(index, to: $0) }),
                               displayedComponents: .hourAndMinute) {
                        Text("Horário do lembrete").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                    }
                    .tint(Palette.accent)
                    if times.count > 1 {
                        Button { remove(index) } label: {
                            Image(systemName: "minus.circle").font(.system(size: 20, weight: .light)).foregroundStyle(Palette.muted)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("Tirar este horário"))
                    }
                }
                .frame(minHeight: 58)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
            }
            if times.count < NotificationSettings.maxPerDay {
                Button(action: add) {
                    HStack(spacing: 10) {
                        Image(systemName: "plus").font(.system(size: 14, weight: .semibold))
                        Text("Adicionar horário").font(Typo.sans(15, .semibold))
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(Palette.accent)
                    .frame(minHeight: 54)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("lembretes.adicionar")
            }
        }
        .padding(.horizontal, 16)
        .card()
    }

    /// A revisão da semana: em que dia ela aparece em Hoje e se o iPhone avisa.
    private var review: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Revisão da semana").font(Typo.sans(15.5, .medium)).foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Picker(selection: Binding(get: { model.reviewWeekday }, set: { model.setReviewWeekday($0) })) {
                    // Ordem da semana de segunda a domingo; o domingo é o padrão.
                    ForEach([2, 3, 4, 5, 6, 7, 1], id: \.self) { weekday in
                        Text(verbatim: Formats.weekdayName(weekday, model.language).capitalized(with: Formats.locale(model.language)))
                            .tag(weekday)
                    }
                } label: {
                    Text("Dia da revisão da semana")
                }
                .labelsHidden()
                .tint(Palette.accent)
                .accessibilityIdentifier("lembretes.dia-da-revisao")
            }
            .frame(minHeight: 54)
            if isOn {
                Rectangle().fill(Palette.line).frame(height: 1)
                Toggle(isOn: Binding(get: { model.snapshot.settings.reviewReminder }, set: { model.setReviewReminder($0) })) {
                    Text("Avisar às \(Formats.time(ReviewReminder.time, model.language))").font(Typo.sans(15)).foregroundStyle(Palette.ink)
                }
                .tint(Palette.accent)
                .frame(minHeight: 54)
                .accessibilityIdentifier("lembretes.avisar-revisao")
            }
            Text("\(WeeklyReview.minutes) minutos para ver o que deu certo e o que ajustar. Aparece em Hoje nesse dia.")
                .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 14)
        }
        .padding(.horizontal, 16)
        .card()
    }

    /// Recusados no aviso do iPhone: só os Ajustes ligam de novo.
    private var refused: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sem lembretes, tudo bem: seu mural do dia continua te esperando em Hoje. Se quiser avisos depois, ligue nos Ajustes do iPhone.")
                .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
            } label: {
                Text("Abrir os Ajustes").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    // MARK: - Horários

    private func date(_ t: TimeOfDay) -> Date {
        Calendar.current.date(bySettingHour: t.hour, minute: t.minute, second: 0, of: Date()) ?? Date()
    }

    private func change(_ index: Int, to date: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        guard times.indices.contains(index), let time = TimeOfDay(hour: parts.hour ?? 8, minute: parts.minute ?? 0) else { return }
        var list = times
        list[index] = time
        model.setReminderTimes(list)
    }

    private func remove(_ index: Int) {
        guard times.indices.contains(index) else { return }
        var list = times
        list.remove(at: index)
        model.setReminderTimes(list)
    }

    /// O próximo horário livre entre manhã, almoço e noite.
    private func add() {
        let options = [NotificationSettings.defaultTime, TimeOfDay(hour: 12, minute: 30), TimeOfDay(hour: 20, minute: 0)].compactMap { $0 }
        guard let next = options.first(where: { !times.contains($0) }) else { return }
        model.setReminderTimes(times + [next])
    }
}
