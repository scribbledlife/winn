import SwiftUI

struct CheckInSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: WinnStore

    @State private var fit: FitFeel = .tighter
    @State private var note: String = ""
    @State private var includeScale: Bool = false
    @State private var scaleDisplay: Double = 74.5

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("HOW DO CLOTHES / WAIST FEEL THIS WEEK?")
                        .font(WinnFont.mono(9))
                        .foregroundStyle(WinnColor.muted)

                    HStack(spacing: 6) {
                        ForEach(FitFeel.allCases) { item in
                            Button(item.rawValue) {
                                HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                                fit = item
                            }
                            .buttonStyle(PixelButtonStyle(variant: fit == item ? .primary : .ghost, fullWidth: true))
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("BELT / MIRROR NOTE (OPTIONAL)")
                        .font(WinnFont.mono(9))
                        .foregroundStyle(WinnColor.muted)

                    TextField(
                        "",
                        text: $note,
                        prompt: Text("E.G. BELT 1 NOTCH TIGHTER")
                            .foregroundStyle(WinnColor.muted)
                    )
                    .font(WinnFont.mono(11))
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(Color(red: 5 / 255, green: 5 / 255, blue: 5 / 255))
                    .overlay(Rectangle().stroke(WinnColor.borderHi, lineWidth: 1))
                }

                Toggle(isOn: $includeScale) {
                    Text("ALSO LOG SCALE READING (IF NEAR ONE)")
                        .font(WinnFont.mono(10))
                        .foregroundStyle(.white)
                }
                .tint(WinnColor.green)
                .onChange(of: includeScale) { _, _ in
                    HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                }

                if includeScale {
                    VStack(spacing: 10) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(String(format: "%.1f", scaleDisplay))
                                .font(WinnFont.pixel(34, bold: true))
                                .foregroundStyle(.white)
                            Text(store.state.settings.unit.label)
                                .font(WinnFont.pixel(13))
                                .foregroundStyle(WinnColor.muted)
                        }

                        HStack(spacing: 6) {
                            ForEach([-0.5, -0.1, 0.1, 0.5], id: \.self) { delta in
                                Button(delta > 0 ? "+\(String(format: "%.1f", delta))" : String(format: "%.1f", delta)) {
                                    HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                                    scaleDisplay = max(30.0, (scaleDisplay + delta))
                                }
                                .buttonStyle(PixelButtonStyle(variant: .ghost, fullWidth: true))
                            }
                        }
                    }
                    .padding(12)
                    .background(Color(red: 4 / 255, green: 4 / 255, blue: 4 / 255))
                    .overlay(Rectangle().stroke(WinnColor.border, lineWidth: 1))
                }

                Spacer()

                Button("SAVE CHECK-IN") {
                    let kg: Double? = includeScale
                        ? (store.state.settings.unit == .lbs ? scaleDisplay / 2.20462 : scaleDisplay)
                        : nil
                    store.addCheckIn(fit: fit, note: note, weightKg: kg)
                    dismiss()
                }
                .buttonStyle(PixelButtonStyle(variant: .primary, fullWidth: true))
            }
            .padding(16)
            .background(WinnColor.black.ignoresSafeArea())
            .navigationTitle("CHECK-IN")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("CLOSE") {
                        dismiss()
                    }
                    .font(WinnFont.mono(10, weight: .bold))
                    .foregroundStyle(WinnColor.muted)
                }
            }
            .onAppear {
                if let lastKg = store.latestScaleCheckIn?.weightKg {
                    scaleDisplay = store.state.settings.unit == .lbs ? lastKg * 2.20462 : lastKg
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct SettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: WinnStore
    @ObservedObject private var notifications = NotificationManager.shared

    @State private var apiKeyDraft: String = ""
    @State private var unit: WeightUnit = .kg
    @State private var soundEnabled: Bool = true
    @State private var morningDate: Date = Date()
    @State private var eveningDate: Date = Date()
    @State private var pushToast: String? = nil

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    // Gemini API Key
                    PixelCard {
                        Text("GEMINI AI COACH KEY")
                            .font(WinnFont.mono(10))
                            .foregroundStyle(WinnColor.muted)

                        SecureField(
                            "",
                            text: $apiKeyDraft,
                            prompt: Text("AIzaSy...")
                                .foregroundStyle(WinnColor.muted)
                        )
                        .font(WinnFont.mono(11))
                        .foregroundStyle(.white)
                        .padding(10)
                        .background(WinnColor.black)
                        .overlay(Rectangle().stroke(WinnColor.borderHi, lineWidth: 1))

                        Text("STORED ENCRYPTED IN iOS KEYCHAIN ONLY.")
                            .font(WinnFont.mono(8.5))
                            .foregroundStyle(WinnColor.muted)
                    }

                    // Lock Screen Notifications
                    PixelCard {
                        HStack {
                            Text("LOCK SCREEN NOTIFICATIONS")
                                .font(WinnFont.mono(10))
                                .foregroundStyle(WinnColor.muted)
                            Spacer()
                            Text(statusLabel)
                                .font(WinnFont.mono(9, weight: .bold))
                                .foregroundStyle(notifications.authorizationStatus == .authorized ? WinnColor.green : WinnColor.amber)
                        }

                        if notifications.authorizationStatus != .authorized {
                            Button("ENABLE LOCK SCREEN ALERTS") {
                                Task {
                                    let ok = await notifications.requestPermission()
                                    if ok {
                                        scheduleReminders()
                                        pushToast = "ALERTS ENABLED"
                                    } else {
                                        pushToast = "ALLOW IN iOS SETTINGS > WINN"
                                    }
                                }
                            }
                            .buttonStyle(PixelButtonStyle(variant: .primary, fullWidth: true))
                        }

                        HStack {
                            Text("AM HABIT REMINDER")
                                .font(WinnFont.mono(10))
                                .foregroundStyle(.white)
                            Spacer()
                            DatePicker("", selection: $morningDate, displayedComponents: .hourAndMinute)
                                .labelsHidden()
                                .colorScheme(.dark)
                                .tint(WinnColor.green)
                        }

                        HStack {
                            Text("PM CUT CHECK")
                                .font(WinnFont.mono(10))
                                .foregroundStyle(.white)
                            Spacer()
                            DatePicker("", selection: $eveningDate, displayedComponents: .hourAndMinute)
                                .labelsHidden()
                                .colorScheme(.dark)
                                .tint(WinnColor.green)
                        }

                        Button("TEST LOCK PUSH (FIRES IN 3S)") {
                            HapticsManager.shared.medium(sound: soundEnabled)
                            Task {
                                let ok = await notifications.sendTestLockScreenPush()
                                pushToast = ok ? "SCHEDULED — LOCK YOUR SCREEN NOW" : "PERMISSION NEEDED IN iOS SETTINGS"
                            }
                        }
                        .buttonStyle(PixelButtonStyle(variant: .ghost, fullWidth: true))

                        if let pushToast {
                            Text(pushToast)
                                .font(WinnFont.mono(9, weight: .bold))
                                .foregroundStyle(WinnColor.green)
                        }
                    }

                    // Preferences
                    PixelCard {
                        Text("PREFERENCES")
                            .font(WinnFont.mono(10))
                            .foregroundStyle(WinnColor.muted)

                        HStack(spacing: 6) {
                            ForEach(WeightUnit.allCases, id: \.self) { u in
                                Button(u.label) {
                                    HapticsManager.shared.light(sound: soundEnabled)
                                    unit = u
                                }
                                .buttonStyle(PixelButtonStyle(variant: unit == u ? .primary : .ghost, fullWidth: true))
                            }
                        }

                        Toggle(isOn: $soundEnabled) {
                            Text("PIXEL CLICK SOUND FX")
                                .font(WinnFont.mono(10))
                                .foregroundStyle(.white)
                        }
                        .tint(WinnColor.green)
                    }

                    Button("SAVE SETTINGS") {
                        applySettings()
                        dismiss()
                    }
                    .buttonStyle(PixelButtonStyle(variant: .primary, fullWidth: true))

                    Button("RESET DEMO DATA") {
                        store.resetAllData()
                        dismiss()
                    }
                    .buttonStyle(PixelButtonStyle(variant: .danger, fullWidth: true))
                }
                .padding(16)
            }
            .background(WinnColor.black.ignoresSafeArea())
            .navigationTitle("WINN // SETTINGS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("CLOSE") {
                        dismiss()
                    }
                    .font(WinnFont.mono(10, weight: .bold))
                    .foregroundStyle(WinnColor.muted)
                }
            }
            .task {
                await notifications.refreshStatus()
            }
            .onAppear {
                apiKeyDraft = store.geminiApiKey
                unit = store.state.settings.unit
                soundEnabled = store.state.settings.soundEnabled
                morningDate = Calendar.current.date(
                    bySettingHour: store.state.settings.morningHour,
                    minute: store.state.settings.morningMinute,
                    second: 0,
                    of: Date()
                ) ?? Date()
                eveningDate = Calendar.current.date(
                    bySettingHour: store.state.settings.eveningHour,
                    minute: store.state.settings.eveningMinute,
                    second: 0,
                    of: Date()
                ) ?? Date()
            }
        }
        .preferredColorScheme(.dark)
    }

    private var statusLabel: String {
        switch notifications.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return "ACTIVE"
        case .denied: return "DENIED"
        case .notDetermined: return "OFF"
        @unknown default: return "OFF"
        }
    }

    private func scheduleReminders() {
        let cal = Calendar.current
        let mh = cal.component(.hour, from: morningDate)
        let mm = cal.component(.minute, from: morningDate)
        let eh = cal.component(.hour, from: eveningDate)
        let em = cal.component(.minute, from: eveningDate)
        NotificationManager.shared.scheduleDailyReminders(
            morningHour: mh,
            morningMinute: mm,
            eveningHour: eh,
            eveningMinute: em
        )
    }

    private func applySettings() {
        let cal = Calendar.current
        store.updateGeminiKey(apiKeyDraft)
        store.state.settings.unit = unit
        store.state.settings.soundEnabled = soundEnabled
        store.state.settings.morningHour = cal.component(.hour, from: morningDate)
        store.state.settings.morningMinute = cal.component(.minute, from: morningDate)
        store.state.settings.eveningHour = cal.component(.hour, from: eveningDate)
        store.state.settings.eveningMinute = cal.component(.minute, from: eveningDate)
        store.save()
        HapticsManager.shared.success(sound: soundEnabled)
        if notifications.authorizationStatus == .authorized {
            scheduleReminders()
        }
    }
}
