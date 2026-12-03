import React from 'react';
import { BellIcon, CloseIcon } from './PixelIcons';

export default function LockScreenBanner({ notification, onDismiss }) {
  if (!notification) return null;

  return (
    <div className={`ios-push-banner ${notification.accent || 'green'}`} role="alert">
      <div className="push-icon-box">
        <BellIcon size={14} />
      </div>
      <div className="push-content">
        <div className="push-top-row">
          <span className="push-app">WINN</span>
          <span className="push-time">NOW</span>
        </div>
        <div className="push-title">{notification.title}</div>
        <div className="push-body">{notification.body}</div>
      </div>
      <button type="button" className="push-close" onClick={onDismiss} aria-label="Dismiss notification">
        <CloseIcon size={10} />
      </button>
    </div>
  );
}
