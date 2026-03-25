# Section 5: AI System — All 9 Opponent Teams

---

## 5.1 AI XI Selection — Corrected Algorithm (11 Players)

### Step-by-Step Algorithm

**Step 1:** Include 1 wicket keeper (`fitness > 60`).

**Step 2:** Filter squad: `fitness > 60 AND form > 40`.
- Fallback if fewer than 11 eligible: reduce fitness threshold to 40, then 20.
- If still < 11: forfeit match, grant win to opponent.

**Step 3:** Select 2 openers:
```
Score = (bat_front_foot + bat_back_foot + bat_powerplay) / 3
Pick top 2. Exclude keeper.
```

**Step 4:** Select 3 middle order (exclude keeper and openers):
```
Score = (bat_aggression + bat_death + bat_power) / 3
Pick top 3.
```

**Step 5:** Select 1 bowling all-rounder (exclude all above):
```
Score = (bat_front_foot + bat_aggression + best_bowling_attribute) / 3
```

**Step 6:** Select 4 specialist bowlers (exclude all above):
- 2 pace: highest `(bowl_pace + bowl_accuracy) / 2`
- 1 spinner: highest `(bowl_spin_accuracy + bowl_middle_overs) / 2`
- 1 extra: **AGGRESSIVE** → +1 pace | **BALANCED** → +1 pace | **CONSERVATIVE** → +1 spinner

**Step 7:** COUNT: 1 + 2 + 3 + 1 + 4 = **11. CONFIRMED.**

**Step 8:** Bowling constraint: count players where `bowl_accuracy > 30` >= 5.
- If < 5: replace lowest-batting non-bowler with next best bowler.

**Step 9:** Overseas check: if overseas > 4, drop lowest-rated overseas player.

### De-Duplication Rule

Remove each selected player from pool before next step. No player can be selected for two positions.

---

## 5.2 AI Batting Order

Run after XI selection:

| Position | Selection Criteria |
|---|---|
| **1–2** | The 2 openers (higher `opener_score` bats 1st) |
| **3** | Best remaining by `(bat_front_foot + bat_concentration) / 2` |
| **4–5** | Next 2 by `(bat_aggression + bat_power) / 2` |
| **6** | The bowling all-rounder |
| **7** | Wicket keeper |
| | **Exception:** IF keeper `bat_CA > 70`, move to position 5, shift 5→7 |
| **8–11** | 4 specialist bowlers, ranked by `(bat_front_foot + bat_aggression + bat_power) / 3`, best at 8 |

---

## 5.3 AI Bowling Rotation

Before each over: `eligible_bowlers = [b for b in XI if bowler_overs[b] < 4]`

### Powerplay (Overs 1–6)

- Use top 2 by `bowl_new_ball + bowl_pace`
- Alternate: P1 overs 1, 3, 5 and P2 overs 2, 4, 6
- If P1 or P2 exhausted: replace with next highest `bowl_new_ball` from eligible

### Middle Overs (Overs 7–15)

- Spinner (`bowl_spin_accuracy > 60`) bowls 3–4 overs
- Remaining pace bowlers fill the rest
- If `wickets_down > 5`: bring back best wicket-taker regardless of phase

### Death Overs (Overs 16–20)

- Use `bowl_death` ranked bowlers
- **Never use spinner in final 2 overs**
- Exception: if no eligible pace bowler remains

### Fallback (any over)

If preferred bowler exhausted: select highest `bowl_accuracy` from `eligible_bowlers` for current phase.

### Panic Modes

| Trigger | AI Action |
|---|---|
| **Bowling-first panic:** `wickets_down >= 7 AND over <= 16` | Bring wicket-taker now |
| **Chasing panic:** `required_RR > 12` | Bring best wicket-taker immediately |
| **Chasing panic:** `required_RR > 15` | Use all remaining pace resources now |

---

## 5.4 AI Auction Bidding

### Setup

Each AI team defines **NEED PROFILE** before auction:
```
need_opener, need_middle, need_finisher, need_pacer, need_spinner, need_keeper
```

| Need Level | Condition |
|---|---|
| HIGH need | Position has < 2 players with CA > 65 |
| LOW need | Position has >= 3 such players |

### For Each Player in Auction

```
player_value = (Player_CA / 100) × tier_multi × need_multi
```

| Tier | Multiplier |
|---|---|
| Elite | 2.0 |
| Very Good | 1.5 |
| Good | 1.0 |
| Average | 0.6 |

| Need | Multiplier |
|---|---|
| HIGH | 1.4 |
| MEDIUM | 1.0 |
| LOW | 0.5 |

### Bidding Logic

```
max_bid = player_value × (remaining_budget × 0.25)
```

**Hard limit:** never > 30% of total budget on one player

### Budget Floor Check

```
remaining_budget >= (squad_slots_needed × 20 lakh)
If floor check fails: STOP all bidding for rest of auction.
```

### Bid Decision Matrix

| Condition | Action |
|---|---|
| `current_bid < max_bid × 0.70` | Bid = `current_bid + increment` |
| `current_bid 0.70–1.00 × max_bid` | Bid at **50% probability** |
| `current_bid > max_bid` | Stop bidding |

**Always reserve >= 20% of budget for later lots.**

### Difficulty Modifier on Bid Precision

| Difficulty | `bid_precision` |
|---|---|
| Easy | `random(0.6, 1.0)` |
| Medium | `random(0.8, 1.0)` |
| Hard | `random(0.97, 1.0)` |
| Legend | `1.0` |

```
final_bid = calculated_bid × bid_precision
```

---

## 5.5 AI Difficulty Levels

| Difficulty | Behaviour |
|---|---|
| **Easy** | 70% optimal decisions. Overbids average players, underbids quality. Random sub-optimal choices 30% of time. For first-time players. |
| **Medium** (default) | 85% optimal. Occasional tactical errors. Bowls spinner at death sometimes. May pick a slightly unfit player. |
| **Hard** | 98% optimal. Near-perfect auction. Records opponent's most-dismissed batting positions and targets them next match. |
| **Legend** | 100% optimal + analyses your last 3 match results to find and exploit weaknesses specifically. |

---

## 5.6 AI Team Personality

### Assignment at Game Start

- **3–4 teams:** AGGRESSIVE
- **3–4 teams:** BALANCED
- **2–3 teams:** CONSERVATIVE

### Aggressive Profile

| Aspect | Behaviour |
|---|---|
| Auction | Targets power hitters and fast bowlers above all else |
| XI | Picks highest `bat_base_sr` openers regardless of average |
| Batting | Sends pinch-hitter if RR falls behind target |
| Bowling | Always uses fastest bowler at death |

### Balanced Profile

| Aspect | Behaviour |
|---|---|
| Auction | Best `combined_CA` per crore spent (value-oriented) |
| XI | Solid openers + power at positions 4–6 |
| Bowling | Spreads resources evenly across all 20 overs |

### Conservative Profile

| Aspect | Behaviour |
|---|---|
| Auction | Prefers experienced proven players over young talent |
| XI | Highest average batters, not highest SR |
| Batting | Protects wickets in powerplay, accelerates from over 14 |
| Bowling | Uses spinners more than other teams |

### Key Rule

**Personality + Difficulty:** Personality defines **WHAT** decisions to make. Difficulty defines **HOW WELL** they are executed. Both apply simultaneously to every AI decision.

### AI Impact Player

```
Substitute IF batting second AND required_RR > 10 AND over >= 12.
Sub in: highest (bat_power + bat_aggression) player not in XI.
```
