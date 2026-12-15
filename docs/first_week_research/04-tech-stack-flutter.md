# CricNation – Tech Stack Assessment (is Flutter a good choice?)

Status: Draft v0.1 · 2026-11-16

## Verdict
**Yes: Flutter is a good fit for the player mobile app (Android + iOS), and acceptable for authenticated web dashboards. It is not the best choice for public, SEO-sensitive web pages.** Recommended approach below.

## Fit by feature
| Feature | Flutter fit | Notes |
|---|---|---|
| Teams, XI, preferences, booking UI | Excellent | Single codebase, fast UI iteration |
| Maps and ground search | Good | `google_maps_flutter` |
| Payments (Razorpay, UPI) | Good | Official `razorpay_flutter` plugin |
| Push notifications | Good | Firebase Messaging |
| Online scoring UI | Excellent | Lots of custom UI and state |
| Offline scoring + local DB | Good | Drift/SQLite, event-log sync |
| **BLE device-to-device sync** | Medium/risky | `flutter_blue_plus` handles the central role well; acting as a BLE *peripheral* is limited and differs on iOS/Android. May need native code (platform channels). Alternatives: Android Nearby Connections, iOS MultipeerConnectivity. **Do a feasibility spike early.** |
| Live multi-phone streaming | Medium | Use a managed service (LiveKit, Agora, Mux, or Cloudflare Stream) with their Flutter SDKs; avoid building media pipelines |
| Short-video feed (Phase 3) | Good | `video_player` plus CDN; moderation is the real work |
| Owner/admin web dashboard | OK | Flutter web works for logged-in tools; heavier initial load |
| Public ground pages (SEO, sharing) | Weak | Flutter web is poorly suited to SEO; use a separate lightweight site |

## Recommendation
- **Player app**: Flutter (Android + iOS).
- **Ground owner app**: Flutter mobile (decided: owners work from phones). Ship as an "Owner mode" in the same app or a lightweight sibling app sharing a package; prefer a separate lightweight app if owner UX should stay simple. Push plus WhatsApp for new-booking alerts.
- **Admin portal**: Flutter web (internal, authenticated) so all code stays in Dart; a React/Next.js dashboard is an equally valid alternative.
- **Public marketing/ground pages**: simple Next.js (or Astro) site, added later for SEO/WhatsApp sharing. Not needed at MVP.
- **Backend**: Supabase (managed Postgres, auth with phone OTP, row-level security, realtime, storage). Postgres matters here because the booking double-booking guard uses an exclusion constraint (see data model). Alternative: NestJS or FastAPI plus Postgres if you need more custom logic or want to avoid vendor lock-in.
- **Payments**: Razorpay (UPI, cards, Route for split payouts to owners).
- **Notifications**: FCM push, plus SMS/WhatsApp via a provider (MSG91, Gupshup, Twilio).
- **Maps**: Google Maps Platform. **Infra**: managed cloud in the Mumbai/Hyderabad region (AWS ap-south-1 or GCP asia-south1; Supabase also has India regions).
- **State management**: Riverpod. **Local DB**: Drift. **Routing**: go_router. **CI/CD**: GitHub Actions and Codemagic or Fastlane.

## Alternatives considered
| Option | Pros | Cons |
|---|---|---|
| React Native | Large talent pool, shares code with Next.js | BLE and native module quality varies; UI consistency takes more effort |
| Native (Kotlin + Swift) | Best BLE/streaming control | Double the work and cost |
| PWA only | Cheapest | Weak BLE/background support, poor store presence |

## Risks and mitigations
1. BLE scoring sync (Phase 2): build a 1–2 week spike in Phase 1; fall back to Wi-Fi/online-with-queue if unreliable.
2. Flutter web bundle size: keep admin/owner portal desktop-only and authenticated.
3. Vendor lock-in with Supabase: keep business logic in SQL/functions that are portable to any Postgres.
4. Store policies: payments for physical services (ground bookings) can use Razorpay without in-app purchase fees; digital goods (premium subscription) may need Apple/Google billing.

## Next steps
1. Confirm stack (Flutter + Supabase + Razorpay) or flag objections.
2. Set up the monorepo (`app/`, `portal/`, `supabase/`, `docs/`).
3. Create the Postgres schema from `03-data-model.md` and run the BLE feasibility spike.
