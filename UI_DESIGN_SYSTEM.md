# Mountain Rescue - UI/UX Design System ("The Stitch Standard")

## 1. Design Philosophy
**"Premium, Field-Ready, Alive"**
- **Premium**: High fidelity, glassmorphism, smooth motion.
- **Field-Ready**: High contrast, large touch targets, dark mode default.
- **Alive**: Pulse animations, smooth transitions, haptic feedback.

## 2. Color Palette & Theme
### Dark Mode (Default)
| Token | Value | Usage |
|-------|-------|-------|
| `bg-primary` | `#1E293B` (Slate 800) | Main background |
| `bg-secondary` | `#0F172A` (Slate 900) | Sidebar / Map Overlays |
| `accent-primary` | `#FF5722` (Deep Orange) | Primary Actions (Record, Rescue) |
| `accent-secondary`| `#00E5FF` (Neon Cyan) | User Location, Active Sync |
| `text-primary` | `#F8FAFC` (Slate 50) | Headings, Primary Text |
| `text-muted` | `#94A3B8` (Slate 400) | Subtitles, Meta data |
| `danger` | `#EF4444` (Red 500) | Stop Recording, Delete |
| `success` | `#10B981` (Emerald 500) | Sync Complete, GPS Locked |

## 3. Typography
**Font Family**: `Inter` (Sans-serif) - Clean, variable weight.
- **H1**: 32px, Bold, Tracking -1%
- **H2**: 24px, SemiBold
- **Body**: 16px, Regular, Height 1.5
- **Mono**: `JetBrains Mono` (for Coordinates/Logs)

## 4. Components

### 4.1 Mobile Recording Button ("The Pulse")
- **State: Idle**: Circle, Orange, Icon: Play.
- **State: Recording**: Square (Rounded), Red, Icon: Stop.
    - *Animation*: Outer ring pulses opacity (0.5 -> 0) every 2s.

### 4.2 Map Cards (Glassmorphism)
- **Style**:
    ```css
    background: rgba(30, 41, 59, 0.7);
    backdrop-filter: blur(12px);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 16px;
    box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
    ```

### 4.3 Web Admin Sidebar
- **Layout**: Fixed Left, 280px width.
- **Interaction**: Collapsible.
- **Active State**: Glow effect on right border (`box-shadow: 4px 0 12px rgba(0, 229, 255, 0.3)`).

## 5. Animations (Motion System)

| Trigger | Animation | Curve | Duration |
|---------|-----------|-------|----------|
| **Page Load** | Fade Up + Scale (0.95 -> 1) | `ease-out` | 300ms |
| **List Item Tap** | Scale Down (0.98) | `ease-in-out` | 100ms |
| **Modal Open** | Slide Up (from bottom) | `spring(damping: 20)` | 500ms |
| **Map Fly-to** | Smooth Pan/Zoom | `ease-in-out` | 2000ms |
