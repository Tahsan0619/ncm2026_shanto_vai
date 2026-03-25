# Section 2: Technology Stack & Engine Selection

---

## 2.1 Recommended Stack

### Technology Decisions

| Component | Decision |
|---|---|
| **Version 1 (MVP)** | Browser — HTML + JavaScript. No install. Fast to build. 3–4 months. |
| **Version 2 (App)** | Unity 2D (C#) for Android + iOS. 8–12 months. |
| **Match Engine** | Pure JavaScript or C# class. No game engine needed for logic. |
| **Backend** | NO backend in Phase 1–4. Local saves only. Firebase added in Phase 5 only (multiplayer, cloud saves, leaderboards). |
| **Database** | SQLite for local saves. PostgreSQL for server-side (Phase 5+). |
| **Version Control** | Git + GitHub. Every line of code must be tracked. |

---

## 2.2 Engine Comparison

| Engine | Description | Recommendation |
|---|---|---|
| **Unity (C#)** | Mobile+PC+Web. Large community. Free until $200k/year. Best long-term. | **HIGH** |
| **Browser (HTML/JS)** | Fastest MVP. No install. Best for proving concept before building app. | **HIGH for MVP** |
| **Godot** | Free, open-source. Good 2D. Lower learning curve than Unity. | MEDIUM |
| **Python (Pygame)** | Good for prototyping engine logic only. Not for shipped mobile game. | PROTOTYPE ONLY |
| **Unreal Engine** | Best visuals. Far too complex for a management game. | NOT RECOMMENDED |

---

## 2.3 Performance Benchmarks — All Must Pass Before UI Is Built

| Benchmark | Target |
|---|---|
| Simulate 1 T20 match (240 deliveries) | < 0.5 seconds |
| Generate full 70-match season schedule | < 0.1 seconds |
| Load squad screen (5,000 players) | < 0.3 seconds |
| Load league table | < 0.2 seconds |
| Fast-simulate full season (70 matches) | < 10 seconds on mid-range Android |
| Player search with filters | < 0.5 seconds |

**Target device:** All Android phones from 2019+, 3GB+ RAM, 60fps UI.
