# Section 15: Development Roadmap

---

## Phase Overview

| Phase | Timeline | What Gets Built |
|---|---|---|
| **Phase 1 — Core Engine** | Months 1–2 | Build ball-by-ball engine in pure JavaScript or C#. No UI. 10,000 simulations. Verify: avg score 162–172, avg wickets 6–7, boundary rate 18–22%. **This is the only Phase 1 deliverable. Do not proceed until all three pass.** |
| **Phase 2 — Season Skeleton** | Months 3–4 | 10 AI teams, basic player database (~150 players total). Full IPL schedule (70 matches). Points table, NRR, playoffs. Basic lineup selection UI. **By end:** complete season playable start to finish. |
| **Phase 3 — Management Layer** | Months 5–7 | Full auction system. Squad management. Training with attribute development. Contract system. Staff system. Basic morale. Save/load. **By end:** game feels like a management game, not just a simulation. |
| **Phase 4 — Depth & Polish** | Months 8–10 | Press conference system. Opposition analysis. Youth academy. Finance screen with sponsorships. Scouting network. Multi-season support. In-match decisions. 500+ commentary strings. Settings screen. **By end:** single-player game is feature-complete and ready for soft launch. |
| **Phase 5 — Multiplayer** | Months 11–14 | Firebase backend. Async multiplayer leagues. Head-to-head manager vs manager. Leaderboards. Push notifications. Cloud saves. |
| **Phase 6 — Launch** | Post Phase 5 | App store submission (Google Play + Apple). Monetisation integration. Soft launch in India first. Gather feedback. Iterate. Global launch. |

---

## Phase 1 Gate Criteria

Before moving to Phase 2, **all three must pass:**

1. **Average score:** 162–172 runs per innings
2. **Average wickets:** 6–7 per innings
3. **Boundary rate:** 18–22% (fours + sixes as % of total deliveries)
