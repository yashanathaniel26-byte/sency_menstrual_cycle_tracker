---
name: Sency
colors:
  surface: '#fcf9f9'
  surface-dim: '#dcd9d9'
  surface-bright: '#fcf9f9'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f3f3'
  surface-container: '#f0eded'
  surface-container-high: '#eae7e7'
  surface-container-highest: '#e4e2e2'
  on-surface: '#1b1b1c'
  on-surface-variant: '#554244'
  inverse-surface: '#303031'
  inverse-on-surface: '#f3f0f0'
  outline: '#887274'
  outline-variant: '#dbc0c3'
  surface-tint: '#9f3c52'
  primary: '#9c3a4f'
  on-primary: '#ffffff'
  primary-container: '#bb5267'
  on-primary-container: '#fffbff'
  inverse-primary: '#ffb2bd'
  secondary: '#655c5f'
  on-secondary: '#ffffff'
  secondary-container: '#eddfe2'
  on-secondary-container: '#6c6265'
  tertiary: '#006b33'
  on-tertiary: '#ffffff'
  tertiary-container: '#1f8546'
  on-tertiary-container: '#f7fff3'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffd9dd'
  primary-fixed-dim: '#ffb2bd'
  on-primary-fixed: '#400013'
  on-primary-fixed-variant: '#80253b'
  secondary-fixed: '#eddfe2'
  secondary-fixed-dim: '#d0c3c6'
  on-secondary-fixed: '#201a1c'
  on-secondary-fixed-variant: '#4d4547'
  tertiary-fixed: '#96f8ab'
  tertiary-fixed-dim: '#7adb91'
  on-tertiary-fixed: '#00210b'
  on-tertiary-fixed-variant: '#005226'
  background: '#fcf9f9'
  on-background: '#1b1b1c'
  surface-variant: '#e4e2e2'
typography:
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  title-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 26px
  title-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 22px
  body-sm:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1.25rem
  margin: 2rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system supports a calm, empathetic, and uncluttered personal health and wellness desktop web application for cycle and symptom tracking. The interface is designed for individuals seeking a private, reassuring space to log daily physical symptoms, moods, and cycle phases without clinical coldness or visual overwhelm.

The aesthetic blends **Minimalism** with **Modern Softness**:
- **Generous whitespace** and clear visual breathing room reduce cognitive load during daily check-ins.
- **Warm, organic neutrals** replace stark clinical whites and cold grays, creating an inviting, approachable atmosphere.
- **Clean flat cards** with soft rounded corners (12px–16px) and subtle borders provide gentle structure without heavy shadows or glassmorphism.
- **Indonesian-first localization** ensures all labels, status indicators, and microcopy feel natural, supportive, and respectful.

## Colors

The palette pairs warm, grounding neutrals with a gentle Dusty Rose accent and muted semantic tones.

### Surface & Canvas
- **Main Background:** Warm Off-White (`#FAF7F7`) — provides a soft, non-glaring canvas for extended reading and logging.
- **Cards & Elevated Surfaces:** Pure White (`#FFFFFF`) — creates crisp, clean separation for content modules.
- **Left Sidebar:** Soft Blush (`#FDF2F4`) — subtly anchors primary navigation without competing with main content.
- **Subtle Borders & Dividers:** `#EEDFE2` — low-contrast rose-tinted gray for card outlines and table dividers.

### Brand & Interactive Accents
- **Primary Accent:** Dusty Rose (`#C95D72`) — used for primary CTAs, active navigation states, and key cycle phase highlights.
- **Secondary Accent / Hover / Pills:** Blush Pink (`#FCEEF1`) — used for hover states, selected symptom pills, and soft tinted containers.

### Typography
- **Primary Text:** Deep Charcoal (`#2B2426`) — high-contrast, warm dark tone for headings and body copy.
- **Secondary Text:** Muted Taupe (`#6E6266`) — used for timestamps, helper text, and secondary metadata.

### Semantic & Status Badges
- **Dalam Rentang (Normal / In Range):** Sage Green text (`#2E7D5B`) on `#E6F4EC` badge background.
- **Perlu Diperhatikan (Needs Attention):** Warm Amber text (`#B25E09`) on `#FFF4E2` badge background.
- **Error / Peringatan:** Soft Crimson text (`#C62828`) on `#FDECEC` badge background.

## Typography

The typographic pairing combines **Plus Jakarta Sans** for headings and section titles with **Inter** for body copy, form inputs, and data-dense labels.

- **Plus Jakarta Sans** brings subtle warmth and rounded geometric terminals that reinforce the empathetic tone of the application.
- **Inter** ensures crisp legibility at small sizes for Indonesian symptom labels, calendar dates, and cycle statistics.
- **Numeric Alignment:** Use `tabular-nums` on all cycle day counters, dates, and duration metrics so numbers align cleanly across tables and calendar grids.

## Layout & Spacing

