# Section 6: IPL System Design — Full Rules & Schedule

---

## 6.1 League Format

| Parameter | Value |
|---|---|
| Total franchise teams | 10 |
| League matches per team | 14 (partial round-robin: 7 home + 7 away) |
| Total league matches | 70 |
| Playoff qualification | Top 4 by points |
| Playoff format | Page System: Q1, Eliminator, Q2, Final |
| Calibration target | Average innings score 167 runs |

---

## 6.2 Schedule Generation Algorithm

10 teams. 14 matches each. 70 total league fixtures. 2+ day rest between matches.

### Generation Steps

1. Create 9 rounds. Fix team 1. Rotate teams 2–10.
   - Round 1: 1v2, 3v10, 4v9, 5v8, 6v7 (5 matches)
   - Round 2: 1v3, 2v4, 5v10, 6v9, 7v8 (5 matches)
   - Continue rotating — 9 rounds × 5 = 45 fixtures. Each team plays 9 others once.
2. Run 9 more rounds with home/away reversed = 90 total.
3. Select 70 by removing 20 low-priority fixtures (2 per team pair).
4. **Result:** Each team plays 14 fixtures (7 home, 7 away). Confirmed.

### Rest Constraint

- No team plays twice in the same in-game day
- Prefer 2+ day gap per team
- Maximum 3 concurrent matches per day
- Season runs over ~56 in-game days
- Multiple matches per day are normal

---

## 6.3 Points System & NRR

### Points

| Result | Points |
|---|---|
| Win | 2 |
| Loss | 0 |
| Tie | 1 each |
| No Result | 1 each |

### Tiebreaker (teams equal on points)

1. **NRR** (Net Run Rate)
2. Head-to-head
3. Total wins
4. Coin toss

### NRR Formula

```
NRR = (Total Runs Scored / Overs Faced) − (Total Runs Conceded / Overs Bowled)
```

### NRR Edge Cases

| Scenario | Treatment |
|---|---|
| Bowled out in < 20 overs | Use **ACTUAL** overs bowled (penalises cheap dismissals) |
| Won chase with balls remaining | Use **ACTUAL** overs faced (rewards efficiency) |
| No Result / abandoned | **EXCLUDE** from NRR entirely |
| DLS match | Use revised target as official total for both sides |

### Standings Table Columns

`P, W, L, T (ties), NR, pts, NRR`

T (ties) tracked separately from NR even though both give 1 point.

---

## 6.4 Playoff Structure — Page System

| Match | Format |
|---|---|
| **Qualifier 1** | Rank 1 vs Rank 2. Winner goes **DIRECTLY** to the Final. |
| **Eliminator** | Rank 3 vs Rank 4. Loser eliminated. No second chance. |
| **Qualifier 2** | Q1 loser vs Eliminator winner. Winner advances to Final. |
| **Final** | Q1 winner vs Q2 winner. Champion crowned. |

---

## 6.5 Playing Rules — All Implemented in Engine

| Rule | Implementation Requirement |
|---|---|
| **Overs per innings** | 20. Maximum 120 legal deliveries. |
| **Bowler maximum** | Each bowler maximum 4 overs. Cannot bowl a 5th. |
| **Bowling constraint** | Minimum 5 bowlers in XI to cover 20 overs (5×4=20). |
| **Powerplay fielding (overs 1–6)** | Maximum 2 fielders outside 30-yard circle. |
| **Normal fielding (overs 7–20)** | Maximum 5 fielders outside 30-yard circle. |
| **Bouncer rule (IPL 2024+)** | Max 2 bouncers per over. Third bouncer = no-ball + free hit. |
| **No-ball free hit** | Next delivery after any no-ball: batter cannot be dismissed except run-out. |
| **Super Over** | Tied match: each team bats 1 over, 2-wicket innings. See Section 4.10. |
| **DLS Method** | Rain interrupts: revised target from Section 4.11 table. |
| **Impact Player** | Each team can substitute 1 player from over 7 onwards. Available at any over break between overs 7 and 18. |
| **Toss** | 50/50 coin flip. Winner chooses bat or bowl first. |
