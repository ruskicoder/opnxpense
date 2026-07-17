---
name: SpendLogic Expressive
colors:
  surface: '#131313'
  surface-dim: '#131313'
  surface-bright: '#393939'
  surface-container-lowest: '#0e0e0e'
  surface-container-low: '#1c1b1b'
  surface-container: '#1f1f1f'
  surface-container-high: '#2a2a2a'
  surface-container-highest: '#353535'
  on-surface: '#e5e2e1'
  on-surface-variant: '#bbcac0'
  inverse-surface: '#e5e2e1'
  inverse-on-surface: '#313030'
  outline: '#86948a'
  outline-variant: '#3c4a42'
  surface-tint: '#4edea3'
  primary: '#6ffbbe'
  on-primary: '#003824'
  primary-container: '#4edea3'
  on-primary-container: '#005f40'
  inverse-primary: '#006c4a'
  secondary: '#adc6ff'
  on-secondary: '#122f5f'
  secondary-container: '#2c4677'
  on-secondary-container: '#9cb5ed'
  tertiary: '#ffddb8'
  on-tertiary: '#472a00'
  tertiary-container: '#ffb95f'
  on-tertiary-container: '#754900'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#6ffbbe'
  primary-fixed-dim: '#4edea3'
  on-primary-fixed: '#002114'
  on-primary-fixed-variant: '#005236'
  secondary-fixed: '#d8e2ff'
  secondary-fixed-dim: '#adc6ff'
  on-secondary-fixed: '#001a42'
  on-secondary-fixed-variant: '#2c4677'
  tertiary-fixed: '#ffddb8'
  tertiary-fixed-dim: '#ffb95f'
  on-tertiary-fixed: '#2a1700'
  on-tertiary-fixed-variant: '#653e00'
  background: '#131313'
  on-background: '#e5e2e1'
  surface-variant: '#353534'
  emerald-container: '#10b981'
  on-emerald-container: '#00422b'
  error-red: '#ffb4ab'
  warning-amber: '#e29100'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 57px
    fontWeight: '700'
    lineHeight: 64px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  title-lg:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '500'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.5px
  label-sm:
    fontFamily: JetBrains Mono
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  gutter: 16px
  container-margin: 24px
---

## Brand & Style

This design system is engineered for high-stakes financial environments where technical precision meets modern productivity. The personality is **authoritative, precise, and high-energy**, utilizing an **Expressive Material 3** aesthetic to manage high-density financial data without visual fatigue.

The style is characterized by a "Bento-Box" layout philosophy—grouping complex logic into distinct, highly-rounded containers. It blends **Modern Minimalism** with **Glassmorphic** accents to create a sense of depth and hierarchy. The emotional response should be one of "controlled power": the user feels equipped with a professional-grade tool that simplifies complexity through clear structural organization and vibrant semantic feedback.

**Key Visual Pillars:**
- **Technical Sophistication:** Clean lines and monospaced accents reinforce data integrity.
- **Organic Structure:** Aggressive corner radii (up to 28px) soften the rigid nature of financial ledgers.
- **Tonal Depth:** Hierarchy is established through surface luminance rather than traditional shadows.

## Colors

The system is anchored by a high-contrast **AMOLED Dark** theme. The primary brand color is **Emerald Green**, signifying financial health and growth. 

