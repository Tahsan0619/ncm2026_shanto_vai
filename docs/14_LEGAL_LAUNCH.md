# Section 14: Legal, Licensing & Launch

---

## 14.1 Platform Fees

| Platform | Fee Structure |
|---|---|
| **Apple App Store** | 30% of IAP revenue (15% for developers under $1M/year) |
| **Google Play Store** | 15% of first $1M, 30% above that |
| **Steam (PC)** | 30% of all sales |

> All revenue projections must account for these cuts before calculating profit.

---

## 14.2 Monetisation Strategy

| Model | Details |
|---|---|
| **Free-to-Play + Cosmetic IAP** (recommended for mobile) | Game is free. Core gameplay always free. Revenue from cosmetics only: kit designs, stadium themes, manager avatars. Optional rewarded ads. **No pay-to-win.** |
| **Premium Paid App** (recommended for PC/Steam) | One-time purchase $10–$15. No ads, no IAP. Annual paid update (FM model). Best for hardcore cricket fans. |
| **Freemium Subscription** (recommended for web) | Free tier: 1 season, limited features. Premium $3–5/month: all features, all leagues, multi-season saves. |

---

## 14.3 Key Games to Study Before Building

| Game | What to Study |
|---|---|
| **Cricket Captain 2024** (~$15, Steam) | Most accurate cricket management game. Study every screen. Your closest competitor and best reference. |
| **Football Manager 2024** (~$60, Steam) | The gold standard of management games. Study depth of scouting, training, and morale systems. |
| **Hitwicket Superstars** (free) | Online cricket manager. Study multiplayer and auction interface. |
| **Cricket Director** (free browser) | Text-only simulation. Study how much depth is achievable without graphics. |

---

## 14.4 Multiplayer Architecture (Phase 5)

### Type

**Asynchronous** (not real-time). No permanent internet connection required.

### How It Works

1. Manager submits XI and tactics for scheduled match
2. Server simulates the match automatically
3. Result delivered via push notification
4. Offline managers: their match is simulated by opponent's submission
5. Response window: **24 hours per match**

> This design means multiplayer works even if players are offline.
