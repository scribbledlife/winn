import React, { useCallback, useEffect, useState } from 'react';
import CoachView from './components/CoachView';
import FocusView from './components/FocusView';
import LockScreenBanner from './components/LockScreenBanner';
import { BellIcon, GearIcon, ScaleIcon, TerminalIcon, TimerIcon } from './components/PixelIcons';
import { CheckInSheet, SettingsSheet } from './components/Sheets';
import TodayView from './components/TodayView';
import {
  computeDailyScore,
  getLocalDateKey,
  loadState,
  resetStoredState,
  saveState
} from './data/initialState';
import { subscribeHaptics, triggerHaptic } from './utils/feedback';

export default function App() {
  const [state, setState] = useState(loadState);
  const [activeTab, setActiveTab] = useState('today');
  const [showCheckInSheet, setShowCheckInSheet] = useState(false);
  const [showSettings, setShowSettings] = useState(false);
  const [notification, setNotification] = useState(null);
  const [hapticPulse, setHapticPulse] = useState(null);
  const [nowClock, setNowClock] = useState(() =>
    new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', hour12: false })
  );

  useEffect(() => {
    saveState(state);
  }, [state]);

  useEffect(() => {
    const id = setInterval(() => {
      setNowClock(
        new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', hour12: false })
      );
    }, 15000);
    return () => clearInterval(id);
  }, []);

  useEffect(() => {
    let timeoutId = null;
    const unsub = subscribeHaptics((evt) => {
      setHapticPulse(evt);
      if (timeoutId) clearTimeout(timeoutId);
      timeoutId = setTimeout(() => setHapticPulse(null), 650);
    });
    return () => {
      unsub();
      if (timeoutId) clearTimeout(timeoutId);
    };
  }, []);

  const showBanner = useCallback((payload) => {
    setNotification(payload);
  }, []);

  useEffect(() => {
    if (!notification) return;
    const id = setTimeout(() => setNotification(null), 4800);
    return () => clearTimeout(id);
  }, [notification]);

  const handleSaveCheckIn = ({ fit, note, weightKg }) => {
    const today = getLocalDateKey();
    setState((prev) => ({
      ...prev,
      checkIns: [
        ...(prev.checkIns || []),
        {
          date: today,
          type: weightKg != null ? 'scale' : 'fit',
          fit,
          note,
          weightKg
        }
      ]
    }));
    setShowCheckInSheet(false);
  };

  const handleToggleRule = (ruleId) => {
    setState((prev) => ({
      ...prev,
      daily: {
        ...prev.daily,
        rules: {
          ...prev.daily.rules,
          [ruleId]: !prev.daily.rules[ruleId]
        }
      }
    }));
  };

  const handleCompleteMovement = useCallback((minutes) => {
    setState((prev) => {
      const unlockBonus = prev.daily.pendingMovementGate ? 10 : 5;
      return {
        ...prev,
        daily: {
          ...prev.daily,
          movementMinutes: prev.daily.movementMinutes + minutes,
          movementSessions: prev.daily.movementSessions + 1,
          pendingMovementGate: false
        },
        breakBankMinutes: prev.breakBankMinutes + unlockBonus
      };
    });
  }, []);

  const handleCompleteStudy = useCallback((subject, minutes) => {
    setState((prev) => {
      const prevSubj = prev.daily.studyBySubject?.[subject] || 0;
      const autoCreditBreak = !prev.settings.requireMovementForBreak;
      return {
        ...prev,
        daily: {
          ...prev.daily,
          studyMinutes: prev.daily.studyMinutes + minutes,
          studySessions: prev.daily.studySessions + 1,
          studyBySubject: {
            ...(prev.daily.studyBySubject || {}),
            [subject]: prevSubj + minutes
          },
          pendingMovementGate: prev.settings.requireMovementForBreak
            ? true
            : prev.daily.pendingMovementGate
        },
        breakBankMinutes: autoCreditBreak ? prev.breakBankMinutes + 10 : prev.breakBankMinutes
      };
    });
  }, []);

  const handleConsumeBreak = (minutes) => {
    setState((prev) => ({
      ...prev,
      breakBankMinutes: Math.max(0, prev.breakBankMinutes - minutes)
    }));
  };

  const handleToggleRequireGate = () => {
    setState((prev) => ({
      ...prev,
      settings: {
        ...prev.settings,
        requireMovementForBreak: !prev.settings.requireMovementForBreak
      }
    }));
  };

  const handleAddCoachMessage = (msg) => {
    setState((prev) => ({
      ...prev,
      coachMessages: [...prev.coachMessages, msg]
    }));
  };

  const handleSaveSettings = (newSettings) => {
    setState((prev) => ({
      ...prev,
      settings: {
        ...prev.settings,
        ...newSettings
      }
    }));
  };

  const handleResetAll = () => {
    setState(resetStoredState());
  };

  const sound = state.settings.soundEnabled;
  const todayScore = computeDailyScore(state.daily.rules, state.daily.movementMinutes);
  const onTrack = todayScore >= 75;
  const latestScale = [...(state.checkIns || [])].reverse().find((c) => c.weightKg != null);

  const triggerTestPush = () => {
    triggerHaptic('warning', sound);
    showBanner({
      title: 'EVENING CUT CHECK',
      body: 'FILL YOUR 2.5L BOTTLE + LOCK PROTEIN AT DINNER TO PROTECT YOUR STREAK.',
      accent: 'green'
    });
  };

  return (
    <div className="studio-stage">
      {/* Desktop Preview Inspector Bar (hidden on narrow mobile screens) */}
      <aside className="inspector-bar">
        <div className="inspector-brand">
          <span className="pixel-wordmark-sm">WINN</span>
          <span className="mono-xxs muted">iPHONE 14 PREVIEW // NO-SCALE MODE</span>
        </div>

        <div className="inspector-tools">
          <div className={`haptic-monitor ${hapticPulse ? `pulse ${hapticPulse.intensity}` : ''}`}>
            <span className="haptic-led" />
            <span className="mono-xxs">
              {hapticPulse ? hapticPulse.label : 'TAPTIC ENGINE // IDLE'}
            </span>
          </div>

          <button type="button" className="pixel-btn ghost" onClick={triggerTestPush}>
            <BellIcon size={12} />
            <span>TEST LOCK PUSH</span>
          </button>
        </div>
      </aside>

      {/* Hardware iPhone 14 Frame (Notch) */}
      <main className="iphone-shell">
        <div className="iphone-screen">
          {/* iPhone 14 Notch + Status Bar */}
          <div className="ios-status-bar">
            <span className="ios-time">{nowClock}</span>
            <div className="iphone14-notch" aria-hidden="true">
              <div className="notch-speaker" />
              <div className="notch-cam" />
            </div>
            <div className="ios-signals">
              <span className="sig-bars">
                <i />
                <i />
                <i />
              </span>
              <span className="battery-pill">
                <span className="battery-fill" />
              </span>
            </div>
          </div>

          {/* Lock Screen Push Notification Simulation */}
          <LockScreenBanner notification={notification} onDismiss={() => setNotification(null)} />

          {/* App Top Bar */}
          <header className="app-header">
            <div className="brand-block">
              <span className="pixel-wordmark">WINN</span>
              <span className={`track-pill ${onTrack ? 'green' : 'amber'}`}>
                <span className="led-dot-inline" />
                {onTrack ? 'ON TRACK' : 'LOCK IN'}
              </span>
            </div>

            <button
              type="button"
              className="icon-btn"
              aria-label="Open settings"
              onClick={() => {
                triggerHaptic('light', sound);
                setShowSettings(true);
              }}
            >
              <GearIcon size={16} />
            </button>
          </header>

          {/* Main Scrollable Content */}
          <div className="app-content" key={activeTab}>
            {activeTab === 'today' && (
              <TodayView
                state={state}
                onOpenCheckInModal={() => setShowCheckInSheet(true)}
                onToggleRule={handleToggleRule}
                onCompleteMovement={handleCompleteMovement}
                onTriggerNotification={showBanner}
              />
            )}
            {activeTab === 'focus' && (
              <FocusView
                state={state}
                onCompleteStudy={handleCompleteStudy}
                onConsumeBreak={handleConsumeBreak}
                onToggleRequireGate={handleToggleRequireGate}
                onTriggerNotification={showBanner}
                onJumpToMove={() => {
                  triggerHaptic('light', sound);
                  setActiveTab('today');
                }}
              />
            )}
            {activeTab === 'coach' && (
              <CoachView
                state={state}
                onAddMessage={handleAddCoachMessage}
                onOpenSettings={() => setShowSettings(true)}
              />
            )}
          </div>

          {/* Bottom Tab Bar */}
          <nav className="bottom-nav" aria-label="Primary tabs">
            <button
              type="button"
              className={`nav-tab ${activeTab === 'today' ? 'active' : ''}`}
              onClick={() => {
                triggerHaptic('light', sound);
                setActiveTab('today');
              }}
            >
              <ScaleIcon size={16} />
              <span>TODAY</span>
            </button>
            <button
              type="button"
              className={`nav-tab ${activeTab === 'focus' ? 'active' : ''}`}
              onClick={() => {
                triggerHaptic('light', sound);
                setActiveTab('focus');
              }}
            >
              <TimerIcon size={16} />
              <span>FOCUS</span>
            </button>
            <button
              type="button"
              className={`nav-tab ${activeTab === 'coach' ? 'active' : ''}`}
              onClick={() => {
                triggerHaptic('light', sound);
                setActiveTab('coach');
              }}
            >
              <TerminalIcon size={16} />
              <span>COACH</span>
            </button>
          </nav>

          {/* Home Indicator */}
          <div className="home-indicator-wrap">
            <div className="home-indicator" />
          </div>

          {/* Bottom Sheets */}
          {showCheckInSheet && (
            <CheckInSheet
              lastScaleKg={latestScale?.weightKg}
              unit={state.settings.unit}
              soundEnabled={sound}
              onClose={() => setShowCheckInSheet(false)}
              onSave={handleSaveCheckIn}
            />
          )}

          {showSettings && (
            <SettingsSheet
              settings={state.settings}
              onClose={() => setShowSettings(false)}
              onSaveSettings={handleSaveSettings}
              onResetAll={handleResetAll}
            />
          )}
        </div>
      </main>
    </div>
  );
}
