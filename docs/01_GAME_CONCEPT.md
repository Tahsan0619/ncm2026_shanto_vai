# Section 1: Game Concept, Core Loop & Naming Decision

A cricket manager game is a simulation where you control everything off the field — team selection, tactics, transfers, training, finances — while a match engine simulates results automatically, ball by ball. You never bat or bowl yourself. Your decisions determine the outcome.

---

## 1.1 Naming Decision — Make This Before Any Development Begins

> **DECIDE THIS FIRST.** Before your developer writes a single line of code, choose your naming strategy. All team names and player names in this document are placeholders. Replace every placeholder with your chosen names before handing to your developer.

### Option A — Fictional Franchise Names (RECOMMENDED for indie budget)

- e.g. "Mumbai Chargers" not "Mumbai Indians", "Chennai Kings" not "Chennai Super Kings"
- Use fictional player names throughout
- Legally safe
- How Cricket Captain operates

### Option B — Real IPL Names (requires BCCI license: $10,000–$100,000 USD, 6–18 months)

- Only pursue after the game is proven successful

**Decision must be made and written down. Do not start the player database without it.**

---

## 1.2 Core Game Loop

### Match Day Loop

```
Set playing XI → Set batting order → Assign bowling plan → Simulate match → Review result → Adjust squad and tactics
```

### Weekly Loop

```
Check inbox → Handle transfers → Set training → Manage staff → Review upcoming fixtures → Attend press conference
```

### Season Loop

```
Auction → Build squad → Play 14 league matches → Qualify for playoffs → Win tournament → Rebuild for next season
```

---

## 1.3 Core Pillars

1. **Team Management** — Squad selection, playing XI, batting order, field placement
2. **Match Simulation** — Ball-by-ball engine runs automatically; your decisions are the input
3. **Transfer Market** — Auction, direct buying, selling, loans, contract management
4. **League Competition** — 10-team IPL-style tournament with playoffs and trophy
5. **Player Development** — Training, youth academy, mentoring, skill improvement
6. **Finance & Board** — Budget, sponsorships, board confidence, job security
7. **AI Competition** — 9 AI-managed teams that scout, bid, pick lineups, and adapt

---

## 1.4 Manager vs Engine

| Manager Decides | Engine Does Automatically |
|---|---|
| Pick playing XI (11 players) | Simulate every ball (120 per T20 innings) |
| Set batting order 1–11 | Calculate outcome of each delivery using formulas |
| Choose bowling rotation | Determine wicket type when dismissal occurs |
| Set fielding positions | Generate scorecard and player statistics |
| Set team tactics | Update player form after match |
| Buy, sell, auction players | Apply injuries from fitness and workload data |
| Negotiate and sign contracts | Run all 9 AI teams' decisions automatically |
| Set training schedules | Simulate transfer market and auction for AI teams |
| Handle press conferences | Generate commentary text for each delivery |
| Manage staff | Calculate NRR and update league standings |

---

## 1.5 Game Modes

| Mode | Description |
|---|---|
| **IPL Campaign** (build first) | 10-team franchise league. Full auction. Playoffs. Most popular. Launch with this. |
| **International Trophy** | Manage national team. No transfers. ICC-style tournament. Tactics-only. |
| **T20 World Cup** | Short cup format. Good for casual and mobile players. |
| **Career Mode** | Manage across multiple seasons and clubs. Long-term players. |
| **Challenge Scenarios** | Start with a weak squad. Build them to champions. |

> **Important:** Start with T20 only. 20 overs, 120 balls per innings. Calibrate engine against real IPL data. Once T20 works correctly, ODI and Test use the same engine with different rules applied.
