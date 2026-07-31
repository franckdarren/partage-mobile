---
name: Partage+
colors:
  surface: '#f3faff'
  surface-dim: '#bedfef'
  surface-bright: '#f3faff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#e6f6ff'
  surface-container: '#d8f2ff'
  surface-container-high: '#ccedfe'
  surface-container-highest: '#c6e8f8'
  on-surface: '#001f29'
  on-surface-variant: '#404943'
  inverse-surface: '#123441'
  inverse-on-surface: '#dff4ff'
  outline: '#707973'
  outline-variant: '#bfc9c1'
  surface-tint: '#2c694e'
  primary: '#0f5238'
  on-primary: '#ffffff'
  primary-container: '#2d6a4f'
  on-primary-container: '#a8e7c5'
  inverse-primary: '#95d4b3'
  secondary: '#8e4e14'
  on-secondary: '#ffffff'
  secondary-container: '#ffab69'
  on-secondary-container: '#783d01'
  tertiary: '#5a4400'
  on-tertiary: '#ffffff'
  tertiary-container: '#775b06'
  on-tertiary-container: '#fcd579'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#b1f0ce'
  primary-fixed-dim: '#95d4b3'
  on-primary-fixed: '#002114'
  on-primary-fixed-variant: '#0e5138'
  secondary-fixed: '#ffdcc4'
  secondary-fixed-dim: '#ffb780'
  on-secondary-fixed: '#2f1400'
  on-secondary-fixed-variant: '#6f3800'
  tertiary-fixed: '#ffdf96'
  tertiary-fixed-dim: '#e7c268'
  on-tertiary-fixed: '#251a00'
  on-tertiary-fixed-variant: '#5a4400'
  background: '#f3faff'
  on-background: '#001f29'
  surface-variant: '#c6e8f8'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.01em
  title-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-caps:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '700'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  safe-margin: 20px
  gutter: 12px
---

## Brand & Style
The design system is built on the pillars of communal trust, environmental stewardship, and radical accessibility. It adopts a **Modern Soft-Minimalism** style, utilizing generous whitespace and organic layering to create a digital environment that feels breathable and welcoming. The interface avoids aggressive sharp edges or clinical coldness, opting instead for a "human-centric" aesthetic that encourages neighbors to connect and share resources without friction.

The emotional response should be one of safety and optimism. By combining a clean, systematic structure with warm, tactile elements, the UI signals that this is a reliable utility for the community. Visuals are kept intentionally light to remain performative on various mobile devices while maintaining an eco-conscious, "low-ink" digital philosophy.

## Colors
The color palette is inspired by natural transitions. 
- **Primary (Green):** A lush, vibrant forest green used for growth-oriented actions, success states, and primary navigation. It represents the eco-friendly mission of reducing waste.
- **Secondary (Sun):** A soft, muted orange used for community alerts, urgent needs, and interactive "help" elements.
- **Tertiary (Sand):** A gentle yellow used sparingly for highlights and categorized tags related to food or warmth.
- **Neutrals:** The background uses a "Paper White" (#FCFCFA) to reduce eye strain, while text utilizes "Deep Charcoal" (#264653) to ensure high contrast and AAA accessibility ratings.

## Typography
This design system utilizes **Plus Jakarta Sans** for its friendly, open counters and modern geometric proportions. It provides the warmth of a rounded typeface with the professional structure of a geometric sans-serif.

For mobile-first legibility, body text never drops below 14px. Headlines utilize a slight negative letter-spacing to maintain a tight, editorial feel, while labels utilize increased tracking and bold weights to remain distinct even at small scales. Line heights are kept generous (1.5x) to ensure text-heavy community descriptions remain readable.

## Layout & Spacing
The layout follows an **8pt grid system** tailored for mobile environments. All components align to a 4px baseline to ensure vertical rhythm. 

A **2-column fluid grid** is used for card-based item listings, with a mandatory 20px "Safe Margin" on the left and right edges of the screen. Elements should utilize "Stacking" for primary information (Full-width cards) and "Tiling" for discovery (Half-width cards). Spacing between elements is dynamic: use 24px (lg) to separate distinct functional sections and 12px (sm) to group related content within a card.

## Elevation & Depth
Depth is communicated through **Tonal Layering** and soft, natural shadows. This design system avoids high-elevation shadows to keep the interface grounded.

- **Level 0 (Base):** The "Paper White" background.
- **Level 1 (Cards/Inputs):** Pure white surfaces with a very soft, diffused shadow (0px 4px 20px rgba(0,0,0,0.04)) and a 1px stroke in a light grey-green tint.
- **Level 2 (Modals/Overlays):** Elevated surfaces with a more pronounced shadow (0px 10px 30px rgba(0,0,0,0.08)) to indicate temporary interaction.

Navigation bars and sticky headers should use a subtle **Glassmorphism** backdrop-blur (12px) with 90% opacity to maintain context of the content scrolling beneath them.

## Shapes
The shape language is consistently **Rounded**, reflecting the "soft" and "approachable" brand personality. 

- **Standard Elements:** Buttons and input fields use a 0.5rem (8px) corner radius.
- **Container Elements:** Donation cards and profile sections use a 1rem (16px) radius to feel like distinct, touchable objects.
- **Indicators:** Map markers and status chips use the "Pill-shaped" (Full rounded) style to differentiate them from actionable containers.

## Components
### Buttons
- **Primary:** Solid "Primary Green" with white text. High-visibility for "Donate Now" or "Offer Help."
- **Secondary:** Outlined with 2px stroke in "Primary Green." Used for "Message" or "View Details."
- **Tertiary:** Text-only with an icon, used for low-priority actions like "Clear Filters."

### Cards (Donation/Need)
Cards are the primary unit of the app. They must feature a 1:1 aspect ratio image placeholder with a category chip in the top-left corner. Metadata (distance, time posted) is placed at the bottom in `body-sm`.

### Input Fields
Inputs use a "Soft-Well" style: a light gray background (#F4F4F2) with no border in the default state, transitioning to a "Primary Green" 2px border when focused.

### Map Markers
Custom markers are teardrop-shaped with a 4px white border. The icon inside represent the category (e.g., a fork for food, a shirt for clothing), color-coded by the secondary/tertiary palette.

### Navigation
A bottom persistent bar with 4-5 slots. Icons are "Linear" in the inactive state and "Solid Fill" with a primary color tint when active, accompanied by a small dot indicator below the icon.