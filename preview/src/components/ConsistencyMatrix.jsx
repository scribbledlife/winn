import React, { useState } from 'react';
import { computeDailyScore, getLocalDateKey } from '../data/initialState';
import { triggerHaptic } from '../utils/feedback';

export default function ConsistencyMatrix({ history, todayDaily, soundEnabled }) {
  const todayKey = getLocalDateKey();
  const todayRules = Object.values(todayDaily.rules || {}).filter(Boolean).length;

  const days = [
    ...history.slice(-13),
    {
      date: todayKey,
      rulesHit: todayRules,
      movementMinutes: todayDaily.movementMinutes || 0,
      isToday: true
    }
  ];

  const [selectedIdx, setSelectedIdx] = useState(days.length - 1);
  const active = days[Math.min(selectedIdx, days.length - 1)] || days[days.length - 1];
  const activeScore = computeDailyScore(
    { a: active.rulesHit >= 1, b: active.rulesHit >= 2, c: active.rulesHit >= 3 },
    active.movementMinutes
  );

  return (
    <div className="weight-chart-wrap">
      <div className="chart-meta-row">
        <span className="mono-xs muted">14D DEFICIT CONSISTENCY</span>
        <span className="mono-xs accent-green">
          {active.isToday ? 'TODAY' : active.date.slice(5)} // {activeScore}% ({active.rulesHit}/3 · {active.movementMinutes}M)
        </span>
      </div>

      <div className="matrix-grid-14" role="group" aria-label="14 day consistency matrix">
        {days.map((d, idx) => {
          const score = computeDailyScore(
            { a: d.rulesHit >= 1, b: d.rulesHit >= 2, c: d.rulesHit >= 3 },
            d.movementMinutes
          );
          const tier = score === 100 ? 'full' : score >= 75 ? 'good' : score >= 25 ? 'partial' : 'miss';
          const isSel = idx === selectedIdx;

          return (
            <button
              key={d.date}
              type="button"
              className={`matrix-day-cell ${tier} ${isSel ? 'selected' : ''} ${d.isToday ? 'today' : ''}`}
              onClick={() => {
                setSelectedIdx(idx);
                triggerHaptic('light', soundEnabled);
              }}
              title={`${d.date}: ${score}%`}
            >
              <span className="matrix-fill" style={{ height: `${Math.max(12, score)}%` }} />
            </button>
          );
        })}
      </div>
    </div>
  );
}
