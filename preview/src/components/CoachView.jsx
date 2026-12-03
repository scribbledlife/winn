import React, { useEffect, useRef, useState } from 'react';
import { computeCutStreak, computeDailyScore } from '../data/initialState';
import { triggerHaptic } from '../utils/feedback';
import { askWinnCoach } from '../utils/gemini';
import { SendIcon } from './PixelIcons';

const QUICK_PROMPTS = [
  'What should I eat tonight?',
  'How do I track progress without a scale?',
  '10m bedroom fat-burn',
  'IB stress, keep me locked in'
];

export default function CoachView({ state, onAddMessage, onOpenSettings }) {
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const bottomRef = useRef(null);

  const { settings, history, daily, coachMessages, checkIns } = state;
  const sound = settings.soundEnabled;
  const streak = computeCutStreak(history || [], daily);
  const todayScore = computeDailyScore(daily.rules, daily.movementMinutes);
  const rulesDone = Object.values(daily.rules).filter(Boolean).length;
  const latestFit = [...(checkIns || [])].reverse().find((c) => c.fit);
  const hasKey = Boolean(settings.geminiApiKey?.trim());

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [coachMessages, loading]);

  const sendPrompt = async (text) => {
    const clean = text.trim();
    if (!clean || loading) return;

    triggerHaptic('medium', sound);
    const nowTime = new Date().toTimeString().slice(0, 5);
    onAddMessage({
      id: `u-${Date.now()}`,
      role: 'user',
      timestamp: nowTime,
      text: clean
    });
    setInput('');
    setLoading(true);

    const res = await askWinnCoach(clean, state);
    triggerHaptic(res.mode === 'error' ? 'warning' : 'light', sound);
    onAddMessage({
      id: `a-${Date.now()}`,
      role: 'assistant',
      timestamp: new Date().toTimeString().slice(0, 5),
      text: res.text,
      mode: res.mode
    });
    setLoading(false);
  };

  return (
    <div className="coach-shell">
      <div className="coach-status-bar">
        <button
          type="button"
          className="coach-mode-pill"
          onClick={() => {
            triggerHaptic('light', sound);
            onOpenSettings();
          }}
        >
          <span className={`led-dot ${hasKey ? 'green' : 'amber'}`} />
          <span className="mono-xxs">
            {hasKey ? 'GEMINI 2.5 FLASH // LIVE' : 'LOCAL COACH // ADD KEY IN ⚙'}
          </span>
        </button>
      </div>

      <div className="telemetry-strip">
        <span>STREAK {streak}D</span>
        <span>TODAY {todayScore}%</span>
        <span>RULES {rulesDone}/3</span>
        <span>FIT {latestFit?.fit || '--'}</span>
      </div>

      <div className="coach-messages">
        {coachMessages.map((msg) => (
          <div key={msg.id} className={`msg-bubble ${msg.role}`}>
            <div className="msg-meta">
              <span>{msg.role === 'user' ? 'YOU' : 'WINN // AI'}</span>
              <span>{msg.timestamp}</span>
            </div>
            <div className="msg-body">{msg.text}</div>
          </div>
        ))}

        {loading && (
          <div className="msg-bubble assistant loading">
            <div className="msg-meta">
              <span>WINN // AI</span>
              <span>THINKING...</span>
            </div>
            <div className="msg-body">
              <span className="pixel-cursor">█</span> ANALYZING HABITS...
            </div>
          </div>
        )}
        <div ref={bottomRef} />
      </div>

      <div className="quick-prompt-strip">
        {QUICK_PROMPTS.map((qp) => (
          <button
            key={qp}
            type="button"
            className="quick-chip"
            onClick={() => sendPrompt(qp)}
          >
            {qp}
          </button>
        ))}
      </div>

      <form
        className="coach-input-row"
        onSubmit={(e) => {
          e.preventDefault();
          sendPrompt(input);
        }}
      >
        <input
          type="text"
          className="pixel-input"
          placeholder="ASK ABOUT FAT LOSS, FOOD, IB..."
          value={input}
          onChange={(e) => setInput(e.target.value)}
        />
        <button type="submit" className="pixel-btn primary send-btn" disabled={loading || !input.trim()}>
          <SendIcon size={14} />
        </button>
      </form>
    </div>
  );
}
