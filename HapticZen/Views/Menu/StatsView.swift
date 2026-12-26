import Charts
import SwiftUI

/// Weekly and monthly mindful minutes, compared with the daily goal.
struct StatsView: View {
    private enum Period: Int, CaseIterable, Identifiable {
        case week = 7
        case month = 30

        var id: Int { rawValue }

        var titleKey: LocalizedStringKey {
            switch self {
            case .week: return "stats.period.week"
            case .month: return "stats.period.month"
            }
        }
    }

    @EnvironmentObject private var appState: AppState
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var period: Period = .week
    @State private var history = MindfulHistory()
    @State private var today = Date()

    private var goalMinutes: Int { appState.preferences.dailyGoalMinutes }

    var body: some View {
        let days = history.days(period.rawValue, endingOn: today)
        let summary = MindfulSummary(days: days, goalMinutes: goalMinutes)

        ZStack {
            ZenAuroraBackdrop(intensity: 0.85)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    if history.isEmpty {
                        emptyState
                    } else {
                        Picker("stats.period", selection: $period) {
                            ForEach(Period.allCases) { period in
                                Text(period.titleKey).tag(period)
                            }
                        }
                        .pickerStyle(.segmented)

                        chartCard(days: days)
                        figures(summary: summary, dayCount: days.count)
                    }

                    Text("stats.privacy")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundColor(.zenTextSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding(16)
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("stats.title")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear(perform: reload)
        .onChange(of: scenePhase) { phase in
            // The day may have changed while the app was in the background
            if phase == .active { reload() }
        }
    }

    private func reload() {
        today = Date()
        history = SharedDataManager.getHistory(for: today)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            ZenOrbitalEmblem(iconName: "chart.bar.fill", secondaryColor: .zenAuroraTeal)
            Text("stats.empty.title")
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundColor(.white)
            Text("stats.empty.message")
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(.zenTextSecondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    private func chartCard(days: [MindfulDay]) -> some View {
        ZenGlassCard(accent: .zenGlow, secondaryAccent: .zenAuroraTeal, padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("stats.chart.title")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                        .foregroundColor(.white)
                    Text("stats.chart.goal \(goalMinutes)")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundColor(.zenGoldAccent)
                }

                Chart {
                    ForEach(days) { day in
                        BarMark(
                            x: .value(Text("stats.chart.day"), day.date, unit: .day),
                            y: .value(Text("stats.chart.minutes"), day.minutes)
                        )
                        .foregroundStyle(day.minutes >= Double(goalMinutes) ? Color.zenAuroraTeal : Color.zenGlow.opacity(0.65))
                        .cornerRadius(3)
                        .accessibilityLabel(Text(day.date, format: .dateTime.weekday(.wide).day().month(.wide)))
                        .accessibilityValue(Text("stats.minutes \(MindfulSummary.displayMinutes(day.seconds))"))
                    }

                    RuleMark(y: .value(Text("stats.chart.minutes"), goalMinutes))
                        .foregroundStyle(Color.zenGoldAccent.opacity(0.8))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .accessibilityHidden(true)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: period == .week ? 1 : 7)) { _ in
                        AxisValueLabel(
                            format: period == .week ? .dateTime.weekday(.narrow) : .dateTime.day().month(.defaultDigits),
                            centered: period == .week
                        )
                        .foregroundStyle(Color.zenTextSecondary)
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.10))
                        AxisValueLabel().foregroundStyle(Color.zenTextSecondary)
                    }
                }
                .frame(height: 200)
            }
        }
    }

    private func figures(summary: MindfulSummary, dayCount: Int) -> some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: columnCount)
        let longest = max(history.longestStreak, SharedDataManager.getCurrentStreakDays(for: today))

        return LazyVGrid(columns: columns, spacing: 12) {
            figure("stats.total", value: "stats.minutes \(MindfulSummary.displayMinutes(summary.totalSeconds))", accent: .zenGlow)
            figure("stats.average", value: "stats.minutes \(MindfulSummary.displayMinutes(summary.averageSeconds))", accent: .zenGlow)
            figure("stats.goalDays", value: "stats.goalDays.value \(summary.goalDays) \(dayCount)", accent: .zenAuroraTeal)
            figure("stats.longestStreak", value: "settings.wellness.streak.days \(longest)", accent: .zenGoldAccent)
        }
    }

    private func figure(_ title: LocalizedStringKey, value: LocalizedStringKey, accent: Color) -> some View {
        ZenGlassCard(accent: accent, cornerRadius: 18, padding: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(accent)
                Text(title)
                    .font(.system(.footnote, design: .rounded))
                    .foregroundColor(.zenTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}
