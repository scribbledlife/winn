import SwiftUI

struct FocusView: View {
    @Bindable var store: WinnStore
    var onJumpToMovement: () -> Void

    private var isStudyRunning: Bool { store.state.timers.studyEndDate != nil }
    private var isBreakRunning: Bool { store.state.timers.breakEndDate != nil }

    private var studyTotalSec: Int { max(1, store.state.timers.studyDurationMin * 60) }
    private var studyFilledBlocks: Int {
        let elapsed = studyTotalSec - store.state.timers.studyRemainingSec
        let pct = min(1.0, max(0.0, Double(elapsed) / Double(studyTotalSec)))
        return Int((pct * 20.0).rounded())
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                studyTimerCard
                breakBankCard
                subjectBreakdownCard
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .background(WinnColor.black)
    }

    // MARK: - Study Timer

    private var studyTimerCard: some View {
        PixelCard(
            borderColor: WinnColor.borderHi,
            backgroundColor: Color(red: 5 / 255, green: 5 / 255, blue: 5 / 255),
            showCornerTicks: true
        ) {
            HStack {
                Text("PRIORITY 02 // IB FOCUS")
                    .font(WinnFont.mono(10))
                    .foregroundStyle(WinnColor.muted)
                Spacer()
                Text("\(store.state.daily.studyMinutes)M TODAY")
                    .font(WinnFont.mono(9, weight: .bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .foregroundStyle(WinnColor.amber)
                    .background(WinnColor.amberDim)
                    .overlay(Rectangle().stroke(WinnColor.amber.opacity(0.45), lineWidth: 1))
            }

            // Subject pills
            FlowSubjectsRow(
                subjects: IBSubject.allCases.map(\.rawValue),
                selected: store.state.timers.selectedSubject,
                disabled: isStudyRunning
            ) { subj in
                HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                store.state.timers.selectedSubject = subj
                store.save()
            }

            VStack(spacing: 8) {
                Text("\(store.state.timers.selectedSubject) // DEEP WORK")
                    .font(WinnFont.mono(9))
                    .foregroundStyle(WinnColor.muted)

                Text(TodayView.formatClock(store.state.timers.studyRemainingSec))
                    .font(WinnFont.pixel(44, bold: true))
                    .foregroundStyle(isStudyRunning ? WinnColor.amber : .white)

                HStack(spacing: 3) {
                    ForEach(0..<20, id: \.self) { idx in
                        Rectangle()
                            .fill(idx < studyFilledBlocks ? WinnColor.amber : Color(red: 23 / 255, green: 23 / 255, blue: 23 / 255))
                            .frame(height: 8)
                    }
                }
                .padding(4)
                .background(WinnColor.black)
                .overlay(Rectangle().stroke(WinnColor.border, lineWidth: 1))
            }
            .padding(.vertical, 6)

            HStack {
                HStack(spacing: 4) {
                    ForEach([25, 45, 60], id: \.self) { m in
                        let selected = store.state.timers.studyDurationMin == m
                        Button("\(m)M") {
                            guard !isStudyRunning else { return }
                            HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                            store.state.timers.studyDurationMin = m
                            store.state.timers.studyRemainingSec = m * 60
                            store.save()
                        }
                        .font(WinnFont.mono(9, weight: .bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 5)
                        .foregroundStyle(selected ? .white : WinnColor.muted)
                        .background(selected ? Color(red: 23 / 255, green: 23 / 255, blue: 23 / 255) : Color(red: 4 / 255, green: 4 / 255, blue: 4 / 255))
                        .overlay(Rectangle().stroke(selected ? Color.white : WinnColor.border, lineWidth: 1))
                    }
                }

                Spacer()

                HStack(spacing: 5) {
                    Button {
                        toggleStudyTimer()
                    } label: {
                        HStack(spacing: 5) {
                            if isStudyRunning {
                                PixelIcons.pause(size: 12)
                            } else {
                                PixelIcons.play(size: 12)
                            }
                            Text(isStudyRunning ? "PAUSE" : "LOCK IN")
                        }
                    }
                    .buttonStyle(PixelButtonStyle(variant: .amber))

                    Button {
                        resetStudyTimer()
                    } label: {
                        PixelIcons.reset(size: 12)
                    }
                    .buttonStyle(PixelButtonStyle(variant: .ghost))

                    Button("+LOG") {
                        store.completeStudy(
                            subject: store.state.timers.selectedSubject,
                            minutes: store.state.timers.studyDurationMin
                        )
                    }
                    .buttonStyle(PixelButtonStyle(variant: .ghost))
                }
            }
        }
    }

    // MARK: - Break Bank

    private var breakBankCard: some View {
        PixelCard {
            HStack {
                Text("CONTROLLED BREAK BANK")
                    .font(WinnFont.mono(10))
                    .foregroundStyle(WinnColor.muted)
                Spacer()
                Text("\(store.state.breakBankMinutes)M AVAIL")
                    .font(WinnFont.pixel(14, bold: true))
                    .foregroundStyle(WinnColor.green)
            }

            if store.state.daily.pendingMovementGate && store.state.settings.requireMovementForBreak {
                Button {
                    HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                    onJumpToMovement()
                } label: {
                    Text("MOVEMENT GATE PENDING — TAP TO CLEAR 5M & CLAIM +10M BREAK →")
                        .font(WinnFont.mono(9, weight: .bold))
                        .foregroundStyle(WinnColor.amber)
                        .multilineTextAlignment(.leading)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(WinnColor.amberDim)
                        .overlay(Rectangle().stroke(WinnColor.amber.opacity(0.45), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            if isBreakRunning {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("GUILT-FREE SCROLLING ACTIVE")
                            .font(WinnFont.mono(9, weight: .bold))
                            .foregroundStyle(WinnColor.amber)
                        Text(TodayView.formatClock(store.state.timers.breakRemainingSec))
                            .font(WinnFont.pixel(24, bold: true))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Button("END EARLY") {
                        store.endBreakEarly()
                    }
                    .buttonStyle(PixelButtonStyle(variant: .ghost))
                }
                .padding(10)
                .background(WinnColor.amberDim)
                .overlay(Rectangle().stroke(WinnColor.amber, lineWidth: 1))
            } else {
                HStack(spacing: 6) {
                    ForEach([5, 10, 15], id: \.self) { mins in
                        Button("SPEND \(mins)M") {
                            store.startBreak(minutes: mins)
                        }
                        .buttonStyle(PixelButtonStyle(variant: .ghost, fullWidth: true))
                        .disabled(store.state.breakBankMinutes < mins)
                        .opacity(store.state.breakBankMinutes < mins ? 0.35 : 1)
                    }
                }
            }

            Rectangle()
                .fill(Color(red: 24 / 255, green: 24 / 255, blue: 24 / 255))
                .frame(height: 1)

            Toggle(isOn: Binding(
                get: { store.state.settings.requireMovementForBreak },
                set: { val in
                    HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                    store.state.settings.requireMovementForBreak = val
                    store.save()
                }
            )) {
                Text("REQUIRE MOVEMENT TO UNLOCK BREAK")
                    .font(WinnFont.mono(9))
                    .foregroundStyle(WinnColor.muted)
            }
            .tint(WinnColor.green)
        }
    }

    // MARK: - Subject Breakdown

    private var subjectBreakdownCard: some View {
        let entries = store.state.daily.studyBySubject.sorted { $0.value > $1.value }
        return PixelCard {
            HStack {
                Text("TODAY BY SUBJECT")
                    .font(WinnFont.mono(10))
                    .foregroundStyle(WinnColor.muted)
                Spacer()
                Text("\(store.state.daily.studySessions) BLOCKS")
                    .font(WinnFont.mono(10, weight: .bold))
                    .foregroundStyle(.white)
            }

            if entries.isEmpty {
                Text("NO BLOCKS LOGGED TODAY YET.")
                    .font(WinnFont.mono(10))
                    .foregroundStyle(WinnColor.muted)
            } else {
                VStack(spacing: 8) {
                    ForEach(entries, id: \.key) { subj, mins in
                        VStack(spacing: 4) {
                            HStack {
                                Text(subj)
                                    .font(WinnFont.mono(9, weight: .bold))
                                    .foregroundStyle(.white)
                                Spacer()
                                Text("\(mins)M")
                                    .font(WinnFont.mono(9, weight: .bold))
                                    .foregroundStyle(WinnColor.amber)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color(red: 22 / 255, green: 22 / 255, blue: 22 / 255))
                                    Rectangle()
                                        .fill(WinnColor.amber)
                                        .frame(width: geo.size.width * min(1.0, CGFloat(mins) / 120.0))
                                }
                            }
                            .frame(height: 4)
                        }
                    }
                }
            }
        }
    }

    private func toggleStudyTimer() {
        if isStudyRunning {
            HapticsManager.shared.medium(sound: store.state.settings.soundEnabled)
            store.state.timers.studyEndDate = nil
            NotificationManager.shared.cancelAlert(id: NotificationManager.studyTimerId)
        } else {
            HapticsManager.shared.medium(sound: store.state.settings.soundEnabled)
            let sec = max(1, store.state.timers.studyRemainingSec)
            store.state.timers.studyEndDate = Date().addingTimeInterval(TimeInterval(sec))
            let body = store.state.settings.requireMovementForBreak
                ? "5M MOVEMENT GATE UNLOCKED — CLEAR IT TO BANK +10M BREAK."
                : "\(store.state.timers.studyDurationMin)M LOGGED // +10M ADDED TO BREAK BANK."
            NotificationManager.shared.scheduleTimerAlert(
                id: NotificationManager.studyTimerId,
                title: "WINN // \(store.state.timers.selectedSubject) DONE",
                body: body,
                afterSeconds: TimeInterval(sec)
            )
        }
        store.save()
    }

    private func resetStudyTimer() {
        HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
        store.state.timers.studyEndDate = nil
        store.state.timers.studyRemainingSec = store.state.timers.studyDurationMin * 60
        NotificationManager.shared.cancelAlert(id: NotificationManager.studyTimerId)
        store.save()
    }
}

private struct FlowSubjectsRow: View {
    let subjects: [String]
    let selected: String
    let disabled: Bool
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 5) {
                ForEach(subjects, id: \.self) { subj in
                    let isSel = subj == selected
                    Button(subj) {
                        onSelect(subj)
                    }
                    .font(WinnFont.mono(9, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .foregroundStyle(isSel ? WinnColor.amber : WinnColor.muted)
                    .background(isSel ? WinnColor.amberDim : Color(red: 4 / 255, green: 4 / 255, blue: 4 / 255))
                    .overlay(Rectangle().stroke(isSel ? WinnColor.amber : WinnColor.border, lineWidth: 1))
                    .disabled(disabled)
                }
            }
        }
    }
}
