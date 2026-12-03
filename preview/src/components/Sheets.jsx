import React, { useState } from 'react';
import { FIT_FEELS, formatWeight } from '../data/initialState';
import { triggerHaptic } from '../utils/feedback';
import { CloseIcon } from './PixelIcons';

export function CheckInSheet({ lastScaleKg, unit, soundEnabled, onClose, onSave }) {
  const [fit, setFit] = useState('TIGHTER');
  const [note, setNote] = useState('');
  const [includeScale, setIncludeScale] = useState(false);
  const [scaleVal, setScaleVal] = useState(
    Number(formatWeight(lastScaleKg ?? 74.5, unit))
  );

  const stepScale = (delta) => {
    triggerHaptic('light', soundEnabled);
    setScaleVal((prev) => Number(Math.max(30, prev + delta).toFixed(1)));
  };

  const handleConfirm = (e) => {
    e.preventDefault();
    triggerHaptic('success', soundEnabled);
    const weightKg = includeScale
      ? unit === 'lbs'
        ? Number((scaleVal / 2.20462).toFixed(2))
        : Number(scaleVal.toFixed(2))
      : null;

    onSave({
      fit,
      note: note.trim().toUpperCase(),
      weightKg
    });
  };

  return (
    <div className="sheet-backdrop" onClick={onClose}>
      <form className="sheet-panel" onClick={(e) => e.stopPropagation()} onSubmit={handleConfirm}>
        <div className="sheet-header">
          <span className="mono-xs text-white">PROGRESS CHECK-IN (NO SCALE NEEDED)</span>
          <button type="button" className="icon-btn" onClick={onClose}>
            <CloseIcon size={14} />
          </button>
        </div>

        <div className="field-group">
          <label className="mono-xxs muted">HOW DO CLOTHES / WAIST FEEL THIS WEEK?</label>
          <div className="fit-grid">
            {FIT_FEELS.map((item) => (
              <button
                key={item.id}
                type="button"
                className={`pixel-btn ${fit === item.id ? 'primary' : 'ghost'}`}
                onClick={() => {
                  triggerHaptic('light', soundEnabled);
                  setFit(item.id);
                }}
              >
                {item.id}
              </button>
            ))}
          </div>
        </div>

        <div className="field-group">
          <label className="mono-xxs muted">BELT / MIRROR NOTE (OPTIONAL)</label>
          <input
            type="text"
            className="pixel-input"
            placeholder="E.G. BELT 1 NOTCH TIGHTER / FACE LEANER"
            value={note}
            onChange={(e) => setNote(e.target.value)}
          />
        </div>

        <label className="gate-toggle-row">
          <span className="mono-xxs text-white">ALSO LOG SCALE READING (IF NEAR ONE)</span>
          <input
            type="checkbox"
            checked={includeScale}
            onChange={(e) => {
              triggerHaptic('light', soundEnabled);
              setIncludeScale(e.target.checked);
            }}
          />
        </label>

        {includeScale && (
          <div className="optional-scale-box">
            <div className="weight-stepper-display compact">
              <span className="pixel-hero-num">{scaleVal.toFixed(1)}</span>
              <span className="pixel-unit">{unit.toUpperCase()}</span>
            </div>
            <div className="stepper-btn-row">
              <button type="button" className="pixel-btn ghost flex-1" onClick={() => stepScale(-0.5)}>-0.5</button>
              <button type="button" className="pixel-btn ghost flex-1" onClick={() => stepScale(-0.1)}>-0.1</button>
              <button type="button" className="pixel-btn ghost flex-1" onClick={() => stepScale(0.1)}>+0.1</button>
              <button type="button" className="pixel-btn ghost flex-1" onClick={() => stepScale(0.5)}>+0.5</button>
            </div>
          </div>
        )}

        <button type="submit" className="pixel-btn primary full-w">
          SAVE CHECK-IN
        </button>
      </form>
    </div>
  );
}

