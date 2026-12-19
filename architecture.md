# EgyLancer — Architecture & Design

## Project
An Arabic-first responsive freelance marketplace prototype for global clients and Egyptian freelancers. The prototype uses fictional seed data and browser-local state. Supabase, real identity verification, storage, and PayPal are not connected.

## Design direction
Three low-probability directions considered (tail estimates): **Civic fintech editorial (0.08, selected)** — trustworthy public-service clarity with premium finance details; **Cairo neo-brutalism (0.05)** — bold oversized type and hard borders; **soft digital atelier (0.03)** — expressive portfolio-led layouts and warm surfaces.

### Design Movement
Civic fintech editorial: the calm precision of a modern financial cooperative paired with the warmth and confidence of Egyptian creative work.

### Core Principles
1. Fairness should be visible: queue order and pricing are legible, never disguised as ranking.
2. Trust comes from clear boundaries: demo-only financial and identity actions are labelled at the point of use.
3. Expertise and emerging talent receive equal visual dignity.
4. International usability without losing Egyptian identity.

### Color Philosophy
Ink-green conveys dependable stewardship; warm paper keeps the interface approachable; muted olive and terracotta distinguish opportunity paths without implying hierarchy; gold is reserved for ratings and small moments of achievement. Dark mode uses deep evergreen surfaces rather than pure black.

### Layout Paradigm
A compact, persistent workspace rail anchors a broad editorial canvas. The marketplace opens with a typographic statement and live-queue vignette, then shifts into tabular, scan-friendly talent cards. Dashboards use stacked summary strips and split work panels rather than generic centered grids.

### Signature Elements
- A three-stroke geometric mark suggesting an Egyptian delta and a queue progressing forward.
- Numbered queue chips, with a subtle green “you are here” treatment in the freelancer dashboard.
- A dotted queue-line motif and a small stamped “FAIR TURN” seal for fairness cues.

### Interaction Philosophy
Fast and reversible demo controls; queue-affecting actions have clear labels, instant feedback, and visible state changes. No simulated action is presented as a real transfer or verification. Motion is restrained and honors reduced-motion preferences.

### Animation
Short 150–220ms opacity/translate transitions for tabs, cards, and toast notices; a gentle queue-progress fill; no looping hero motion. Disable nonessential movement with `prefers-reduced-motion`.

### Typography System
Use a clean system sans-serif stack with Arabic-capable fallbacks (`Noto Sans Arabic`, `Tahoma`, sans-serif); use a compact uppercase system-sans for Latin micro-labels. Headlines are bold and tightly led, body copy is regular with generous Arabic line height, and numeric queue/financial values use tabular numerals.

### Brand Essence
A fair freelance marketplace that gives global clients clear access to Egyptian talent and lets beginners build a portfolio through a transparent queue. **Fair, capable, welcoming.**

### Brand Voice
Headlines are direct and optimistic; controls name their outcome; microcopy avoids guarantees beyond the prototype. Examples: “فرصتك تبدأ من هنا” and “الترتيب واضح. والفرصة للجميع.”

### Wordmark & Logo
A custom three-bar delta/forward-queue mark next to the EgyLancer wordmark, with the Arabic name as a smaller companion line.

### Signature Brand Color
Deep Nile green: `#1c7257`.

## Technical architecture
- Next.js App Router, React, TypeScript, Tailwind CSS, Lucide React.
- Single interactive prototype screen with role-specific client-side views and browser `localStorage` for demo preferences and queue state.
- No server or hosted database provisioned in the prototype. `schema.sql`, `.env.example`, and README describe a later Supabase integration, including RLS and private identity-document storage intent.
- PayPal and withdrawals are simulated only. No credentials, real identity documents, uploads, escrow, payouts, or dispute transfers are handled.
- Project runtime: Next.js dev server on port 3000; primary route `/`.

## Structure
- `src/app/page.tsx`: marketplace and role dashboards, local demo state, simulated interactions.
- `src/app/globals.css`: responsive visual system and dark theme.
- `src/app/layout.tsx`: root shell and metadata.
- `public/manus-routes.json`: declared public page routes.
- `schema.sql`: future Supabase/PostgreSQL starting schema.
- `.env.example`, `README.md`: integration/deployment checklist.
