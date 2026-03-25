# Section 12: Save System, Architecture & Performance

---

## 12.1 Save System

### Phase Strategy

| Phase | Approach |
|---|---|
| Phase 1–4 | **LOCAL SAVE ONLY.** JSON files. No internet required. |
| Phase 5+ | Add Firebase for cloud sync, multiplayer, leaderboards. |

### Save Slots

3 save slots: `save_slot_1.json`, `save_slot_2.json`, `save_slot_3.json`

### Save File Contains

| Data | Description |
|---|---|
| All player records | All 42 attributes + contracts via contracts table |
| All team records | Budget + staff + season history |
| Current season state | Schedule + results + standings |
| Manager profile | Name + achievements + history |
| Settings | Difficulty + simulation speed + preferences |
| `save_version` | Integer (increment on every schema change for migration) |

### Auto-Save Triggers

- After every match result
- After every transfer
- After every auction
- On app background/close

### Crash Recovery

- Keep last **3 auto-saves** per slot
- On load: verify checksum. Mismatch: offer previous auto-save.

### Version Migration Pattern

```
On load: check save_version against current app version.
Run migration chain:
    v1→v2: add mentor_id
    v2→v3: add player_match_stats
    etc.

If migration fails: preserve old save, show error, allow rollback.
```

---

## 12.2 Simulation Speed Modes

| Mode | Description |
|---|---|
| **Mode 1: Full Commentary** | Every ball displayed with commentary. 0.5s pause between balls. Manager can change bowler/field between overs. Default for own matches. |
| **Mode 2: Over Summary** | End-of-over summary only. Manager acts between overs. 0.1s per over. Fastest for own matches. |
| **Mode 3: Instant Result** | Skip to final score. No in-match decisions. Default for AI vs AI matches and fast-simulated away fixtures. |

---

## 12.3 Team Composition Validation

### Block Match from Starting if Any Check Fails

| Validation | Requirement |
|---|---|
| `players_selected` | == 11 |
| `count(is_keeper)` | == 1 |
| `count(overseas_players)` | <= 4 |
| `count(players_who_can_bowl: bowl_accuracy > 30)` | >= 5 |
| All selected players | `fitness > 20` |
| Batting order | Positions 1–11 all assigned |

---

## 12.4 Opposition Analysis System

### Availability

2 in-game days before each match.

### Data Source

Opponent's `player_match_stats` and `matches` tables.

### Report Sections

#### 1. Batting Threats

Top 3 batters by runs scored this season.
- Show: name, runs, avg, SR, weakness (low `bat_vs_spin` or `bat_vs_swing`)

#### 2. Bowling Threats

Top 3 wicket-takers.
- Show: name, wickets, economy, strength (pace/spin/swing)

#### 3. Pitch Forecast

Venue's `pitch_type` from stadiums table.
- Recommendation: "This pitch favours X. Consider extra Y bowler."

#### 4. Recent Form

Opponent's last 5 results as W/L/NR sequence.

#### 5. Head-to-Head

Your record vs this opponent this season.

> **No new DB table needed** — all data from existing tables.

---

## 12.5 Injury System

### Injury Probability per Match

```
base_risk = 0.03   (3% per match at average fitness)
```

#### Intensity Factor

| Activity | Factor |
|---|---|
| Batting | 1.0 |
| Bowling 4 overs | 1.3 |
| Full day fielding | 1.5 |

```
injury_prob = base_risk × (1 - player.fitness / 100) × intensity_factor
```

### Injury Types and Recovery (weeks)

| Injury | Recovery (weeks) |
|---|---|
| Hamstring | 4–8 |
| Quad | 3–6 |
| Calf | 2–4 |
| Ankle | 2–6 |
| Knee | 6–12 |
| Back | 3–8 |
| Shoulder | 4–10 |
| Side strain | 2–4 |
| Finger | 1–3 |
| Wrist | 2–6 |
| Concussion | 1–2 |
| Fatigue | 1–2 |

### Fitness on Return

```
fitness_on_return = random_uniform(50, 70)   for all injury types
```

---

## 12.6 Loan System

### Loan Terms

- Lending team sets wage contribution (0–100% paid by borrowing team)
- Duration: fixed at **1 full season**. No mid-season recall in Phase 1–4.
- Loaned player plays for borrowing team only.

### Development Bonus

- Loaned player gains **+15%** to training improvement rate
- (Match experience benefit — the point of loaning young players)

### Database

```sql
transfers.type = 'loan' AND transfers.loan_return_season = INT
```
