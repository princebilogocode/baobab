# Performance — the fluidity checklist

Target: instant-feeling, 60fps on a mid-range Android. WebView is not a desktop browser — treat it
like a constrained device.

## Startup
- **Lazy-load every route** (`React.lazy` + `Suspense`). Keep the initial bundle small; the login/
  first screen should paint fast. Measured impact on a real app: admin bundle 848KB → 356KB.
- Defer non-critical work until after first paint (analytics, push registration, prefetch).
- Hide the splash screen only once `bootstrap()` resolves, so users never see a flash of empty UI.

## Rendering
- **Do not use `backdrop-filter: blur()`** on persistent surfaces (nav bars, sheets, headers). It
  is very expensive to recomposite every frame on Android WebView. Use an opaque background.
- Animate only **transform** and **opacity**. Never animate `width`/`height`/`top`/`left` or
  Framer Motion `layout` inside long lists — it triggers layout thrash.
- Virtualize long lists. Memoize rows (`React.memo`). Stable keys.
- Compress and resize images before upload (client-side canvas). Serve right-sized avatars.

## Network & data
- Debounce polling (dashboards ≥ 15s, not 2–4s). Pause polling when the app is backgrounded or
  offline (Capacitor `App` + `Network`).
- Cache `config`/reference data; refetch on focus, not on every render.
- Batch requests where possible; show optimistic UI then reconcile.

## Landing page
- Disable Lenis smooth-scroll on touch devices (native scroll is smoother there).
- Lazy-load below-the-fold images (`loading="lazy"`), preload the hero asset only.
- Keep the APK download off the critical path; don't block first paint on it.

## Verify
- Build both apps (`vite build`) after each phase — a failed build is the cheapest bug to catch.
- Test on a real device/emulator, not just desktop Chrome. Scroll a long list, open sheets, switch
  tabs — it must not stutter.
```
