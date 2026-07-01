# Frontend — React + Vite + Tailwind + Framer Motion + Zustand

A small, fast, typed app wired to the real API. No mock data anywhere.

## Stack
- Vite + React 18 + TypeScript
- Tailwind CSS (design tokens from `frontend-design`)
- Framer Motion (micro-interactions)
- Zustand (state) + axios (HTTP) + React Router v6 (nav, lazy routes)

## Typed API client (`src/lib/db.ts`)
```ts
import axios from 'axios'
import { Preferences } from '@capacitor/preferences'

const http = axios.create({ baseURL: import.meta.env.VITE_API_URL })
http.interceptors.request.use(async (c) => {
  const { value } = await Preferences.get({ key: 'token' })
  if (value) c.headers.Authorization = `Bearer ${value}`
  return c
})
http.interceptors.response.use((r) => r, (e) => Promise.reject(
  new Error(e.response?.data?.message ?? 'Connexion impossible')))

export const api = {
  async login(email: string, password: string) {
    const { data } = await http.post('/auth/login', { email, password })
    await Preferences.set({ key: 'token', value: data.token })
    return data.user
  },
  async me() { return (await http.get('/me')).data },
  async config() { return (await http.get('/config')).data },
  // ...one typed method per endpoint; return real data
}
```

## Store (`src/store/useStore.ts`)
```ts
import { create } from 'zustand'
export const useStore = create<State>((set) => ({
  ready: false, user: null,
  async bootstrap() {
    try { set({ user: await api.me() }) } catch { /* not logged in */ }
    set({ ready: true })
  },
  setUser: (user) => set({ user }),
  toast: (msg, kind) => {/* push to a Toaster */},
}))
```

## Routing with lazy pages (fast startup, esp. mobile)
```tsx
const Home = lazy(() => import('@/pages/Home'))
// ...
<Suspense fallback={<Splash />}>
  <Routes>{/* <Route> per page */}</Routes>
</Suspense>
```

## Design system (`src/components/ui.tsx`)
Build a tiny kit once — `Button`, `Sheet`, `Spinner`, `Toaster`, `Field`, `Card` — using the
`frontend-design` tokens. Reuse everywhere so the app feels coherent. Keep a `.inp` Tailwind class
for inputs. **No `backdrop-blur` on nav/sheets** (see `performance.md`).

## Data rules
- Screens fetch on mount from `api.*` and render real rows; show a real spinner while loading and a
  designed empty state when there is nothing (never a blank screen, never fake rows).
- Optimistic UI is fine, but reconcile with the server response.
- Images: crop client-side before upload; show avatars from the media route.

## Two apps, one codebase (optional)
If an admin app is needed, keep admin pages under `app/src/pages/admin` and let `admin-app` reuse
`../app/src` via the `@` alias + `VITE_APP_SCOPE=admin`. `resolve.dedupe: ['react','react-dom']` in
Vite forces a single React instance. The split is enforced server-side by role, not by the bundle.
```
