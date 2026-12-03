let audioCtx = null;
const listeners = new Set();

const getAudioContext = () => {
  if (typeof window === 'undefined') return null;
  if (!audioCtx) {
    const Ctx = window.AudioContext || window.webkitAudioContext;
    if (Ctx) audioCtx = new Ctx();
  }
  if (audioCtx && audioCtx.state === 'suspended') {
    audioCtx.resume().catch(() => {});
  }
  return audioCtx;
};

export const subscribeHaptics = (cb) => {
  listeners.add(cb);
  return () => listeners.delete(cb);
};

export const triggerHaptic = (intensity = 'light', soundEnabled = true) => {
  const event = {
    id: Date.now() + Math.random(),
    intensity,
    label:
      intensity === 'success'
        ? 'TAPTIC // SUCCESS'
        : intensity === 'medium'
          ? 'TAPTIC // MEDIUM'
          : intensity === 'warning'
            ? 'TAPTIC // ALERT'
            : 'TAPTIC // LIGHT'
  };

  listeners.forEach((cb) => cb(event));

  if (typeof navigator !== 'undefined' && typeof navigator.vibrate === 'function') {
    const pattern = intensity === 'success' ? [12, 40, 18] : intensity === 'medium' ? 14 : 8;
    navigator.vibrate(pattern);
  }

  if (!soundEnabled) return;

  try {
    const ctx = getAudioContext();
    if (!ctx) return;

    const now = ctx.currentTime;
    const playTone = (freq, startOffset, duration, gainPeak = 0.04) => {
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(freq, now + startOffset);
      gain.gain.setValueAtTime(0.0001, now + startOffset);
      gain.gain.exponentialRampToValueAtTime(gainPeak, now + startOffset + 0.004);
      gain.gain.exponentialRampToValueAtTime(0.0001, now + startOffset + duration);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(now + startOffset);
      osc.stop(now + startOffset + duration + 0.01);
    };

    if (intensity === 'success') {
      playTone(660, 0, 0.06, 0.035);
      playTone(990, 0.07, 0.09, 0.04);
    } else if (intensity === 'warning') {
      playTone(440, 0, 0.07, 0.035);
      playTone(330, 0.08, 0.09, 0.035);
    } else if (intensity === 'medium') {
      playTone(520, 0, 0.025, 0.025);
    } else {
      playTone(760, 0, 0.018, 0.018);
    }
  } catch {
    // Audio unavailable
  }
};
