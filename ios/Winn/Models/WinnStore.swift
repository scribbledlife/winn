import Foundation
import Observation

enum WeightUnit: String, Codable, CaseIterable {
    case kg
    case lbs

    var label: String { rawValue.uppercased() }
}

enum FitFeel: String, Codable, CaseIterable, Identifiable {
    case tighter = "TIGHTER"
    case steady = "STEADY"
    case bloated = "BLOATED"

    var id: String { rawValue }
}

enum DailyRuleId: String, Codable, CaseIterable, Identifiable {
    case protein
    case snacks
    case water

    var id: String { rawValue }

    var title: String {
        switch self {
        case .protein: return "PROTEIN AT EVERY MEAL"
        case .snacks: return "PORTIONED SNACKS ONLY"
        case .water: return "2.5L DESK WATER BOTTLE"
        }
    }

    var subtitle: String {
        switch self {
        case .protein: return "DAL · PANEER · DAHI · SOYA · SPROUTS"
        case .snacks: return "1 FRUIT + 1 CUPPED BOWL CHANA/MAKHANA"
        case .water: return "REFILLED & FINISHED BEFORE BED"
        }
    }
}

struct MovementRoutine: Identifiable, Hashable {
    let id: String
    let code: String
    let name: String
    let detail: String

    static let all: [MovementRoutine] = [
        MovementRoutine(id: "squats", code: "01", name: "CHAIR SQUATS", detail: "3 × 15 REPS // 30S REST"),
        MovementRoutine(id: "pushups", code: "02", name: "DESK INCLINE PUSH-UPS", detail: "3 × 10 REPS // 30S REST"),
        MovementRoutine(id: "cardio", code: "03", name: "MARCH + HIGH KNEES", detail: "30S FAST // 30S EASY"),
        MovementRoutine(id: "walk", code: "04", name: "BRISK PACE WALK", detail: "INDOOR / OUTDOOR STEADY")
    ]
}

enum IBSubject: String, CaseIterable, Identifiable {
    case mathAA = "MATH AA"
    case bioHL = "BIO HL"
    case tok = "TOK"
    case hlEssay = "HL ESSAY"
    case pastPapers = "PAST PAPERS"

    var id: String { rawValue }
}

struct CheckInEntry: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var date: String
    var fit: FitFeel
    var note: String
    var weightKg: Double?
}

struct DayHistoryRecord: Codable, Identifiable, Hashable {
    var id: String { date }
    var date: String
    var rulesHit: Int
    var movementMinutes: Int

    var score: Int {
        rulesHit * 25 + (movementMinutes >= 5 ? 25 : 0)
    }
}

struct DailyLog: Codable {
    var date: String
    var proteinDone: Bool
    var snacksDone: Bool
    var waterDone: Bool
    var movementMinutes: Int
    var movementSessions: Int
    var studyMinutes: Int
    var studySessions: Int
    var studyBySubject: [String: Int]
    var pendingMovementGate: Bool

    var rulesDoneCount: Int {
        [proteinDone, snacksDone, waterDone].filter { $0 }.count
    }

    var executionScore: Int {
        rulesDoneCount * 25 + (movementMinutes >= 5 ? 25 : 0)
    }

    func isDone(_ rule: DailyRuleId) -> Bool {
        switch rule {
        case .protein: return proteinDone
        case .snacks: return snacksDone
        case .water: return waterDone
        }
    }

    mutating func toggle(_ rule: DailyRuleId) {
        switch rule {
        case .protein: proteinDone.toggle()
        case .snacks: snacksDone.toggle()
        case .water: waterDone.toggle()
        }
    }
}

struct WinnSettings: Codable {
    var unit: WeightUnit = .kg
    var goalWeightKg: Double = 68.0
    var soundEnabled: Bool = true
    var requireMovementForBreak: Bool = true
    var morningHour: Int = 7
    var morningMinute: Int = 30
    var eveningHour: Int = 20
    var eveningMinute: Int = 30
}

enum CoachRole: String, Codable {
    case user
    case assistant
}

enum CoachMessageMode: String, Codable {
    case live
    case demo
    case error
}

struct CoachMessage: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var role: CoachRole
    var timestamp: String
    var text: String
    var mode: CoachMessageMode = .demo
}

