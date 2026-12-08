---
trigger: model_decision
description: Linear-inspired light-first UI/UX design guidelines. Activate when designing, building, or reviewing app UI, components, layouts, or styling.
---

# DESIGN.md — Linear-Inspired Native UI Guidelines

## 1. Visual Philosophy
- **Craft & Restraint**: High information density without clutter. Every pixel must earn its space.
- **No Decorative Fluff**: Avoid heavy drop shadows, rainbow gradients, glassmorphism blur, and oversized padding. Separate hierarchy via subtle surface elevation and hairline borders.
- **Keyboard-First**: Every primary flow must be reachable via keyboard navigation and shortcuts (e.g., `⌘K` command palette, `↑/↓` list selection, `Esc` dismiss).

## 2. Color Tokens (Light-First)
- **Surfaces (4-step depth)**:
  - Canvas / Window: `#FFFFFF`
  - Sidebar / Panel: `#F7F8F9`
  - Card / Elevated Surface: `#FCFCFD`
  - Hover / Active Row: `#F0F2F5`
- **Hairline Borders**:
  - Subtle divider: `rgba(0, 0, 0, 0.06)`
  - Interactive / Focus border: `rgba(0, 0, 0, 0.14)`
- **Typography Colors**:
  - Primary: `#111318` | Secondary: `#5C626E` | Muted / Shortcut hints: `#8C93A0`
- **Single Accent**: `#5E6AD2` (Hover: `#4E5AC0`) — reserve strictly for primary CTAs, active indicators, and focus rings.
- **Semantic**: Success `#1E8E5A` | Warning `#D97706` | Danger `#DC2626` (high contrast on light surfaces, never neon).

## 3. Typography & Rhythm
- **Fonts**: Native system sans-serif for UI; monospace (`tabular-nums`) for IDs, timestamps, counts, and shortcut badges.
- **Scale**: `12px` (meta/badges) · `13px` (default body/list rows) · `15px` (section headers) · `20px` (view title, semibold, tight tracking `-0.02em`).
- **Spacing Grid**: Strict `4px` base unit (`4 / 8 / 12 / 16 / 24px`). Keep list rows compact (`28px–34px` height).
- **Radius**: Crisp small radii — `6px` for buttons/inputs/rows, `8px–10px` for dialogs/popovers.

## 4. Interaction & States
- **Snappy Motion**: `120ms–150ms` ease-out transitions for hover/selection; zero bouncy springs on utility controls.
- **Complete States**: Every interactive element must define `default`, `hover`, `active`, `focus-visible`, and `disabled`; every async view must handle `loading` (quiet skeleton/spinner), `empty` (concise action hint), and `error` inline.
