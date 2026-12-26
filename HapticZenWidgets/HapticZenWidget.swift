import SwiftUI
import WidgetKit

struct HapticZenWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: MindfulWidgetEntry

    // Bioluminescent Obsidian Glass palette harmonized with Color+Theme.swift
    private let zenGlow = Color(red: 0.22, green: 0.88, blue: 1.00)
    private let zenViolet = Color(red: 0.56, green: 0.36, blue: 1.00)
    private let zenTeal = Color(red: 0.16, green: 0.94, blue: 0.76)
    private let zenGold = Color(red: 1.00, green: 0.80, blue: 0.42)
    private let zenDark = Color(red: 0.025, green: 0.032, blue: 0.065)
    private let zenCard = Color(red: 0.075, green: 0.095, blue: 0.165)

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidgetView
                .widgetURL(URL(string: "hapticzen://breathing"))
                .zenWidgetBackground(zenDark, glow: zenGlow, violet: zenViolet)
        case .systemMedium:
            mediumWidgetView
                .zenWidgetBackground(zenDark, glow: zenGlow, violet: zenViolet)
        case .accessoryCircular:
            accessoryCircularView
                .zenWidgetBackground(Color.clear, glow: .clear, violet: .clear)
        case .accessoryRectangular:
            accessoryRectangularView
                .zenWidgetBackground(Color.clear, glow: .clear, violet: .clear)
        case .accessoryInline:
            accessoryInlineView
                .zenWidgetBackground(Color.clear, glow: .clear, violet: .clear)
        default:
            smallWidgetView
                .widgetURL(URL(string: "hapticzen://breathing"))
                .zenWidgetBackground(zenDark, glow: zenGlow, violet: zenViolet)
        }
    }

    // MARK: - System Small
    private var smallWidgetView: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [zenGlow.opacity(0.18), Color.clear],
                            center: .center,
                            startRadius: 4,
                            endRadius: 46
                        )
                    )
                    .frame(width: 84, height: 84)

                Circle()
                    .stroke(zenGlow.opacity(0.18), lineWidth: 6)

                Circle()
                    .trim(from: 0, to: CGFloat(entry.progress))
                    .stroke(
                        LinearGradient(colors: [zenGlow, zenViolet], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Image(systemName: "wind")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(colors: [zenGlow, zenTeal], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )

                    Text("\(Int(entry.mindfulMinutes))m")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
            }
            .frame(width: 72, height: 72)
            .padding(.top, 4)

            VStack(spacing: 2) {
                Text("widget.calmToday")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)

                Text("\(Int(entry.progress * 100))% • \(entry.goalMinutes)m")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(zenGlow)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - System Medium
    private var mediumWidgetView: some View {
        HStack(spacing: 16) {
            // Left Column: Luminous Progress Ring
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [zenGlow.opacity(0.20), zenViolet.opacity(0.08), Color.clear],
                            center: .center,
                            startRadius: 6,
                            endRadius: 56
                        )
                    )
                    .frame(width: 104, height: 104)

                Circle()
                    .stroke(zenGlow.opacity(0.18), lineWidth: 7)

                Circle()
                    .trim(from: 0, to: CGFloat(entry.progress))
                    .stroke(
                        LinearGradient(colors: [zenGlow, zenViolet], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 7, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text("\(Int(entry.mindfulMinutes))")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)

                    Text("widget.minutesUnit")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundColor(zenGlow)
                }
            }
            .frame(width: 90, height: 90)

            // Right Column: Details & Deep Links
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Circle()
                        .fill(zenGlow)
                        .frame(width: 6, height: 6)
                        .shadow(color: zenGlow, radius: 4)

                    Text("Haptic Zen")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Spacer()

                    if entry.streakDays > 0 {
                        HStack(spacing: 3) {
                            Image(systemName: "flame.fill")
                                .font(.system(size: 10, weight: .bold))
                            Text("\(entry.streakDays)d")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(zenGold)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(zenGold.opacity(0.14), in: Capsule())
                    }

                    Text("\(Int(entry.progress * 100))%")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(zenGlow)
                }

                // Active Pattern Pill
                HStack(spacing: 5) {
                    Image(systemName: "lungs.fill")
                        .font(.system(size: 10))
                        .foregroundColor(zenTeal)

                    Text(entry.breathingPatternShortKey)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.88))
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(zenCard.opacity(0.85))
                .cornerRadius(9)
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                )

                Spacer(minLength: 0)

                // Quick Actions
                HStack(spacing: 8) {
                    Link(destination: URL(string: "hapticzen://breathing")!) {
                        HStack(spacing: 4) {
                            Image(systemName: "wind")
                                .font(.system(size: 11, weight: .bold))
                            Text("widget.breatheAction")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(Color(red: 0.02, green: 0.04, blue: 0.09))
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(
                            LinearGradient(colors: [zenGlow, zenViolet], startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: Capsule()
                        )
                    }

                    Link(destination: URL(string: "hapticzen://canvas")!) {
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 11))
                                .foregroundColor(zenGlow)
                            Text("widget.canvasAction")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(zenCard.opacity(0.85), in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Lock Screen Circular
    private var accessoryCircularView: some View {
        Gauge(value: entry.progress) {
            Image(systemName: "wind")
        } currentValueLabel: {
            Text("\(Int(entry.mindfulMinutes))m")
                .font(.system(size: 12, weight: .bold, design: .rounded))
        }
        .gaugeStyle(.accessoryCircular)
    }

    // MARK: - Lock Screen Rectangular
    private var accessoryRectangularView: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Image(systemName: "wind")
                Text("Haptic Zen • \(Int(entry.mindfulMinutes))/\(entry.goalMinutes)m")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
            }

            ProgressView(value: entry.progress)
                .tint(zenGlow)

            Text(entry.breathingPatternShortKey)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Lock Screen Inline
    private var accessoryInlineView: some View {
        Label("\(Int(entry.mindfulMinutes))m • Haptic Zen", systemImage: "wind")
    }
}

private extension View {
    @ViewBuilder
    func zenWidgetBackground(_ color: Color, glow: Color, violet: Color) -> some View {
        let backdrop = ZStack {
            color
            if color != .clear {
                RadialGradient(
                    colors: [glow.opacity(0.14), violet.opacity(0.08), Color.clear],
                    center: .topLeading,
                    startRadius: 6,
                    endRadius: 190
                )
            }
        }

        if #available(iOSApplicationExtension 17.0, *) {
            self.containerBackground(for: .widget) {
                backdrop
            }
        } else {
            self.background(backdrop)
        }
    }
}

struct HapticZenWidget: Widget {
    let kind: String = "HapticZenWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HapticZenWidgetProvider()) { entry in
            HapticZenWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Haptic Zen")
        .description("widget.description")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}