struct ActiveTimersState: Codable {
    var selectedRoutineId: String = "squats"
    var moveDurationMin: Int = 5
    var moveRemainingSec: Int = 300
    var moveEndDate: Date? = nil

    var selectedSubject: String = IBSubject.mathAA.rawValue
    var studyDurationMin: Int = 45
    var studyRemainingSec: Int = 2700
    var studyEndDate: Date? = nil

    var breakRemainingSec: Int = 0
    var breakEndDate: Date? = nil
}

struct PersistedWinnState: Codable {
    var settings: WinnSettings
    var checkIns: [CheckInEntry]
    var history: [DayHistoryRecord]
    var daily: DailyLog
    var breakBankMinutes: Int
    var coachMessages: [CoachMessage]
    var timers: ActiveTimersState
}

struct WinnTelemetrySnapshot {
    let streak: Int
    let todayScore: Int
    let rulesDone: Int
    let proteinDone: Bool
    let snacksDone: Bool
    let waterDone: Bool
    let movementMinutes: Int
    let studyMinutes: Int
    let lastFitDisplay: String
    let lastScaleDisplay: String
}

@MainActor
@Observable
final class WinnStore {
    var state: PersistedWinnState
    var geminiApiKey: String
    var isCoachLoading: Bool = false

    private static let storageKey = "winn_ios_persisted_v1"

    init() {
        self.geminiApiKey = KeychainService.loadGeminiKey()
        if let data = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(PersistedWinnState.self, from: data) {
            self.state = decoded
        } else {
            self.state = Self.makeInitialState()
        }
        rolloverDayIfNeeded()
        save()
    }