This design system uses a **12-column fluid grid** for the main content area paired with a **fixed left navigation sidebar** (`240px`–`260px` wide) on desktop viewports.

### Breakpoints & Adaptation
- **Desktop (`>= 1024px`):** Persistent Soft Blush (`#FDF2F4`) left sidebar, 12-column fluid main canvas with `2rem` (`32px`) outer margins and `1.25rem` (`20px`) column gutters.
- **Tablet (`768px – 1023px`):** Collapsible sidebar drawer; main canvas uses an 8-column grid with `1.5rem` (`24px`) margins.
- **Mobile (`< 768px`):** Bottom navigation or top drawer; 4-column grid with `1rem` (`16px`) margins and `0.75rem` (`12px`) gutters.

### Spacing Rhythm
- Use `space-xs` (`4px`) and `space-sm` (`8px`) for tight inline groupings such as icon-to-label pairs and pill badges.
- Use `space-md` (`16px`) for internal card padding on compact widgets and vertical form field gaps.
- Use `space-lg` (`24px`) for standard card padding and section separations.
- Use `space-xl` (`32px`) for major page-level vertical rhythm.

## Elevation & Depth

Visual hierarchy relies on **low-contrast outlines** and **subtle tonal layering** rather than heavy drop shadows or glassmorphism.

- **Tonal Separation:** The Warm Off-White (`#FAF7F7`) canvas sits behind Pure White (`#FFFFFF`) cards and the Soft Blush (`#FDF2F4`) sidebar, establishing clear spatial zones through gentle color shifts.
- **Subtle Borders:** Cards and interactive containers use a `1px solid #EEDFE2` border to define edges cleanly.
- **Light Ambient Elevation:** Floating elements (dropdowns, date pickers, tooltips) use a minimal, warm-tinted shadow (`0 4px 16px rgba(43, 36, 38, 0.06)`) paired with a `1px solid #EEDFE2` border. Avoid backdrop blurs or heavy glassmorphic overlays.

## Shapes

The shape language is **softly rounded** to feel approachable, safe, and organic.

- **Cards & Containers:** `12px` to `16px` border radius (`0.75rem`–`1rem`), creating gentle, pillowy boundaries.
- **Buttons & Inputs:** `8px` to `12px` border radius (`0.5rem`–`0.75rem`).
- **Pills, Status Badges & Symptom Chips:** Full pill rounding (`9999px`) for tactile, friendly selection states.

## Components

All UI labels, placeholders, and status messages are written in **Indonesian**.

### Buttons
- **Primary Button:** Solid Dusty Rose (`#C95D72`) background, Pure White (`#FFFFFF`) text, `10px` border radius, `10px 20px` padding. Hover darkens slightly (`#B54D61`).
- **Secondary Button:** Blush Pink (`#FCEEF1`) background, Dusty Rose (`#C95D72`) text, `1px solid #EEDFE2` border.
- **Ghost / Text Button:** Transparent background, Muted Taupe (`#6E6266`) or Dusty Rose (`#C95D72`) text; Blush Pink (`#FCEEF1`) background on hover.

### Chips & Symptom Pills
- **Default:** Pure White (`#FFFFFF`) background, `1px solid #EEDFE2` border, Deep Charcoal (`#2B2426`) text, full pill radius.
- **Selected:** Blush Pink (`#FCEEF1`) background, `1px solid #C95D72` border, Dusty Rose (`#C95D72`) medium-weight text.

### Status Badges
- **Dalam Rentang:** `#E6F4EC` background, `#2E7D5B` text, `label-md` typography, full pill radius.
- **Perlu Diperhatikan:** `#FFF4E2` background, `#B25E09` text, `label-md` typography, full pill radius.
- **Error:** `#FDECEC` background, `#C62828` text, `label-md` typography, full pill radius.

### Cards
- Pure White (`#FFFFFF`) background, `1px solid #EEDFE2` border, `16px` border radius, `24px` (`space-lg`) internal padding.

### Input Fields
- Pure White (`#FFFFFF`) background, `1px solid #EEDFE2` border, `10px` border radius, `12px 14px` padding.
- Focus state uses a `1.5px solid #C95D72` border with a soft `0 0 0 3px rgba(201, 93, 114, 0.12)` ring.
- Placeholder text in Muted Taupe (`#6E6266`).

### Checkboxes & Radio Buttons
- `18px × 18px` with `4px` radius (checkbox) or full circle (radio), `1.5px solid #EEDFE2` border.
- Checked state fills with Dusty Rose (`#C95D72`) and a crisp white checkmark or inner dot.

### Lists & Cycle Calendar Cells
- **Lists:** Clean rows separated by `1px solid #EEDFE2` dividers with `12px`–`16px` vertical padding.
- **Calendar Day Cells:** Soft `10px` rounded squares. Active cycle days use Blush Pink (`#FCEEF1`) fills; predicted fertile/ovulation windows use subtle dashed `#C95D72` outlines; today's date features a `1.5px solid #C95D72` ring.