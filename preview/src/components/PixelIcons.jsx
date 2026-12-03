import React from 'react';

const px = (props) => ({
  width: props.size || 16,
  height: props.size || 16,
  viewBox: '0 0 16 16',
  fill: 'currentColor',
  shapeRendering: 'crispEdges',
  className: props.className || ''
});

export const ScaleIcon = (props) => (
  <svg {...px(props)}>
    <rect x="2" y="2" width="12" height="12" fill="none" stroke="currentColor" strokeWidth="1.5" />
    <rect x="4" y="4" width="8" height="3" fill="currentColor" opacity="0.25" />
    <rect x="7" y="4" width="2" height="3" />
    <rect x="4" y="10" width="2" height="2" />
    <rect x="7" y="10" width="2" height="2" />
    <rect x="10" y="10" width="2" height="2" />
  </svg>
);

export const TimerIcon = (props) => (
  <svg {...px(props)}>
    <rect x="6" y="1" width="4" height="2" />
    <rect x="3" y="4" width="10" height="10" fill="none" stroke="currentColor" strokeWidth="1.5" />
    <rect x="7" y="6" width="2" height="4" />
    <rect x="9" y="8" width="2" height="2" />
  </svg>
);

export const TerminalIcon = (props) => (
  <svg {...px(props)}>
    <rect x="1" y="2" width="14" height="12" fill="none" stroke="currentColor" strokeWidth="1.5" />
    <rect x="4" y="5" width="2" height="2" />
    <rect x="6" y="7" width="2" height="2" />
    <rect x="4" y="9" width="2" height="2" />
    <rect x="8" y="10" width="4" height="2" />
  </svg>
);

export const GearIcon = (props) => (
  <svg {...px(props)}>
    <rect x="7" y="1" width="2" height="2" />
    <rect x="7" y="13" width="2" height="2" />
    <rect x="1" y="7" width="2" height="2" />
    <rect x="13" y="7" width="2" height="2" />
    <rect x="3" y="3" width="2" height="2" />
    <rect x="11" y="3" width="2" height="2" />
    <rect x="3" y="11" width="2" height="2" />
    <rect x="11" y="11" width="2" height="2" />
    <rect x="5" y="5" width="6" height="6" fill="none" stroke="currentColor" strokeWidth="1.5" />
  </svg>
);

export const BoltIcon = (props) => (
  <svg {...px(props)}>
    <rect x="8" y="1" width="3" height="2" />
    <rect x="6" y="3" width="3" height="2" />
    <rect x="4" y="5" width="3" height="2" />
    <rect x="3" y="7" width="10" height="2" />
    <rect x="8" y="9" width="3" height="2" />
    <rect x="6" y="11" width="3" height="2" />
    <rect x="4" y="13" width="3" height="2" />
  </svg>
);

export const CheckIcon = (props) => (
  <svg {...px(props)}>
    <rect x="2" y="8" width="2" height="2" />
    <rect x="4" y="10" width="2" height="2" />
    <rect x="6" y="12" width="2" height="2" />
    <rect x="8" y="10" width="2" height="2" />
    <rect x="10" y="8" width="2" height="2" />
    <rect x="12" y="6" width="2" height="2" />
    <rect x="14" y="4" width="2" height="2" />
  </svg>
);

export const BellIcon = (props) => (
  <svg {...px(props)}>
    <rect x="7" y="1" width="2" height="2" />
    <rect x="4" y="3" width="8" height="2" />
    <rect x="3" y="5" width="10" height="5" />
    <rect x="2" y="10" width="12" height="2" />
    <rect x="6" y="13" width="4" height="2" />
  </svg>
);

export const PlayIcon = (props) => (
  <svg {...px(props)}>
    <rect x="4" y="2" width="2" height="12" />
    <rect x="6" y="3" width="2" height="10" />
    <rect x="8" y="4" width="2" height="8" />
    <rect x="10" y="6" width="2" height="4" />
    <rect x="12" y="7" width="2" height="2" />
  </svg>
);

export const PauseIcon = (props) => (
  <svg {...px(props)}>
    <rect x="3" y="2" width="4" height="12" />
    <rect x="9" y="2" width="4" height="12" />
  </svg>
);

export const ResetIcon = (props) => (
  <svg {...px(props)}>
    <rect x="4" y="3" width="8" height="2" />
    <rect x="2" y="5" width="2" height="6" />
    <rect x="12" y="5" width="2" height="4" />
    <rect x="4" y="11" width="7" height="2" />
    <rect x="10" y="2" width="2" height="2" />
    <rect x="10" y="6" width="2" height="2" />
  </svg>
);

export const SendIcon = (props) => (
  <svg {...px(props)}>
    <rect x="2" y="7" width="8" height="2" />
    <rect x="8" y="5" width="2" height="2" />
    <rect x="10" y="3" width="2" height="2" />
    <rect x="10" y="7" width="4" height="2" />
    <rect x="8" y="9" width="2" height="2" />
    <rect x="10" y="11" width="2" height="2" />
    <rect x="6" y="3" width="4" height="2" />
    <rect x="6" y="11" width="4" height="2" />
  </svg>
);

export const CloseIcon = (props) => (
  <svg {...px(props)}>
    <rect x="3" y="3" width="2" height="2" />
    <rect x="5" y="5" width="2" height="2" />
    <rect x="7" y="7" width="2" height="2" />
    <rect x="9" y="9" width="2" height="2" />
    <rect x="11" y="11" width="2" height="2" />
    <rect x="11" y="3" width="2" height="2" />
    <rect x="9" y="5" width="2" height="2" />
    <rect x="5" y="9" width="2" height="2" />
    <rect x="3" y="11" width="2" height="2" />
  </svg>
);
