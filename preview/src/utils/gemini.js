import { computeCutStreak, computeDailyScore, formatWeight } from '../data/initialState';

const buildContextSummary = (state) => {
  const rulesDone = Object.values(state.daily.rules).filter(Boolean).length;
  const todayScore = computeDailyScore(state.daily.rules, state.daily.movementMinutes);
  const streak = computeCutStreak(state.history || [], state.daily);
  const latestScale = [...(state.checkIns || [])].reverse().find((c) => c.weightKg != null);
  const latestFit = [...(state.checkIns || [])].reverse().find((c) => c.fit);
  const unit = state.settings.unit;

  return {
    streak,
    todayScore,
    rulesDone,
    rules: state.daily.rules,
    movementMinutes: state.daily.movementMinutes,
    studyMinutes: state.daily.studyMinutes,
    breakBankMinutes: state.breakBankMinutes,
    lastScaleDisplay: latestScale
      ? `${formatWeight(latestScale.weightKg, unit)} ${unit.toUpperCase()} (${latestScale.date.slice(5)})`
      : 'NONE LOGGED',
    lastFitDisplay: latestFit ? `${latestFit.fit}${latestFit.note ? ` (${latestFit.note})` : ''}` : 'NONE'
  };
};

const localFallbackReply = (prompt, state) => {
  const ctx = buildContextSummary(state);
  const q = prompt.toLowerCase();

  if (q.includes('eat') || q.includes('dinner') || q.includes('food') || q.includes('meal')) {
    return [
      `DINNER PROTOCOL (NO-SCALE CUT // STREAK ${ctx.streak}D):`,
      `• PROTEIN FIRST: 150G PANEER BHURJI OR 2 BOWLS THICK DAL + ROASTED SOYA CHUNKS.`,
      `• CARBS: CAP AT 1–2 PHULKAS (NO EXTRA GHEE) OR 1 SMALL RICE BOWL.`,
      `• FILLER: CUCUMBER/TOMATO SALAD FIRST SO FULLNESS HITS EARLY.`,
      ctx.rules.snacks
        ? `SNACKS RULE DONE—CLOSE KITCHEN AFTER DINNER.`
        : `IF HUNGRY LATER: 1 BOWL PLAIN DAHI OR 1 CUPPED BOWL ROASTED MAKHANA ONLY.`
    ].join('\n');
  }

  if (q.includes('stall') || q.includes('scale') || q.includes('progress') || q.includes('know')) {
    return [
      `TRACKING WITHOUT A SCALE (STREAK: ${ctx.streak}D):`,
      `YOU DON'T NEED A SCALE TO KNOW YOU'RE LOSING FAT. WATCH 3 SIGNALS:`,
      `1. WAIST / BELT NOTCH & T-SHIRT FIT EVERY SUNDAY MORNING.`,
      `2. MORNING HUNGER + ENERGY STABILITY (MEANS DEFICIT IS REAL).`,
      `3. 75%+ DAILY EXECUTION SCORE FOR 14 STRAIGHT DAYS = GUARANTEED FAT LOSS.`
    ].join('\n');
  }

  if (q.includes('burn') || q.includes('workout') || q.includes('move') || q.includes('room')) {
    return [
      `10-MIN BEDROOM CIRCUIT (NO EQUIPMENT):`,
      `• 45S CHAIR SQUATS / 15S REST`,
      `• 45S DESK INCLINE PUSH-UPS / 15S REST`,
      `• 45S FAST HIGH KNEES / 15S REST`,
      `• 45S PLANK HOLD / 15S REST`,
      `REPEAT ×2 + 2M FAST MARCH. TAP START ON THE TODAY TAB NOW.`
    ].join('\n');
  }

  if (q.includes('ib') || q.includes('stress') || q.includes('study') || q.includes('tired')) {
    return [
      `IB + FAT-LOSS LOCK-IN (${ctx.studyMinutes}M STUDIED TODAY):`,
      `DON'T STRESS-EAT AT THE DESK. KEEP ONLY YOUR 2.5L WATER BOTTLE NEXT TO YOUR LAPTOP.`,
      `RUN ONE 25M FOCUS BLOCK ON YOUR HARDEST SUBJECT, THEN DO 5M SQUATS + WALK. MOVEMENT CLEARS CORTISOL FASTER THAN SCROLLING.`
    ].join('\n');
  }

  return [
    `STATUS -> STREAK: ${ctx.streak}D | TODAY: ${ctx.todayScore}% | RULES: ${ctx.rulesDone}/3 | MOVE: ${ctx.movementMinutes}M.`,
    `HIGHEST-LEVERAGE MOVE RIGHT NOW:`,
    ctx.movementMinutes < 10
      ? `• KNOCK OUT ANOTHER 5–10M MOVEMENT BURST ON THE TODAY TAB.`
      : !ctx.rules.water
        ? `• FINISH YOUR 2.5L WATER BOTTLE TO KILL FALSE EVENING HUNGER.`
        : `• LOCK IN ONE 45M IB STUDY BLOCK AND GET 7.5H+ SLEEP TONIGHT.`
  ].join('\n');
};

export const askWinnCoach = async (prompt, state) => {
  const apiKey = state.settings.geminiApiKey?.trim();
  const ctx = buildContextSummary(state);

  if (!apiKey) {
    await new Promise((r) => setTimeout(r, 480));
    return {
      mode: 'demo',
      text: localFallbackReply(prompt, state)
    };
  }

  const systemInstruction = `You are WINN, a direct, no-nonsense personal fat-loss and execution coach for a student building consistent daily habits.
IMPORTANT: The user does NOT own a weighing scale at home. Never tell them to weigh themselves daily. Coach them using daily habit execution, visual/clothing fit checks, hunger control, high-protein home portion cues, and zero-equipment movement.
Keep responses crisp, structured, practical, and concise (under 110 words). No RPG metaphors, no fluff.
Live Telemetry:
- Cut Streak (75%+ execution days): ${ctx.streak} days
- Today Execution Score: ${ctx.todayScore}%
- Today's Rules (${ctx.rulesDone}/3): Protein=${ctx.rules.protein}, PortionedSnacks=${ctx.rules.snacks}, Water2.5L=${ctx.rules.water}
- Today's Movement: ${ctx.movementMinutes} mins
- Last Fit Check: ${ctx.lastFitDisplay}
- Last Occasional Scale Reading: ${ctx.lastScaleDisplay}
- Today's IB Study: ${ctx.studyMinutes} mins
Context: Eats home-cooked Indian vegetarian meals (dal, paneer, dahi, soya chunks, sprouts, roti, sabzi). Works out in bedroom or walks without a gym.`;

  try {
    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: systemInstruction }] },
          contents: [{ role: 'user', parts: [{ text: prompt }] }],
          generationConfig: {
            temperature: 0.65,
            maxOutputTokens: 280
          }
        })
      }
    );

    if (!res.ok) {
      const errData = await res.json().catch(() => ({}));
      throw new Error(errData?.error?.message || `HTTP ${res.status}`);
    }

    const data = await res.json();
    const reply = data?.candidates?.[0]?.content?.parts?.[0]?.text?.trim();
    if (!reply) throw new Error('Empty response from Gemini');

    return { mode: 'live', text: reply };
  } catch (err) {
    return {
      mode: 'error',
      text: `GEMINI API ERROR: ${err.message}\n\nFALLBACK PROTOCOL:\n${localFallbackReply(prompt, state)}`
    };
  }
};
