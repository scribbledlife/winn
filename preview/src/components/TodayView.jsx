import React, { useEffect, useState } from 'react';
import {
  DAILY_RULES,
  ROUTINES,
  computeCutStreak,
  computeDailyScore,
  formatWeight
} from '../data/initialState';
import { triggerHaptic } from '../utils/feedback';
import ConsistencyMatrix from './ConsistencyMatrix';
import { BoltIcon, CheckIcon, PauseIcon, PlayIcon, ResetIcon } from './PixelIcons';

const formatTimer = (sec) => {
  const m = Math.floor(sec / 60);
  const s = sec % 60;
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
};

export default function TodayView({
  state,
  onOpenCheckInModal,
  onToggleRule,
  onCompleteMovement,
  onTriggerNotification
}) {
  const { settings, history, daily, checkIns } = state;
  const sound = settings.soundEnabled;

  const rulesDone = Object.values(daily.rules).filter(Boolean).length;
  const todayScore = computeDailyScore(daily.rules, daily.movementMinutes);
  const streak = computeCutStreak(history || [], daily);
  const totalSegments = 16;
  const filledSegments = Math.round((todayScore / 100) * totalSegments);

  const latestFit = [...(checkIns || [])].reverse().find((c) => c.fit);
  const latestScale = [...(checkIns || [])].reverse().find((c) => c.weightKg != null);

  // Standalone Movement Timer state
  const [selectedRoutine, setSelectedRoutine] = useState(ROUTINES[0].id);
  const [moveDurationMin, setMoveDurationMin] = useState(5);
  const [moveRemainingSec, setMoveRemainingSec] = useState(5 * 60);
  const [moveRunning, setMoveRunning] = useState(false);
  const [moveEndAt, setMoveEndAt] = useState(null);
  const [justCompleted, setJustCompleted] = useState(false);

  const currentRoutine = ROUTINES.find((r) => r.id === selectedRoutine) || ROUTINES[0];
  const totalMoveSec = moveDurationMin * 60;
  const movePct = Math.round(((totalMoveSec - moveRemainingSec) / totalMoveSec) * 100);

  useEffect(() => {
    if (!moveRunning || !moveEndAt) return;
    const tick = () => {
      const rem = Math.max(0, Math.ceil((moveEndAt - Date.now()) / 1000));
      setMoveRemainingSec(rem);
      if (rem <= 0) {
        setMoveRunning(false);
        setMoveEndAt(null);
        setJustCompleted(true);
        triggerHaptic('success', sound);
        onCompleteMovement(moveDurationMin);
        onTriggerNotification({
          title: 'MOVEMENT COMPLETE',
          body: `${moveDurationMin}M ${currentRoutine.name} LOGGED // +10M BREAK UNLOCKED`,
          accent: 'green'
        });
        setTimeout(() => {
          setJustCompleted(false);
          setMoveRemainingSec(moveDurationMin * 60);
        }, 2600);
      }
    };
    tick();
    const id = setInterval(tick, 250);
    return () => clearInterval(id);
  }, [moveRunning, moveEndAt, moveDurationMin, currentRoutine.name, onCompleteMovement, onTriggerNotification, sound]);

  const handleSelectDuration = (mins) => {
    if (moveRunning) return;
    triggerHaptic('light', sound);
    setMoveDurationMin(mins);
    setMoveRemainingSec(mins * 60);
  };

  const handleToggleMoveTimer = () => {
    if (moveRunning) {
      triggerHaptic('medium', sound);
      setMoveRunning(false);
      setMoveEndAt(null);
    } else {
      triggerHaptic('medium', sound);
      setMoveEndAt(Date.now() + moveRemainingSec * 1000);
      setMoveRunning(true);
    }
  };

  const handleResetMove = () => {
    triggerHaptic('light', sound);
    setMoveRunning(false);
    setMoveEndAt(null);
    setMoveRemainingSec(moveDurationMin * 60);
  };

  const handleInstantLog = () => {
    triggerHaptic('success', sound);
    setMoveRunning(false);
    setMoveEndAt(null);
    setJustCompleted(true);
    onCompleteMovement(moveDurationMin);
    setTimeout(() => {
      setJustCompleted(false);
      setMoveRemainingSec(moveDurationMin * 60);
    }, 2000);
  };

  return (
    <div className="tab-view">
      {/* HERO: NO-SCALE FAT-LOSS EXECUTION CARD */}
      <section className="pixel-card hero-card">
        <div className="corner tl" />
        <div className="corner tr" />
        <div className="corner bl" />
        <div className="corner br" />

        <div className="card-top-row">
          <span className="mono-xs muted">PRIORITY 01 // NO-SCALE CUT</span>
          <span className={`status-badge ${todayScore >= 75 ? 'green' : 'amber'}`}>
            TODAY {todayScore}%
          </span>
        </div>

        <div className="weight-hero-row">
          <div className="weight-main-block">
            <div className="weight-big-row">
              <span className="pixel-hero-num">{streak}</span>
              <span className="pixel-unit">DAY CUT STREAK</span>
            </div>
            <div className="mono-xs muted">
              FIT:{' '}
              <span className="text-white">
                {latestFit ? latestFit.fit : 'UNLOGGED'}
              </span>
              {latestScale && (
                <>
                  {' '}· SCALE {formatWeight(latestScale.weightKg, settings.unit)}
                  {settings.unit.toUpperCase()}
                </>
              )}
            </div>
          </div>

          <button
            type="button"
            className="pixel-btn primary"
            onClick={() => {
              triggerHaptic('medium', sound);
              onOpenCheckInModal();
            }}
          >
            + CHECK-IN
          </button>
        </div>

        {/* Segmented Pixel Execution Bar */}
        <div className="segment-bar-wrap">
          <div className="segment-bar-header">
            <span className="mono-xxs muted">DAILY DEFICIT EXECUTION (75%+ LOCKS STREAK)</span>
            <span className="mono-xxs accent-green">{todayScore}%</span>
          </div>
          <div className="segment-track" aria-label={`Today fat-loss execution ${todayScore}%`}>
            {Array.from({ length: totalSegments }).map((_, idx) => (
              <div
                key={idx}
                className={`segment-cell ${idx < filledSegments ? 'filled' : ''}`}
                style={{ transitionDelay: `${idx * 18}ms` }}
              />
            ))}
          </div>
        </div>

        <ConsistencyMatrix history={history || []} todayDaily={daily} soundEnabled={sound} />
      </section>

      {/* DAILY NON-NEGOTIABLES */}
      <section className="pixel-card">
        <div className="card-top-row">
          <span className="mono-xs muted">DAILY NON-NEGOTIABLES</span>
          <span className={`mono-xs ${rulesDone === 3 ? 'accent-green' : 'text-white'}`}>
            {rulesDone}/3 LOCKED
          </span>
        </div>

        <div className="rules-list">
          {DAILY_RULES.map((rule) => {
            const checked = Boolean(daily.rules[rule.id]);
            return (
              <button
                key={rule.id}
                type="button"
                className={`rule-row ${checked ? 'checked' : ''}`}
                onClick={() => {
                  triggerHaptic(checked ? 'light' : 'success', sound);
                  onToggleRule(rule.id);
                }}
              >
                <div className={`pixel-check ${checked ? 'on' : ''}`}>
                  {checked && <CheckIcon size={12} />}
                </div>
                <div className="rule-text">
                  <div className="rule-title">{rule.title}</div>
                  <div className="rule-sub">{rule.sub}</div>
                </div>
              </button>
            );
          })}
        </div>
      </section>

      {/* STANDALONE FAT-BURN / MOVEMENT CARD */}
      <section className={`pixel-card ${daily.pendingMovementGate ? 'amber-border' : ''}`}>
        <div className="card-top-row">
          <span className="mono-xs muted flex-center">
            <BoltIcon size={12} className="accent-green" /> MOVEMENT // FAT-BURN
          </span>
          <span className="mono-xs text-white">TODAY: {daily.movementMinutes}M</span>
        </div>

        {daily.pendingMovementGate && (
          <div className="gate-banner">
            STUDY BLOCK DONE — CLEAR MOVEMENT TO UNLOCK +10M BREAK
          </div>
        )}

        <div className="routine-grid">
          {ROUTINES.map((r) => (
            <button
              key={r.id}
              type="button"
              disabled={moveRunning}
              className={`routine-chip ${selectedRoutine === r.id ? 'active' : ''}`}
              onClick={() => {
                triggerHaptic('light', sound);
                setSelectedRoutine(r.id);
              }}
            >
              <span className="mono-xxs muted">{r.code}</span>
              <span className="routine-chip-name">{r.name}</span>
            </button>
          ))}
        </div>

        <div className="movement-timer-box">
          <div className="movement-info">
            <div className="mono-xs text-white">{currentRoutine.name}</div>
            <div className="mono-xxs muted">{currentRoutine.detail}</div>
          </div>

          <div className="duration-pills">
            {[5, 10, 15].map((m) => (
              <button
                key={m}
                type="button"
                className={`dur-pill ${moveDurationMin === m ? 'active' : ''}`}
                onClick={() => handleSelectDuration(m)}
              >
                {m}M
              </button>
            ))}
          </div>
        </div>

        <div className="move-clock-row">
          <div className={`pixel-clock-sm ${moveRunning ? 'running' : ''} ${justCompleted ? 'done' : ''}`}>
            {justCompleted ? 'DONE!' : formatTimer(moveRemainingSec)}
          </div>

          <div className="move-actions">
            <button type="button" className="pixel-btn primary" onClick={handleToggleMoveTimer}>
              {moveRunning ? <PauseIcon size={13} /> : <PlayIcon size={13} />}
              <span>{moveRunning ? 'PAUSE' : 'START'}</span>
            </button>
            <button type="button" className="pixel-btn ghost" onClick={handleResetMove} title="Reset timer">
              <ResetIcon size={13} />
            </button>
            <button type="button" className="pixel-btn ghost" onClick={handleInstantLog} title="Mark complete">
              DONE
            </button>
          </div>
        </div>

        <div className="thin-pixel-track">
          <div className="thin-pixel-fill" style={{ width: `${movePct}%` }} />
        </div>
      </section>
    </div>
  );
}
