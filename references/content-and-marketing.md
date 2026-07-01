# Content, marketing & animation

Two failure modes to avoid: copy that reads like a language model wrote it, and a UI that animates
for the sake of animating. Fix both deliberately.

## Anti-AI copy (apply the `stop-slop` skill to every user-facing string)
- Active voice, human subject. "Save changes", not "Changes will be saved".
- No em dashes. No "not X, but Y" contrasts. No throat-clearing ("Here's the thing...").
- Kill adverbs. Cut filler. Specific beats vague: name the thing.
- Vary sentence length. Two items beat three. Don't end every paragraph on a punchy one-liner.
- Buttons state the outcome and keep the same word through the flow (button "Publish" → toast
  "Published"). Errors say what broke and how to fix it, in the app's voice.
- Empty states invite an action, they don't apologize.
Run the `stop-slop` checklist before shipping onboarding, paywall, empty states, emails, landing.

## Marketing (apply `cro` + `copywriting`)
- **Onboarding**: sell the benefit in the first slide, not the feature list. One idea per slide.
- **Paywall**: lead with what the user unlocks, show the plan you recommend, handle the price
  objection near the CTA. CTA copy states value ("Start free", not "Submit").
- **Landing page (vitrine)**: message-match the traffic, one primary CTA (download the app),
  trust signals near the CTA, an FAQ that kills objections. See the `cro` framework.
- Write real copy for the real subject. Generic copy makes a great design feel templated.

## Animation direction (deliberate, not decorative)
- **In-app**: Framer Motion for micro-interactions — page transitions, sheet spring, list stagger,
  button press. Subtle. 200–400ms. Respect `prefers-reduced-motion`.
- **Landing page**: GSAP + ScrollTrigger for scroll-reveals and a single orchestrated hero moment;
  Lenis for smooth scroll **on desktop only** (disable on touch — it fights native momentum and
  stutters on mobile). Detect: `matchMedia('(hover:none) and (pointer:coarse)')`.
- GSAP `.from()` animates TO the current computed value — if CSS sets `opacity:0`, use `.fromTo()`
  with an explicit end, or the element stays invisible.
- One signature motion beats ten scattered effects. If it doesn't carry meaning, cut it.

## Distinctive visual identity (apply `frontend-design`)
- Pick a palette (4–6 named hex), a display + body type pairing, and one signature element the
  app is remembered by. Avoid the three AI-default looks (cream+serif+terracotta;
  near-black+acid-accent; broadsheet hairlines). Derive choices from the app's actual subject.
```
