import SwiftUI

struct TodayView: View {
    @Bindable var store: WinnStore
    var onOpenCheckIn: () -> Void

    @State private var selectedDayIndex: Int = 13

    private var todayScore: Int { store.state.daily.executionScore }
    private var filledSegments: Int {
        Int((Double(todayScore) / 100.0 * 16.0).rounded())
    }
    private var currentRoutine: MovementRoutine {
        MovementRoutine.all.first { $0.id == store.state.timers.selectedRoutineId } ?? MovementRoutine.all[0]
    }
    private var isMoveRunning: Bool { store.state.timers.moveEndDate != nil }
    private var moveTotalSec: Int { max(1, store.state.timers.moveDurationMin * 60) }
    private var moveProgress: Double {
        let elapsed = moveTotalSec - store.state.timers.moveRemainingSec
        return min(1.0, max(0.0, Double(elapsed) / Double(moveTotalSec)))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                heroCard
                rulesCard
                movementCard
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .background(WinnColor.black)
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        PixelCard(
            borderColor: WinnColor.borderHi,
            backgroundColor: Color(red: 5 / 255, green: 5 / 255, blue: 5 / 255),
            showCornerTicks: true
        ) {
            HStack {
                Text("PRIORITY 01 // NO-SCALE CUT")
                    .font(WinnFont.mono(10))
                    .foregroundStyle(WinnColor.muted)
                Spacer()
                Text("TODAY \(todayScore)%")
                    .font(WinnFont.mono(9, weight: .bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .foregroundStyle(todayScore >= 75 ? WinnColor.green : WinnColor.amber)
                    .background(todayScore >= 75 ? WinnColor.greenDim : WinnColor.amberDim)
                    .overlay(
                        Rectangle()
                            .stroke((todayScore >= 75 ? WinnColor.green : WinnColor.amber).opacity(0.45), lineWidth: 1)
                    )
            }

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("\(store.cutStreak)")
                            .font(WinnFont.pixel(36, bold: true))
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())
                        Text("DAY CUT STREAK")
                            .font(WinnFont.pixel(12))
                            .foregroundStyle(WinnColor.muted)
                    }

                    HStack(spacing: 4) {
                        Text("FIT:")
                            .foregroundStyle(WinnColor.muted)
                        Text(store.latestFitCheckIn?.fit.rawValue ?? "UNLOGGED")
                            .foregroundStyle(.white)
                        if let sc = store.latestScaleCheckIn, let kg = sc.weightKg {
                            Text("· SCALE \(store.formatWeight(kg))\(store.state.settings.unit.label)")
                                .foregroundStyle(WinnColor.muted)
                        }
                    }
                    .font(WinnFont.mono(10))
                }

                Spacer()

                Button("+ CHECK-IN") {
                    HapticsManager.shared.medium(sound: store.state.settings.soundEnabled)
                    onOpenCheckIn()
                }
                .buttonStyle(PixelButtonStyle(variant: .primary))
            }

            // 16-Segment Execution Bar
            VStack(spacing: 5) {
                HStack {
                    Text("DAILY DEFICIT EXECUTION (75%+ LOCKS STREAK)")
                        .font(WinnFont.mono(8.5))
                        .foregroundStyle(WinnColor.muted)
                    Spacer()
                    Text("\(todayScore)%")
                        .font(WinnFont.mono(9, weight: .bold))
                        .foregroundStyle(WinnColor.green)
                }

                HStack(spacing: 3) {
                    ForEach(0..<16, id: \.self) { idx in
                        Rectangle()
                            .fill(idx < filledSegments ? WinnColor.green : Color(red: 23 / 255, green: 23 / 255, blue: 23 / 255))
                            .frame(height: 8)
                            .animation(.easeOut(duration: 0.2).delay(Double(idx) * 0.015), value: filledSegments)
                    }
                }
                .padding(4)
                .background(WinnColor.black)
                .overlay(Rectangle().stroke(WinnColor.border, lineWidth: 1))
            }

