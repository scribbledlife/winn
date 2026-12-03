import Foundation

struct GeminiReply {
    let mode: CoachMessageMode
    let text: String
}

enum GeminiService {
    private static let model = "gemini-2.5-flash"

    static func ask(
        prompt: String,
        history: [CoachMessage],
        telemetry: WinnTelemetrySnapshot,
        apiKey: String
    ) async -> GeminiReply {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else {
            try? await Task.sleep(for: .milliseconds(350))
            return GeminiReply(mode: .demo, text: localFallbackReply(prompt: prompt, telemetry: telemetry))
        }

        guard let url = URL(
            string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent?key=\(trimmedKey)"
        ) else {
            return GeminiReply(mode: .error, text: "INVALID GEMINI URL.\n\n" + localFallbackReply(prompt: prompt, telemetry: telemetry))
        }

        let systemText = """
        You are WINN, a direct, no-nonsense personal fat-loss and execution coach for a student building consistent daily habits.
        IMPORTANT: The user does NOT own a weighing scale at home. Never instruct them to weigh themselves daily. Coach them using daily habit execution, visual/clothing fit checks, hunger control, high-protein home portion cues, and zero-equipment movement.
        Keep responses crisp, structured, practical, and concise (under 110 words). No RPG metaphors, no fluff.
        Live Telemetry:
        - Cut Streak (75%+ execution days): \(telemetry.streak) days
        - Today Execution Score: \(telemetry.todayScore)%
        - Today's Rules (\(telemetry.rulesDone)/3): Protein=\(telemetry.proteinDone), PortionedSnacks=\(telemetry.snacksDone), Water2.5L=\(telemetry.waterDone)
        - Today's Movement: \(telemetry.movementMinutes) mins
        - Last Fit Check: \(telemetry.lastFitDisplay)
        - Last Occasional Scale Reading: \(telemetry.lastScaleDisplay)
        - Today's IB Study: \(telemetry.studyMinutes) mins
        Context: Eats home-cooked Indian vegetarian meals (dal, paneer, dahi, soya chunks, sprouts, roti, sabzi). Exercises in bedroom or walks without a gym.
        """

        let recentTurns = history.suffix(8).map { msg in
            [
                "role": msg.role == .user ? "user" : "model",
                "parts": [["text": msg.text]]
            ] as [String: Any]
        }

        var contents = recentTurns
        contents.append([
            "role": "user",
            "parts": [["text": prompt]]
        ])

        let payload: [String: Any] = [
            "systemInstruction": ["parts": [["text": systemText]]],
            "contents": contents,
            "generationConfig": [
                "temperature": 0.65,
                "maxOutputTokens": 300
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 25

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let http = response as? HTTPURLResponse else {
                throw URLError(.badServerResponse)
            }

            guard (200..<300).contains(http.statusCode) else {
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let err = json["error"] as? [String: Any],
                   let msg = err["message"] as? String {
                    throw NSError(domain: "GeminiAPI", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: msg])
                }
                throw NSError(domain: "GeminiAPI", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode)"])
            }

            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let candidates = json["candidates"] as? [[String: Any]],
               let content = candidates.first?["content"] as? [String: Any],
               let parts = content["parts"] as? [[String: Any]],
               let text = parts.first?["text"] as? String {
                return GeminiReply(mode: .live, text: text.trimmingCharacters(in: .whitespacesAndNewlines))
            }

            throw NSError(domain: "GeminiAPI", code: -1, userInfo: [NSLocalizedDescriptionKey: "Empty response"])
        } catch {
            return GeminiReply(
                mode: .error,
                text: "GEMINI ERROR: \(error.localizedDescription)\n\nFALLBACK:\n" + localFallbackReply(prompt: prompt, telemetry: telemetry)
            )
        }
    }

    static func localFallbackReply(prompt: String, telemetry t: WinnTelemetrySnapshot) -> String {
        let q = prompt.lowercased()

        if q.contains("eat") || q.contains("dinner") || q.contains("food") || q.contains("meal") {
            return """
            DINNER PROTOCOL (NO-SCALE CUT // STREAK \(t.streak)D):
            • PROTEIN FIRST: 150G PANEER BHURJI OR 2 BOWLS THICK DAL + ROASTED SOYA CHUNKS.
            • CARBS: CAP AT 1–2 PHULKAS (NO EXTRA GHEE) OR 1 SMALL RICE BOWL.
            • FILLER: CUCUMBER/TOMATO SALAD FIRST SO FULLNESS HITS EARLY.
            \(t.snacksDone ? "SNACKS RULE DONE—CLOSE KITCHEN AFTER DINNER." : "IF HUNGRY LATER: 1 BOWL PLAIN DAHI OR 1 CUPPED BOWL MAKHANA ONLY.")
            """
        }

        if q.contains("scale") || q.contains("stall") || q.contains("progress") || q.contains("track") {
            return """
            TRACKING WITHOUT A SCALE (STREAK: \(t.streak)D):
            WATCH 3 REAL FAT-LOSS SIGNALS:
            1. WAIST / BELT NOTCH & T-SHIRT FIT EVERY SUNDAY MORNING.
            2. CLEAN MORNING HUNGER + STEADY ENERGY.
            3. 75%+ EXECUTION SCORE FOR 14 STRAIGHT DAYS = GUARANTEED FAT LOSS.
            """
        }

        if q.contains("burn") || q.contains("workout") || q.contains("move") || q.contains("room") {
            return """
            10-MIN BEDROOM CIRCUIT (NO EQUIPMENT):
            • 45S CHAIR SQUATS / 15S REST
            • 45S DESK INCLINE PUSH-UPS / 15S REST
            • 45S FAST HIGH KNEES / 15S REST
            • 45S PLANK HOLD / 15S REST
            REPEAT ×2 + 2M FAST MARCH. START IT ON TODAY TAB NOW.
            """
        }

        if q.contains("ib") || q.contains("stress") || q.contains("study") || q.contains("tired") {
            return """
            IB + FAT-LOSS LOCK-IN (\(t.studyMinutes)M STUDIED TODAY):
            DON'T STRESS-EAT AT THE DESK. KEEP ONLY YOUR 2.5L WATER BOTTLE NEXT TO YOU.
            RUN ONE 25M FOCUS BLOCK, THEN DO 5M SQUATS + WALK. MOVEMENT CLEARS CORTISOL FASTER THAN SCROLLING.
            """
        }

        return """
        STATUS -> STREAK: \(t.streak)D | TODAY: \(t.todayScore)% | RULES: \(t.rulesDone)/3 | MOVE: \(t.movementMinutes)M.
        NEXT MOVE:
        \(t.movementMinutes < 10 ? "• KNOCK OUT A 5–10M MOVEMENT BURST ON TODAY TAB." : !t.waterDone ? "• FINISH YOUR 2.5L WATER BOTTLE TO KILL FALSE HUNGER." : "• RUN A 45M IB BLOCK AND PROTECT 7.5H+ SLEEP TONIGHT.")
        """
    }
}
