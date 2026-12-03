export const getLocalDateKey = (date = new Date()) => {
  return date.toLocaleDateString('en-CA'); // YYYY-MM-DD in local timezone
};

const daysAgoKey = (daysAgo) => {
  const d = new Date();
  d.setDate(d.getDate() - daysAgo);
  return getLocalDateKey(d);
};

export const ROUTINES = [
  {
    id: 'squats',
    code: '01',
    name: 'CHAIR SQUATS',
    detail: '3 × 15 REPS // 30S REST',
    category: 'LEGS'
  },
  {
    id: 'pushups',
    code: '02',
    name: 'DESK INCLINE PUSH-UPS',
    detail: '3 × 10 REPS // 30S REST',
    category: 'UPPER'
  },
  {
    id: 'cardio',
    code: '03',
    name: 'MARCH + HIGH KNEES',
    detail: '30S FAST // 30S EASY',
    category: 'CARDIO'
  },
  {
    id: 'walk',
    code: '04',
    name: 'BRISK PACE WALK',
    detail: 'INDOOR / OUTDOOR STEADY',
    category: 'NEAT'
  }
];

export const SUBJECTS = ['MATH AA', 'BIO HL', 'TOK', 'HL ESSAY', 'PAST PAPERS'];

export const DAILY_RULES = [
  {
    id: 'protein',
    title: 'PROTEIN AT EVERY MEAL',
    sub: 'DAL · PANEER · DAHI · SOYA · SPROUTS'
  },
  {
    id: 'snacks',
    title: 'PORTIONED SNACKS ONLY',
    sub: '1 FRUIT + 1 CUPPED BOWL CHANA/MAKHANA'
  },
  {
    id: 'water',
    title: '2.5L DESK WATER BOTTLE',
    sub: 'REFILLED & FINISHED BEFORE BED'
  }
];

export const FIT_FEELS = [
  { id: 'TIGHTER', label: 'LEANER / TIGHTER' },
  { id: 'STEADY', label: 'STEADY' },
  { id: 'BLOATED', label: 'HEAVY / BLOATED' }
];

const buildHistory = () => {
  const sample = [
    { d: 13, rules: 2, move: 5 },
    { d: 12, rules: 3, move: 10 },
    { d: 11, rules: 1, move: 0 },
    { d: 10, rules: 3, move: 5 },
    { d: 9, rules: 2, move: 10 },
    { d: 8, rules: 3, move: 10 },
    { d: 7, rules: 3, move: 5 },
    { d: 6, rules: 2, move: 10 },
    { d: 5, rules: 3, move: 15 },
    { d: 4, rules: 3, move: 10 },
    { d: 3, rules: 2, move: 10 },
    { d: 2, rules: 3, move: 5 },
    { d: 1, rules: 3, move: 10 }
  ];
  return sample.map((item) => ({
    date: daysAgoKey(item.d),
    rulesHit: item.rules,
    movementMinutes: item.move
  }));
};

export const computeDailyScore = (rules, movementMinutes) => {
  const rulesCount = Object.values(rules || {}).filter(Boolean).length;
  // 3 rules = 25% each (75%), >= 5m movement = 25%
  const movePts = movementMinutes >= 5 ? 25 : 0;
  return rulesCount * 25 + movePts;
};

export const computeCutStreak = (history, todayDaily) => {
  const todayScore = computeDailyScore(todayDaily.rules, todayDaily.movementMinutes);
  const byDate = new Map(history.map((h) => [h.date, h]));
  let streak = todayScore >= 75 ? 1 : 0;

  for (let i = 1; i <= 60; i++) {
    const key = daysAgoKey(i);
    const rec = byDate.get(key);
    if (!rec) break;
    const score = rec.rulesHit * 25 + (rec.movementMinutes >= 5 ? 25 : 0);
    if (score >= 75) {
      streak += 1;
    } else {
      break;
    }
  }
  return streak;
};

export const createInitialState = () => {
  const today = getLocalDateKey();
  return {
    settings: {
      unit: 'kg',
      goalWeightKg: 68.0,
      geminiApiKey: '',
      soundEnabled: true,
      requireMovementForBreak: true,
      morningReminder: '07:30',
      eveningReminder: '20:30'
    },
    // Optional check-ins (fit/waist every week, or scale whenever near one)
    checkIns: [
      { date: daysAgoKey(12), type: 'scale', weightKg: 75.4, fit: 'STEADY' },
      { date: daysAgoKey(5), type: 'fit', fit: 'TIGHTER', note: 'SHIRT LOOSER AT WAIST' }
    ],
    history: buildHistory(),
    daily: {
      date: today,
      rules: {
        protein: true,
        snacks: false,
        water: false
      },
      movementMinutes: 5,
      movementSessions: 1,
      studyMinutes: 45,
      studySessions: 1,
      studyBySubject: {
        'MATH AA': 45
      },
      pendingMovementGate: false
    },
    breakBankMinutes: 10,
    coachMessages: [
      {
        id: 'welcome-1',
        role: 'assistant',
        timestamp: '08:02',
        text: 'WINN COACH READY (NO-SCALE MODE).\n\nCUT STREAK: 7 DAYS STRONG. LAST CHECK-IN: SHIRT FIT TIGHTER.\n\nTODAY PRIORITY: HIT ALL 3 FOOD/WATER RULES + 5M BURN AFTER YOUR NEXT STUDY BLOCK.'
      }
    ]
  };
};

const STORAGE_KEY = 'winn_preview_state_v2';

export const loadState = () => {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return createInitialState();
    const parsed = JSON.parse(raw);
    const today = getLocalDateKey();
    if (parsed.daily?.date !== today) {
      const prevDaily = parsed.daily;
      const updatedHistory = [...(parsed.history || [])];
      if (prevDaily?.date) {
        const rulesHit = Object.values(prevDaily.rules || {}).filter(Boolean).length;
        updatedHistory.push({
          date: prevDaily.date,
          rulesHit,
          movementMinutes: prevDaily.movementMinutes || 0
        });
      }
      parsed.history = updatedHistory.slice(-30);
      parsed.daily = {
        date: today,
        rules: { protein: false, snacks: false, water: false },
        movementMinutes: 0,
        movementSessions: 0,
        studyMinutes: 0,
        studySessions: 0,
        studyBySubject: {},
        pendingMovementGate: false
      };
    }
    return parsed;
  } catch {
    return createInitialState();
  }
};

export const saveState = (state) => {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    // Ignore storage errors in preview
  }
};

export const resetStoredState = () => {
  const fresh = createInitialState();
  saveState(fresh);
  return fresh;
};

export const formatWeight = (kg, unit = 'kg') => {
  if (kg == null) return '--';
  if (unit === 'lbs') {
    return (kg * 2.20462).toFixed(1);
  }
  return Number(kg).toFixed(1);
};
