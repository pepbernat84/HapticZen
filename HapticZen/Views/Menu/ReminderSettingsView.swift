import SwiftUI
import UIKit

/// Daily reminder switch and time picker for the settings screen.
struct ReminderSettingsView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.openURL) private var openURL
    @State private var isDeniedAlertPresented = false

    private var time: Binding<Date> {
        Binding {
            let minute = appState.preferences.reminderMinuteOfDay
            return Calendar.current.date(bySettingHour: minute / 60, minute: minute % 60, second: 0, of: Date()) ?? Date()
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            appState.preferences.reminderMinuteOfDay = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            Toggle(isOn: $appState.preferences.isReminderEnabled) {
                HStack(spacing: 10) {
                    ZenIconOrb(
                        systemName: "bell.fill",
                        primaryColor: .zenGoldAccent,
                        secondaryColor: .zenAuroraViolet,
                        size: 32,
                        iconFont: .system(size: 14, weight: .semibold)
                    )
                    Text("reminder.enable")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .tint(.zenGlow)

            if appState.preferences.isReminderEnabled {
                DatePicker(selection: time, displayedComponents: .hourAndMinute) {
                    Text("reminder.time")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.leading, 42)
                }
                .tint(.zenGlow)
            }
        }
        .onChange(of: appState.preferences.isReminderEnabled) { enabled in
            Task {
                if enabled, await !DailyReminder.requestPermission() {
                    appState.preferences.isReminderEnabled = false
                    isDeniedAlertPresented = true
                }
                await DailyReminder.sync(with: appState.preferences)
            }
        }
        .onChange(of: appState.preferences.reminderMinuteOfDay) { _ in
            Task { await DailyReminder.sync(with: appState.preferences) }
        }
        .alert("reminder.denied.title", isPresented: $isDeniedAlertPresented) {
            Button("reminder.denied.openSettings") {
                if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                    openURL(url)
                }
            }
            Button("store.alert.ok", role: .cancel) {}
        } message: {
            Text("reminder.denied.message")
        }
    }
}