    static func localDateKey(for date: Date = Date()) -> String {
        let fmt = DateFormatter()
        fmt.calendar = Calendar(identifier: .gregorian)
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.timeZone = .current
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: date)
    }

    static func daysAgoKey(_ daysAgo: Int) -> String {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()
        return localDateKey(for: date)
    }

    static func currentTimeShort() -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "HH:mm"
        return fmt.string(from: Date())
    }

    static func makeInitialState() -> PersistedWinnState {
        let today = localDateKey()
        let sampleHistory: [(Int, Int, Int)] = [
            (13, 2, 5), (12, 3, 10), (11, 1, 0), (10, 3, 5),
            (9, 2, 10), (8, 3, 10), (7, 3, 5), (6, 2, 10),
            (5, 3, 15), (4, 3, 10), (3, 2, 10), (2, 3, 5), (1, 3, 10)
        ]

        return PersistedWinnState(
            settings: WinnSettings(),
            checkIns: [
                CheckInEntry(date: daysAgoKey(12), fit: .steady, note: "STARTED NO-SCALE TRACKING", weightKg: 75.4),
                CheckInEntry(date: daysAgoKey(5), fit: .tighter, note: "SHIRT LOOSER AT WAIST", weightKg: nil)
            ],
            history: sampleHistory.map { DayHistoryRecord(date: daysAgoKey($0.0), rulesHit: $0.1, movementMinutes: $0.2) },
            daily: DailyLog(
                date: today,
                proteinDone: false,
                snacksDone: false,
                waterDone: false,
                movementMinutes: 0,
                movementSessions: 0,
                studyMinutes: 0,
                studySessions: 0,
                studyBySubject: [:],
                pendingMovementGate: false
            ),
            breakBankMinutes: 10,
            coachMessages: [
                CoachMessage(
                    role: .assistant,
                    timestamp: currentTimeShort(),
                    text: "WINN COACH READY (NO-SCALE MODE).\n\nLOG YOUR 3 NON-NEGOTIABLES + 5M MOVEMENT EACH DAY TO BUILD YOUR CUT STREAK.\n\nADD YOUR GEMINI API KEY IN SETTINGS FOR LIVE PERSONALIZED COACHING.",
                    mode: .demo
                )
            ],
            timers: ActiveTimersState()
        )
    }

    func save() {
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    func rolloverDayIfNeeded() {
        let today = Self.localDateKey()
        guard state.daily.date != today else { return }
        let previous = state.daily
        state.history.append(
            DayHistoryRecord(
                date: previous.date,
                rulesHit: previous.rulesDoneCount,
                movementMinutes: previous.movementMinutes
            )
        )
        if state.history.count > 30 {
            state.history = Array(state.history.suffix(30))
        }
        state.daily = DailyLog(
            date: today,
            proteinDone: false,
            snacksDone: false,
            waterDone: false,
            movementMinutes: 0,
            movementSessions: 0,
            studyMinutes: 0,
            studySessions: 0,
            studyBySubject: [:],
            pendingMovementGate: false
        )
        save()
    }

    var cutStreak: Int {
        let byDate = Dictionary(uniqueKeysWithValues: state.history.map { ($0.date, $0) })
        var streak = state.daily.executionScore >= 75 ? 1 : 0
        for i in 1...60 {
            let key = Self.daysAgoKey(i)
            guard let rec = byDate[key], rec.score >= 75 else { break }
            streak += 1
        }
        return streak
    }

    var latestFitCheckIn: CheckInEntry? {
        state.checkIns.last
    }

    var latestScaleCheckIn: CheckInEntry? {
        state.checkIns.last(where: { $0.weightKg != nil })
    }

    var fourteenDayRecords: [DayHistoryRecord] {
        let todayRec = DayHistoryRecord(
            date: state.daily.date,
            rulesHit: state.daily.rulesDoneCount,
            movementMinutes: state.daily.movementMinutes
        )
        return Array(state.history.suffix(13)) + [todayRec]
    }

    func formatWeight(_ kg: Double?) -> String {
        guard let kg else { return "--" }
        let val = state.settings.unit == .lbs ? kg * 2.20462 : kg
        return String(format: "%.1f", val)
    }

    // MARK: - Actions

    func toggleRule(_ rule: DailyRuleId) {
        rolloverDayIfNeeded()
        state.daily.toggle(rule)
        if state.daily.isDone(rule) {
            HapticsManager.shared.success(sound: state.settings.soundEnabled)
        } else {
            HapticsManager.shared.light(sound: state.settings.soundEnabled)
        }
        save()
    }

    func addCheckIn(fit: FitFeel, note: String, weightKg: Double?) {
        rolloverDayIfNeeded()
        let entry = CheckInEntry(
            date: Self.localDateKey(),
            fit: fit,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
            weightKg: weightKg
        )
        state.checkIns.append(entry)
        HapticsManager.shared.success(sound: state.settings.soundEnabled)
        save()
    }

    func completeMovement(minutes: Int) {
        rolloverDayIfNeeded()
        let bonus = state.daily.pendingMovementGate ? 10 : 5
        state.daily.movementMinutes += minutes
        state.daily.movementSessions += 1
        state.daily.pendingMovementGate = false
        state.breakBankMinutes += bonus
        state.timers.moveEndDate = nil
        state.timers.moveRemainingSec = state.timers.moveDurationMin * 60
        NotificationManager.shared.cancelAlert(id: NotificationManager.movementTimerId)
        HapticsManager.shared.success(sound: state.settings.soundEnabled)
        save()
    }

    func completeStudy(subject: String, minutes: Int) {
        rolloverDayIfNeeded()
        state.daily.studyMinutes += minutes
        state.daily.studySessions += 1
        state.daily.studyBySubject[subject, default: 0] += minutes
        if state.settings.requireMovementForBreak {
            state.daily.pendingMovementGate = true
        } else {
            state.breakBankMinutes += 10
        }
        state.timers.studyEndDate = nil
        state.timers.studyRemainingSec = state.timers.studyDurationMin * 60
        NotificationManager.shared.cancelAlert(id: NotificationManager.studyTimerId)
        HapticsManager.shared.success(sound: state.settings.soundEnabled)
        save()
    }

    func startBreak(minutes: Int) {
        guard state.breakBankMinutes >= minutes, state.timers.breakEndDate == nil else { return }
        state.breakBankMinutes -= minutes
        let sec = minutes * 60
        state.timers.breakRemainingSec = sec
        state.timers.breakEndDate = Date().addingTimeInterval(TimeInterval(sec))
        NotificationManager.shared.scheduleTimerAlert(
            id: NotificationManager.breakTimerId,
            title: "WINN // BREAK OVER",
            body: "PUT THE PHONE DOWN. BACK TO EXECUTION.",
            afterSeconds: TimeInterval(sec)
        )
        HapticsManager.shared.medium(sound: state.settings.soundEnabled)
        save()
    }

    func endBreakEarly() {
        state.timers.breakEndDate = nil
        state.timers.breakRemainingSec = 0
        NotificationManager.shared.cancelAlert(id: NotificationManager.breakTimerId)
        HapticsManager.shared.light(sound: state.settings.soundEnabled)
        save()
    }

    func syncActiveTimers(now: Date = Date()) {
        // Movement
        if let end = state.timers.moveEndDate {
            let rem = Int(ceil(end.timeIntervalSince(now)))
            if rem <= 0 {
                completeMovement(minutes: state.timers.moveDurationMin)
            } else {
                state.timers.moveRemainingSec = rem
            }
        }
        // Study
        if let end = state.timers.studyEndDate {
            let rem = Int(ceil(end.timeIntervalSince(now)))
            if rem <= 0 {
                completeStudy(subject: state.timers.selectedSubject, minutes: state.timers.studyDurationMin)
            } else {
                state.timers.studyRemainingSec = rem
            }
        }
        // Break
        if let end = state.timers.breakEndDate {
            let rem = Int(ceil(end.timeIntervalSince(now)))
            if rem <= 0 {
                state.timers.breakEndDate = nil
                state.timers.breakRemainingSec = 0
                HapticsManager.shared.warning(sound: state.settings.soundEnabled)
                save()
            } else {
                state.timers.breakRemainingSec = rem
            }
        }
    }

    func updateGeminiKey(_ key: String) {
        let clean = key.trimmingCharacters(in: .whitespacesAndNewlines)
        geminiApiKey = clean
        KeychainService.saveGeminiKey(clean)
    }

    func sendCoachPrompt(_ rawPrompt: String) async {
        let prompt = rawPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty, !isCoachLoading else { return }

        HapticsManager.shared.medium(sound: state.settings.soundEnabled)
        let userMsg = CoachMessage(
            role: .user,
            timestamp: Self.currentTimeShort(),
            text: prompt,
            mode: .live
        )
        let priorHistory = state.coachMessages
        state.coachMessages.append(userMsg)
        isCoachLoading = true
        save()

        let scaleDisplay: String
        if let sc = latestScaleCheckIn, let kg = sc.weightKg {
            scaleDisplay = "\(formatWeight(kg)) \(state.settings.unit.label) (\(sc.date.suffix(5)))"
        } else {
            scaleDisplay = "NONE LOGGED"
        }

        let fitDisplay: String
        if let fit = latestFitCheckIn {
            fitDisplay = fit.note.isEmpty ? fit.fit.rawValue : "\(fit.fit.rawValue) (\(fit.note))"
        } else {
            fitDisplay = "NONE"
        }

        let snapshot = WinnTelemetrySnapshot(
            streak: cutStreak,
            todayScore: state.daily.executionScore,
            rulesDone: state.daily.rulesDoneCount,
            proteinDone: state.daily.proteinDone,
            snacksDone: state.daily.snacksDone,
            waterDone: state.daily.waterDone,
            movementMinutes: state.daily.movementMinutes,
            studyMinutes: state.daily.studyMinutes,
            lastFitDisplay: fitDisplay,
            lastScaleDisplay: scaleDisplay
        )

        let reply = await GeminiService.ask(
            prompt: prompt,
            history: priorHistory,
            telemetry: snapshot,
            apiKey: geminiApiKey
        )

        let assistantMsg = CoachMessage(
            role: .assistant,
            timestamp: Self.currentTimeShort(),
            text: reply.text,
            mode: reply.mode
        )
        state.coachMessages.append(assistantMsg)
        isCoachLoading = false
        if reply.mode == .error {
            HapticsManager.shared.warning(sound: state.settings.soundEnabled)
        } else {
            HapticsManager.shared.light(sound: state.settings.soundEnabled)
        }
        save()
    }

    func resetAllData() {
        HapticsManager.shared.warning(sound: state.settings.soundEnabled)
        NotificationManager.shared.cancelAlert(id: NotificationManager.movementTimerId)
        NotificationManager.shared.cancelAlert(id: NotificationManager.studyTimerId)
        NotificationManager.shared.cancelAlert(id: NotificationManager.breakTimerId)
        state = Self.makeInitialState()
        save()
    }
}