export function SettingsSheet({ settings, onClose, onSaveSettings, onResetAll }) {
  const [form, setForm] = useState({
    ...settings,
    goalDisplay: formatWeight(settings.goalWeightKg, settings.unit)
  });

  const handleUnitSwitch = (newUnit) => {
    if (newUnit === form.unit) return;
    triggerHaptic('light', form.soundEnabled);
    const curGoalKg = form.unit === 'lbs' ? Number(form.goalDisplay) / 2.20462 : Number(form.goalDisplay);
    setForm({
      ...form,
      unit: newUnit,
      goalDisplay: formatWeight(curGoalKg, newUnit)
    });
  };

  const handleSave = (e) => {
    e.preventDefault();
    triggerHaptic('success', form.soundEnabled);
    const goalKg = form.unit === 'lbs' ? Number(form.goalDisplay) / 2.20462 : Number(form.goalDisplay);
    onSaveSettings({
      unit: form.unit,
      goalWeightKg: Number(goalKg.toFixed(2)),
      geminiApiKey: form.geminiApiKey.trim(),
      soundEnabled: form.soundEnabled,
      requireMovementForBreak: form.requireMovementForBreak,
      morningReminder: form.morningReminder,
      eveningReminder: form.eveningReminder
    });
    onClose();
  };

  return (
    <div className="sheet-backdrop" onClick={onClose}>
      <form className="sheet-panel tall" onClick={(e) => e.stopPropagation()} onSubmit={handleSave}>
        <div className="sheet-header">
          <span className="mono-xs text-white">WINN // SETTINGS</span>
          <button type="button" className="icon-btn" onClick={onClose}>
            <CloseIcon size={14} />
          </button>
        </div>

        <div className="settings-scroll">
          <div className="field-row-2">
            <div className="field-group">
              <label className="mono-xxs muted">UNIT (OPTIONAL SCALE)</label>
              <div className="stepper-btn-row">
                {['kg', 'lbs'].map((u) => (
                  <button
                    key={u}
                    type="button"
                    className={`pixel-btn flex-1 ${form.unit === u ? 'primary' : 'ghost'}`}
                    onClick={() => handleUnitSwitch(u)}
                  >
                    {u.toUpperCase()}
                  </button>
                ))}
              </div>
            </div>

            <div className="field-group">
              <label className="mono-xxs muted">TARGET ({form.unit.toUpperCase()})</label>
              <input
                type="number"
                step="0.1"
                className="pixel-input"
                value={form.goalDisplay}
                onChange={(e) => setForm({ ...form, goalDisplay: e.target.value })}
              />
            </div>
          </div>

          <div className="field-group">
            <label className="mono-xxs muted">GEMINI API KEY (OPTIONAL LIVE AI)</label>
            <input
              type="password"
              className="pixel-input"
              placeholder="AIzaSy..."
              value={form.geminiApiKey}
              onChange={(e) => setForm({ ...form, geminiApiKey: e.target.value })}
            />
            <span className="mono-xxs muted">STORED LOCALLY IN BROWSER ONLY.</span>
          </div>

          <div className="field-row-2">
            <div className="field-group">
              <label className="mono-xxs muted">AM HABIT PUSH</label>
              <input
                type="time"
                className="pixel-input"
                value={form.morningReminder}
                onChange={(e) => setForm({ ...form, morningReminder: e.target.value })}
              />
            </div>
            <div className="field-group">
              <label className="mono-xxs muted">PM CHECK PUSH</label>
              <input
                type="time"
                className="pixel-input"
                value={form.eveningReminder}
                onChange={(e) => setForm({ ...form, eveningReminder: e.target.value })}
              />
            </div>
          </div>

          <label className="gate-toggle-row">
            <span className="mono-xxs text-white">PIXEL CLICK SOUND FX</span>
            <input
              type="checkbox"
              checked={form.soundEnabled}
              onChange={(e) => setForm({ ...form, soundEnabled: e.target.checked })}
            />
          </label>
        </div>

        <div className="sheet-footer">
          <button type="submit" className="pixel-btn primary full-w">
            APPLY SETTINGS
          </button>
          <button
            type="button"
            className="pixel-btn danger full-w"
            onClick={() => {
              triggerHaptic('warning', form.soundEnabled);
              onResetAll();
              onClose();
            }}
          >
            RESET DEMO DATA
          </button>
        </div>
      </form>
    </div>
  );
}