**Color Roles:**
- **Primary (#4edea3):** Reserved for core branding, active states, and successful financial statuses.
- **Primary Container (#10b981):** Used for high-emphasis call-to-actions and "Log" buttons.
- **Surface Strategy:** The background uses a pure dark neutral (#131313). Depth is created by "stepping up" the surface container values—the more interactive or elevated a component is, the lighter its gray value becomes (Surface &rarr; Container &rarr; High &rarr; Highest).
- **Semantic Feedback:** Use Tertiary (Amber) for pending or cautionary states and Error (Red) for budget overruns or failed transactions.

## Typography

The typographic system utilizes a dual-font strategy to balance human readability with technical precision.

- **Inter (Sans-Serif):** Used for all primary interface elements, headings, and body prose. It provides a clean, neutral foundation that scales perfectly from mobile screens to large dashboards.
- **JetBrains Mono (Monospace):** Used for financial figures, technical IDs (e.g., ORD-2023), table headers, and metadata labels. The monospaced nature ensures that columns of numbers align vertically, facilitating rapid scanning of budget data.

**Hierarchy Rules:**
- Use `display-lg` exclusively for hero currency amounts or primary KPI metrics.
- All uppercase labels must utilize `label-md` or `label-sm` with the defined letter spacing for a "pro-tool" aesthetic.
- Table data should prioritize `body-md` for text and `label-md` for numeric values.

## Layout & Spacing

The layout utilizes a **12-column fluid grid** for desktop dashboard views and a single-column stack for mobile. 

**Spacing Rhythm:**
- A strict **8px baseline grid** governs the layout.
- **Density:** Use `sm` (8px) for internal component padding (buttons, inputs) and `md` (16px) for card-level gutters.
- **Margins:** Desktop views should maintain a `container-margin` of 24px, while mobile viewports use a `gutter` of 16px.

**Form Factor Rules:**
- **Desktop:** Features a fixed 280px left sidebar for primary navigation.
- **Mobile:** Shifts to a 64px top app bar and an 88px bottom navigation bar for high-reachability actions.
- **Data Tables:** Implement sticky headers and a fixed first column (STT/ID) to maintain context during horizontal scrolling.

## Elevation & Depth

This system avoids heavy, traditional shadows in favor of **Tonal Layering** and **Glassmorphism**. Depth is a functional tool used to group information and define interaction layers.

- **Surface Tiers:** Backgrounds are `#131313`. Cards and primary containers rise to `surface-container` (#1f1f1f). Hovering or interacting with an element lifts it to `surface-container-high` (#2a2a2a).
- **Glassmorphism:** Use `backdrop-blur-md` (8px-12px) for sidebars and fixed top/bottom navigation bars. This maintains a sense of "place" as content scrolls beneath the interactive chrome.
- **Shadows:** Reserved only for floating elements that exist outside the main layout grid, such as Modals or the Floating Action Button (FAB). These should be soft, diffused, and slightly tinted with the surface color.
- **Focus States:** Indicated by a 2px Emerald border or a high-contrast ring, ensuring the user's focus is never lost in high-density tables.

## Shapes

The shape language is "Expressive Rounded," featuring a large variance in radii based on component scale. This organic rounding balances the "coldness" of technical financial data.

- **Inputs/Buttons:** Use the standard 8px (lg) radius for a compact, professional appearance.
- **Cards/Sections:** Use 12px (xl) to 16px (2xl) to create soft, distinct containers.
- **Structural Elements:** Modals, Bottom Sheets, and the Navigation Drawer leading edges utilize a generous 28px radius to signal high-level structural hierarchy.
- **Pills/Status:** Avatars, status tags, and navigation highlights are always `full` (pill-shaped) to distinguish them as atomic, non-container elements.

## Components

### Buttons & Actions
- **Primary Button:** Filled with `primary-container`, using `on-primary-container` for text. Corner radius is 8px.
- **FAB (Floating Action Button):** A 56x56px soft-square (16px radius) in Emerald Green, positioned at the bottom right for primary screen actions (e.g., "Add Project").

### Data Entry
- **Input Fields:** 56px height for touch-friendly targets. Backgrounds use `surface-container-highest` with a subtle `outline-variant` border. Labels use `label-sm` (Mono) positioned above the field.
- **Amount Input:** A specialized display-level input using `display-lg` typography for the currency value, emphasizing the core financial action.

### Cards & Tables
- **Action Cards:** Feature a header, a body with `md` (16px) padding, and a horizontal divider using `outline-variant/30` leading to an action footer.
- **Financial Tables:** High-density (row height 40px). Use alternating row colors (`surface-container-low` vs `surface`). Numeric cells must use `label-md` (JetBrains Mono) and be right-aligned.

### Modals & sheets
- **Contextual Bottom Sheets:** On mobile, modals slide up from the bottom with a 28px top-corner radius. They must include a `backdrop-blur-sm` scrim to isolate the task.
- **Action Panels:** Contextual utility bars (e.g., bulk delete/edit) float 16px above the bottom nav with a `shadow-lg` and `backdrop-blur-md`.