            consistencyMatrix
        }
    }

    private var consistencyMatrix: some View {
        let records = store.fourteenDayRecords
        let safeIdx = min(selectedDayIndex, max(0, records.count - 1))
        let active = records.isEmpty ? nil : records[safeIdx]

        return VStack(spacing: 6) {
            Rectangle()
                .fill(Color(red: 24 / 255, green: 24 / 255, blue: 24 / 255))
                .frame(height: 1)

            HStack {
                Text("14D DEFICIT CONSISTENCY")
                    .font(WinnFont.mono(9))
                    .foregroundStyle(WinnColor.muted)
                Spacer()
                if let active {
                    let isToday = safeIdx == records.count - 1
                    Text("\(isToday ? "TODAY" : String(active.date.suffix(5))) // \(active.score)% (\(active.rulesHit)/3 · \(active.movementMinutes)M)")
                        .font(WinnFont.mono(9, weight: .bold))
                        .foregroundStyle(WinnColor.green)
                }
            }

            HStack(spacing: 4) {
                ForEach(Array(records.enumerated()), id: \.element.id) { idx, rec in
                    let isSelected = idx == safeIdx
                    let isToday = idx == records.count - 1
                    let score = rec.score
                    let barColor: Color = score == 100
                        ? WinnColor.green
                        : score >= 75
                            ? WinnColor.green.opacity(0.65)
                            : score >= 25
                                ? WinnColor.amber.opacity(0.75)
                                : Color(red: 43 / 255, green: 43 / 255, blue: 43 / 255)

                    Button {
                        selectedDayIndex = idx
                        HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                    } label: {
                        GeometryReader { geo in
                            ZStack(alignment: .bottom) {
                                Rectangle()
                                    .fill(Color(red: 16 / 255, green: 16 / 255, blue: 16 / 255))
                                Rectangle()
                                    .fill(barColor)
                                    .frame(height: geo.size.height * max(0.12, CGFloat(score) / 100.0))
                            }
                        }
                        .frame(height: 44)
                        .overlay(
                            Rectangle().stroke(
                                isSelected ? Color.white : (isToday ? WinnColor.green.opacity(0.55) : Color(red: 30 / 255, green: 30 / 255, blue: 30 / 255)),
                                lineWidth: 1
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(6)
            .background(Color(red: 2 / 255, green: 2 / 255, blue: 2 / 255))
            .overlay(Rectangle().stroke(Color(red: 26 / 255, green: 26 / 255, blue: 26 / 255), lineWidth: 1))
        }
    }

    // MARK: - Daily Non-Negotiables

    private var rulesCard: some View {
        let doneCount = store.state.daily.rulesDoneCount
        return PixelCard {
            HStack {
                Text("DAILY NON-NEGOTIABLES")
                    .font(WinnFont.mono(10))
                    .foregroundStyle(WinnColor.muted)
                Spacer()
                Text("\(doneCount)/3 LOCKED")
                    .font(WinnFont.mono(10, weight: .bold))
                    .foregroundStyle(doneCount == 3 ? WinnColor.green : .white)
            }

            VStack(spacing: 7) {
                ForEach(DailyRuleId.allCases) { rule in
                    let checked = store.state.daily.isDone(rule)
                    Button {
                        store.toggleRule(rule)
                    } label: {
                        HStack(spacing: 10) {
                            ZStack {
                                Rectangle()
                                    .fill(checked ? WinnColor.green : WinnColor.black)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        Rectangle()
                                            .stroke(checked ? WinnColor.green : Color(red: 68 / 255, green: 68 / 255, blue: 68 / 255), lineWidth: 1)
                                    )
                                if checked {
                                    PixelIcons.check(size: 12)
                                        .foregroundStyle(.black)
                                }
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(rule.title)
                                    .font(WinnFont.mono(11, weight: .bold))
                                    .foregroundStyle(checked ? WinnColor.green : .white)
                                Text(rule.subtitle)
                                    .font(WinnFont.mono(9))
                                    .foregroundStyle(WinnColor.muted)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .background(checked ? WinnColor.green.opacity(0.06) : Color(red: 3 / 255, green: 3 / 255, blue: 3 / 255))
                        .overlay(
                            Rectangle()
                                .stroke(checked ? WinnColor.green.opacity(0.45) : WinnColor.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Standalone Movement / Fat-Burn

    private var movementCard: some View {
        PixelCard(borderColor: store.state.daily.pendingMovementGate ? WinnColor.amber : WinnColor.border) {
            HStack {
                HStack(spacing: 5) {
                    PixelIcons.bolt(size: 12)
                        .foregroundStyle(WinnColor.green)
                    Text("MOVEMENT // FAT-BURN")
                        .font(WinnFont.mono(10))
                        .foregroundStyle(WinnColor.muted)
                }
                Spacer()
                Text("TODAY: \(store.state.daily.movementMinutes)M")
                    .font(WinnFont.mono(10, weight: .bold))
                    .foregroundStyle(.white)
            }

            if store.state.daily.pendingMovementGate {
                Text("STUDY BLOCK DONE — CLEAR MOVEMENT TO UNLOCK +10M BREAK")
                    .font(WinnFont.mono(9, weight: .bold))
                    .foregroundStyle(WinnColor.amber)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(WinnColor.amberDim)
                    .overlay(Rectangle().stroke(WinnColor.amber.opacity(0.45), lineWidth: 1))
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                ForEach(MovementRoutine.all) { r in
                    let active = store.state.timers.selectedRoutineId == r.id
                    Button {
                        guard !isMoveRunning else { return }
                        HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                        store.state.timers.selectedRoutineId = r.id
                        store.save()
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(r.code)
                                .font(WinnFont.mono(9))
                                .foregroundStyle(WinnColor.muted)
                            Text(r.name)
                                .font(WinnFont.mono(9, weight: .bold))
                                .foregroundStyle(active ? .white : WinnColor.muted)
                                .lineLimit(1)
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(active ? WinnColor.green.opacity(0.06) : Color(red: 4 / 255, green: 4 / 255, blue: 4 / 255))
                        .overlay(Rectangle().stroke(active ? WinnColor.green : WinnColor.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .disabled(isMoveRunning)
                }
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(currentRoutine.name)
                        .font(WinnFont.mono(10, weight: .bold))
                        .foregroundStyle(.white)
                    Text(currentRoutine.detail)
                        .font(WinnFont.mono(9))
                        .foregroundStyle(WinnColor.muted)
                }

                Spacer()

                HStack(spacing: 4) {
                    ForEach([5, 10, 15], id: \.self) { m in
                        let selected = store.state.timers.moveDurationMin == m
                        Button("\(m)M") {
                            guard !isMoveRunning else { return }
                            HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                            store.state.timers.moveDurationMin = m
                            store.state.timers.moveRemainingSec = m * 60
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
            }

            HStack {
                Text(Self.formatClock(store.state.timers.moveRemainingSec))
                    .font(WinnFont.pixel(26, bold: true))
                    .foregroundStyle(isMoveRunning ? WinnColor.green : .white)

                Spacer()

                HStack(spacing: 5) {
                    Button {
                        toggleMoveTimer()
                    } label: {
                        HStack(spacing: 5) {
                            if isMoveRunning {
                                PixelIcons.pause(size: 12)
                            } else {
                                PixelIcons.play(size: 12)
                            }
                            Text(isMoveRunning ? "PAUSE" : "START")
                        }
                    }
                    .buttonStyle(PixelButtonStyle(variant: .primary))

                    Button {
                        resetMoveTimer()
                    } label: {
                        PixelIcons.reset(size: 12)
                    }
                    .buttonStyle(PixelButtonStyle(variant: .ghost))

                    Button("DONE") {
                        store.completeMovement(minutes: store.state.timers.moveDurationMin)
                    }
                    .buttonStyle(PixelButtonStyle(variant: .ghost))
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(red: 22 / 255, green: 22 / 255, blue: 22 / 255))
                    Rectangle()
                        .fill(WinnColor.green)
                        .frame(width: geo.size.width * moveProgress)
                }
            }
            .frame(height: 4)
        }
    }

    private func toggleMoveTimer() {
        if isMoveRunning {
            HapticsManager.shared.medium(sound: store.state.settings.soundEnabled)
            store.state.timers.moveEndDate = nil
            NotificationManager.shared.cancelAlert(id: NotificationManager.movementTimerId)
        } else {
            HapticsManager.shared.medium(sound: store.state.settings.soundEnabled)
            let sec = max(1, store.state.timers.moveRemainingSec)
            store.state.timers.moveEndDate = Date().addingTimeInterval(TimeInterval(sec))
            NotificationManager.shared.scheduleTimerAlert(
                id: NotificationManager.movementTimerId,
                title: "WINN // MOVEMENT COMPLETE",
                body: "\(store.state.timers.moveDurationMin)M \(currentRoutine.name) FINISHED. STREAK MOMENTUM LOCKED.",
                afterSeconds: TimeInterval(sec)
            )
        }
        store.save()
    }

    private func resetMoveTimer() {
        HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
        store.state.timers.moveEndDate = nil
        store.state.timers.moveRemainingSec = store.state.timers.moveDurationMin * 60
        NotificationManager.shared.cancelAlert(id: NotificationManager.movementTimerId)
        store.save()
    }

    static func formatClock(_ sec: Int) -> String {
        let m = sec / 60
        let s = sec % 60
        return String(format: "%02d:%02d", m, s)
    }
}
