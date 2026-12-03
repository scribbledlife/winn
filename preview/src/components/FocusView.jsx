import React, { useEffect, useState } from 'react';
import { SUBJECTS } from '../data/initialState';
import { triggerHaptic } from '../utils/feedback';
import { PauseIcon, PlayIcon, ResetIcon } from './PixelIcons';

const formatClock = (sec) => {
  const m = Math.floor(sec / 60);
  const s = sec % 60;
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
};

export default function FocusView({
  state,
  onCompleteStudy,
  onConsumeBreak,
  onToggleRequireGate,
  onTriggerNotification,
  onJumpToMove
}) {
  const { settings, daily, breakBankMinutes } = state;
  const sound = settings.soundEnabled;

  const [subject, setSubject] = useState(SUBJECTS[0]);
  const [studyMin, setStudyMin] = useState(45);
  const [remainingSec, setRemainingSec] = useState(45 * 60);
  const [running, setRunning] = useState(false);
  const [endAt, setEndAt] = useState(null);

  // Break Bank timer
  const [breakRunning, setBreakRunning] = useState(false);
  const [breakSec, setBreakSec] = useState(0);
  const [breakEndAt, setBreakEndAt] = useState(null);

  const totalSec = studyMin * 60;
  const pct = Math.round(((totalSec - remainingSec) / totalSec) * 100);
  const blocksTotal = 20;
  const blocksFilled = Math.round((pct / 100) * blocksTotal);

  useEffect(() => {
    if (!running || !endAt) return;
    const tick = () => {
      const rem = Math.max(0, Math.ceil((endAt - Date.now()) / 1000));
      setRemainingSec(rem);
      if (rem <= 0) {
        setRunning(false);
        setEndAt(null);
        triggerHaptic('success', sound);
        onCompleteStudy(subject, studyMin);
        onTriggerNotification({
          title: `${subject} BLOCK COMPLETE`,
          body: settings.requireMovementForBreak
            ? '5M MOVEMENT GATE UNLOCKED — CLEAR IT TO BANK +10M BREAK.'
            : `${studyMin}M LOGGED // +10M ADDED TO BREAK BANK.`,
          accent: 'amber'
        });
        setRemainingSec(studyMin * 60);
      }
    };
    tick();
    const id = setInterval(tick, 250);
    return () => clearInterval(id);
  }, [running, endAt, subject, studyMin, settings.requireMovementForBreak, onCompleteStudy, onTriggerNotification, sound]);

  useEffect(() => {
    if (!breakRunning || !breakEndAt) return;
    const tick = () => {
      const rem = Math.max(0, Math.ceil((breakEndAt - Date.now()) / 1000));
      setBreakSec(rem);
      if (rem <= 0) {
        setBreakRunning(false);
        setBreakEndAt(null);
        triggerHaptic('warning', sound);
        onTriggerNotification({
          title: 'BREAK OVER',
          body: 'PUT THE PHONE DOWN. BACK TO EXECUTION.',
          accent: 'amber'
        });
      }
    };
    tick();
    const id = setInterval(tick, 250);
    return () => clearInterval(id);
  }, [breakRunning, breakEndAt, onTriggerNotification, sound]);

  const handleSetDuration = (m) => {
    if (running) return;
    triggerHaptic('light', sound);
    setStudyMin(m);
    setRemainingSec(m * 60);
  };

  const handleStartPause = () => {
    if (running) {
      triggerHaptic('medium', sound);
      setRunning(false);
      setEndAt(null);
    } else {
      triggerHaptic('medium', sound);
      setEndAt(Date.now() + remainingSec * 1000);
      setRunning(true);
    }
  };

  const handleReset = () => {
    triggerHaptic('light', sound);
    setRunning(false);
    setEndAt(null);
    setRemainingSec(studyMin * 60);
  };

  const handleQuickFinishDemo = () => {
    triggerHaptic('success', sound);
    setRunning(false);
    setEndAt(null);
    setRemainingSec(studyMin * 60);
    onCompleteStudy(subject, studyMin);
    onTriggerNotification({
      title: `${subject} LOGGED`,
      body: settings.requireMovementForBreak
        ? 'DO 5M MOVEMENT ON TODAY TAB TO UNLOCK +10M BREAK.'
        : `+10M ADDED TO BREAK BANK.`,
      accent: 'amber'
    });
  };

  const handleSpendBreak = (mins) => {
    if (breakBankMinutes < mins || breakRunning) return;
    triggerHaptic('medium', sound);
    onConsumeBreak(mins);
    setBreakSec(mins * 60);
    setBreakEndAt(Date.now() + mins * 60 * 1000);
    setBreakRunning(true);
  };

  const subjectEntries = Object.entries(daily.studyBySubject || {});

  return (
    <div className="tab-view">
      {/* STUDY TIMER CARD */}
      <section className="pixel-card hero-card">
        <div className="corner tl" />
        <div className="corner tr" />
        <div className="corner bl" />
        <div className="corner br" />

        <div className="card-top-row">
          <span className="mono-xs muted">PRIORITY 02 // IB FOCUS</span>
          <span className="status-badge amber">{daily.studyMinutes}M TODAY</span>
        </div>

        {/* Subject Pills */}
        <div className="subject-row">
          {SUBJECTS.map((s) => (
            <button
              key={s}
              type="button"
              disabled={running}
              className={`subject-pill ${subject === s ? 'active' : ''}`}
              onClick={() => {
                triggerHaptic('light', sound);
                setSubject(s);
              }}
            >
              {s}
            </button>
          ))}
        </div>

        {/* Giant Pixel Clock */}
        <div className="focus-clock-center">
          <div className="mono-xxs muted">{subject} // DEEP WORK</div>
          <div className={`pixel-clock-xl ${running ? 'amber-glow' : ''}`}>
            {formatClock(remainingSec)}
          </div>
          <div className="segment-track compact">
            {Array.from({ length: blocksTotal }).map((_, i) => (
              <div key={i} className={`segment-cell amber ${i < blocksFilled ? 'filled' : ''}`} />
            ))}
          </div>
        </div>

        <div className="focus-controls-row">
          <div className="duration-pills">
            {[25, 45, 60].map((m) => (
              <button
                key={m}
                type="button"
                className={`dur-pill ${studyMin === m ? 'active' : ''}`}
                onClick={() => handleSetDuration(m)}
              >
                {m}M
              </button>
            ))}
          </div>

          <div className="move-actions">
            <button type="button" className="pixel-btn amber-btn" onClick={handleStartPause}>
              {running ? <PauseIcon size={13} /> : <PlayIcon size={13} />}
              <span>{running ? 'PAUSE' : 'LOCK IN'}</span>
            </button>
            <button type="button" className="pixel-btn ghost" onClick={handleReset} title="Reset">
              <ResetIcon size={13} />
            </button>
            <button type="button" className="pixel-btn ghost" onClick={handleQuickFinishDemo} title="Simulate completion">
              +LOG
            </button>
          </div>
        </div>
      </section>

      {/* BREAK BANK WALLET */}
      <section className="pixel-card">
        <div className="card-top-row">
          <span className="mono-xs muted">CONTROLLED BREAK BANK</span>
          <span className="pixel-bank-num">{breakBankMinutes}M AVAIL</span>
        </div>

        {daily.pendingMovementGate && settings.requireMovementForBreak && (
          <div className="gate-banner action" onClick={onJumpToMove}>
            MOVEMENT GATE PENDING — TAP TO CLEAR 5M &amp; CLAIM +10M BREAK →
          </div>
        )}

        {breakRunning ? (
          <div className="break-active-box">
            <div>
              <div className="mono-xxs accent-amber">GUILT-FREE SCROLLING ACTIVE</div>
              <div className="pixel-clock-sm">{formatClock(breakSec)}</div>
            </div>
            <button
              type="button"
              className="pixel-btn ghost"
              onClick={() => {
                triggerHaptic('light', sound);
                setBreakRunning(false);
                setBreakEndAt(null);
              }}
            >
              END EARLY
            </button>
          </div>
        ) : (
          <div className="break-spend-row">
            {[5, 10, 15].map((m) => (
              <button
                key={m}
                type="button"
                disabled={breakBankMinutes < m}
                className="pixel-btn ghost flex-1"
                onClick={() => handleSpendBreak(m)}
              >
                SPEND {m}M
              </button>
            ))}
          </div>
        )}

        <label className="gate-toggle-row">
          <span className="mono-xxs muted">REQUIRE MOVEMENT TO UNLOCK BREAK</span>
          <input
            type="checkbox"
            checked={settings.requireMovementForBreak}
            onChange={() => {
              triggerHaptic('light', sound);
              onToggleRequireGate();
            }}
          />
        </label>
      </section>

      {/* SUBJECT BREAKDOWN */}
      <section className="pixel-card">
        <div className="card-top-row">
          <span className="mono-xs muted">TODAY BY SUBJECT</span>
          <span className="mono-xs text-white">{daily.studySessions} BLOCKS</span>
        </div>
        {subjectEntries.length === 0 ? (
          <div className="mono-xs muted">NO BLOCKS LOGGED TODAY YET.</div>
        ) : (
          <div className="subject-bars">
            {subjectEntries.map(([subj, mins]) => (
              <div key={subj} className="subject-bar-item">
                <div className="subject-bar-meta">
                  <span className="mono-xxs text-white">{subj}</span>
                  <span className="mono-xxs accent-amber">{mins}M</span>
                </div>
                <div className="thin-pixel-track">
                  <div
                    className="thin-pixel-fill amber"
                    style={{ width: `${Math.min(100, (mins / 120) * 100)}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        )}
      </section>
    </div>
  );
}
