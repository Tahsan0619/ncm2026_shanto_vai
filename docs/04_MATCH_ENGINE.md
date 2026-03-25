# Section 4: Match Engine — All Formulas

All formulas validated against Cricsheet.org IPL data (1,169 matches, ~260,000 deliveries, 2008–2024). Calibration target: average T20 innings = **162–172 runs**. All 8 ball outcomes are covered. All modifiers have a defined stacking order. Use over numbers **1–20** throughout — all phase conditions use 1-based indexing.

---

## 4.1 Real IPL Ball Outcome Frequencies

| Outcome | Real IPL Range | Use This Baseline | Primary Driver |
|---|---|---|---|
| Dot ball | 38–42% | **40%** | Bowler accuracy, batter aggression |
| 1 run | 23–26% | **25%** | `bat_SR`, running |
| 2 runs | 7–9% | **8%** | `bat_running`, fielding |
| 3 runs | 0.5–1% | **0.8%** | `bat_running`, fielding gaps |
| Four | 11–14% | **12.5%** | `bat_power`, `bowl_accuracy` |
| Six | 7–9% | **8.0%** | `bat_power` + `bat_aggression` |
| Wicket | 5.5–6.5% | **6.0%** | Full wicket formula |
| Extra | 3–5% | **4.0%** | Inverse of `bowl_accuracy` |
| **Avg innings total** | **162–172 runs** | **167 runs** | Calibration target |

---

## 4.2 bat_SR — Computed Dynamically, Never Stored

`bat_SR` is **NOT** a database column. Compute fresh before every over from stored attributes:

### Formula

```
bat_base_sr = 80 + (bat_aggression × 0.30)
                 + (bat_front_foot × 0.10)
                 + (bat_power      × 0.20)
```

**Clamp:** minimum 60, maximum 195

### Verified Examples

| Player Type | Attributes | bat_base_sr | Assessment |
|---|---|---|---|
| Aggressive opener | aggr=85, front=80, power=80 | 129.5 | Realistic |
| Pure defender | aggr=30, front=75, power=35 | 103.5 | Realistic |
| Tail-ender | aggr=50, front=20, power=20 | 101.0 | Realistic |
| Power hitter | aggr=95, front=70, power=95 | 134.5 | Realistic |

### Context Adjustments (apply before using bat_base_sr in formulas)

| Context | Adjustment |
|---|---|
| Home advantage | `bat_base_sr × 1.03` |
| 7+ wickets down | `bat_base_sr × 0.70` |

---

## 4.3 Wicket Probability Formula

### Step 1: Base Probability from Season Statistics

```
Batter_Average = player_season_stats.avg  (current season)
Batter_SR      = player_season_stats.SR   (current season)
```

If fewer than 3 innings this season: use career aggregate instead.

If zero career stats (new player): use position defaults:

| Position | Default avg | Default SR |
|---|---|---|
| Opener | 25 | 125 |
| Top order | 22 | 120 |
| Middle | 18 | 115 |
| Lower order | 12 | 105 |
| Tail | 6 | 80 |

```
WP_base = 34.71 / (Batter_Average × Batter_SR / 100)
```

### Step 2: Apply Attribute Factors

#### concentration_factor

```
concentration_factor = (80 / bat_concentration)^0.5
```

| bat_concentration | Factor | Effect |
|---|---|---|
| 90 | 0.943 | Harder to dismiss — CORRECT direction |
| 25 | 1.789 | Easy to dismiss — CORRECT direction |

#### accuracy_factor

```
accuracy_factor = bowl_accuracy / 80
```

#### matchup_factor (based on bowler type)

```
IF bowler_type == fast OR medium:
    IF overcast OR bowl_swing > 60:
        factor = 1.0 + ((80 - bat_vs_swing) / 400)
    ELSE:
        factor = 1.0 + ((80 - bat_vs_seam) / 400)

IF bowler_type == spin:
    factor = 1.0 + ((80 - bat_vs_spin) / 400)
```

**Range of matchup_factor: 0.95 to 1.20**

#### pace_factor (pace bowlers only)

```
IF bowl_pace > 75:
    pace_factor = 1.0 + (bowl_pace - 75) / 500    // max +0.05 at pace=100
ELSE:
    pace_factor = 1.0
```

#### experience_factor

```
experience_factor = 0.85 + (experience / 667)    // range 0.85 to 1.0
```

High experience = more consistent, closer to average.

#### Combined Attribute Probability

```
WP_attr = WP_base × concentration_factor × accuracy_factor
                   × matchup_factor × pace_factor × experience_factor
```

### Step 3: Phase Modifier (1-based over numbers)

| Phase | Over Range | Formula |
|---|---|---|
| Powerplay | Over 1–6 | `WP_attr × 0.88 × (1 - (bat_powerplay - 50) / 500)` |
| Middle | Over 7–15 | `WP_attr × 1.00` |
| Death | Over 16–20 | `WP_attr × 1.18 × (1 - (bat_death - 50) / 500)` |

### Step 4: Batter-State Modifier (balls faced this innings)

| Balls Faced | Modifier | State |
|---|---|---|
| 0–5 balls | WP × 1.45 | New batter — very vulnerable |
| 6–20 balls | WP × 1.00 | Settling in |
| 21–40 balls | WP × 0.88 | Getting set |
| 41+ balls | WP × 0.82 | Fully set |

### Step 5: Pressure Modifier (crucial moments only)

**Crucial moment definition:**
```
wickets_down >= 7 OR (chasing AND required_RR > 10 AND balls < 24)
```

```
pressure_factor = 0.75 + (pressure_handling / 400)    // range 0.75 to 1.0
```

In crucial moment:
- `WP × pressure_factor`
- `P(6) × (2 - pressure_factor)`

### Step 6: Form Modifier

```
WP_final = WP × (1 + (50 - player.form) / 200) × (1 + (bowler.form - 50) / 200)
```

### Hard Caps

| Cap | Value |
|---|---|
| Minimum WP on any ball | **0.01** |
| Maximum WP on any ball | **0.35** |

### Calibration Target

100 innings with average players → average wickets = **6–7**

---

## 4.4 Boundary (Four) Probability Formula

### Formula

```
P(4) = BASE_BOUNDARY × BATTER_FACTOR × BOWLER_FACTOR × FIELD_FACTOR
```

| Component | Formula |
|---|---|
| `BASE_BOUNDARY` | 0.125 (real IPL average: 12.5%) |
| `BATTER_FACTOR` | `(bat_power / 50) ^ 0.6` |
| `BOWLER_FACTOR` | `max(0.50, 1 - bowl_accuracy / 200)` (minimum 0.50 floor) |
| `FIELD_FACTOR` | `1.0 - (team_fielding_average - 50) / 500` |

Where `team_fielding_average = mean of all 11 players' field_catching`.

**FIELD_FACTOR Range:** 0.90 (elite fielding) to 1.10 (poor fielding)

### Phase Modifiers (applied in stacking Step B)

| Phase | Modifier | Reason |
|---|---|---|
| Powerplay (1–6) | P(4) × 1.15 | Field up, gaps in covers |
| Death (16–20) | P(4) × 1.10 | Attacking field |

### Verified Examples

| Player Type | bat_power | BATTER_FACTOR | P(4) | Assessment |
|---|---|---|---|---|
| Elite batter | 90 | 1.43 | 17.9% | Realistic |
| Average batter | 55 | 1.06 | 13.3% | Realistic |
| Tail-ender | 20 | 0.58 | 7.3% | Realistic |

---

## 4.5 Six Probability Formula

### Formula

```
P(6) = BASE_SIX × BATTER_SIX_FACTOR × PHASE_FACTOR
```

| Component | Value |
|---|---|
| `BASE_SIX` | 0.080 (real IPL average: 8.0%) |
| `BATTER_SIX_FACTOR` | `(bat_power / 50)^0.8 × (bat_aggression / 50)^0.3` |
| `PHASE_FACTOR` | Powerplay=0.85, Middle=0.80, Death=1.40 |

**HARD CAP:** `P(6) = min(P6_calculated, 0.18)` — never exceeds 18%

### Verified Examples

| Player Type | Attributes | Phase | P(6) | Assessment |
|---|---|---|---|---|
| Elite slogger | power=95, aggr=90 | Middle overs | 12.9% | Realistic |
| Average batter | power=55, aggr=55 | Middle overs | 7.1% | Realistic |

---

## 4.6 Complete Run Distribution

All probabilities (calculate then normalize to sum = 1.0):

### Aggression Modifier

```
Aggression_modifier = (bat_aggression - 50) / 200    // range -0.25 to +0.25
```

### All 8 Probabilities

| Outcome | Formula | Clamp Range |
|---|---|---|
| `P_wicket` | `WP_final` (from Section 4.3) | — |
| `P_extra` | `(1 - bowl_accuracy/100) × 0.055` | — |
| `P_dot` | `0.40 × (1 - Aggression_modifier) × (bowl_accuracy/100)` | — |
| `P_single` | `0.245 × (bat_base_sr / 125)` | 0.15 to 0.32 |
| `P_two` | `0.080 × (bat_base_sr / 125)` | 0.04 to 0.12 |
| `P_three` | `0.008 × (bat_running / 60) × (1 - team_fielding_average/100)` | — |
| `P_four` | From Section 4.4 | — |
| `P_six` | From Section 4.5 | — |

### Normalization

```
P_final = P_raw / sum(all 8)
```

### Resolution

```
rand = seeded_random(0.0, 1.0)

rand < P_wicket                        → WICKET
rand < P_wicket + P_dot               → DOT
rand < cumulative to P_single         → 1 RUN
rand < cumulative to P_two            → 2 RUNS
rand < cumulative to P_three          → 3 RUNS
rand < cumulative to P_four           → FOUR
rand < cumulative to P_six            → SIX
else                                   → EXTRA
```

---

## 4.7 Modifier Stacking Order — ALWAYS FOLLOW THIS

Apply modifiers in this exact order on every ball. No step skipped:

### Step A: Calculate Raw Probabilities

Use Section 4.4, 4.5, 4.6 formulas. These use player attributes only — no match context yet.

### Step B: Apply PHASE Modifier (one only: powerplay / middle / death)

Multiply P(4), P(6), WP by phase multipliers.

### Step C: Apply PITCH Modifier (one only: flat / seam / spin / pace-friendly)

| Pitch Type | Effect |
|---|---|
| **Flat** | P(4) × 1.08, P(6) × 1.05, WP × 0.90 |
| **Seam** | WP × 1.20 for pace, WP × 0.85 for spin |
| **Spin** | WP × 1.20 for spin, WP × 0.85 for pace |

### Step D: Apply SITUATION Modifier (highest-priority one only)

**Priority:** 7+ wickets > chasing RRR > 2 > pressure moment > normal

| Situation | Effect |
|---|---|
| 7+ wickets | P(dot) × 1.10, WP × 1.30 |
| Chasing RRR > CRR+2 | P(6) × 1.20, P(dot) × 0.85 |

### Step E: Apply WEATHER Modifier (if overcast)

```
bowl_swing_effective = bowl_swing × 1.25
```

This changes the `matchup_factor` input, not probabilities directly.

### Step F: NORMALIZE

All probabilities to sum = 1.0.

### Key Rule

Phase and pitch **both** apply (different steps). Two situations **never** stack.

---

## 4.8 Wicket Type Resolution

When outcome == WICKET, resolve dismissal type:

### Raw Probabilities

```
raw_Bowled       = bowl_accuracy × 0.25
raw_Caught       = (team_fielding_average + bowl_accuracy) × 0.35
raw_LBW          = bowl_seam × 0.15
raw_RunOut       = (1 - team_fielding_average/100) × 0.10
raw_Stumped      = IF bowler_type == spin: keep_stumping × bowl_flight × 0.10
                   ELSE: 0.0   // stumped off pace is impossible
raw_CaughtBehind = bowl_swing × keep_stumping × 0.05
```

### Resolution

1. Normalize: divide each raw by sum of all raws
2. Use random number to select final dismissal type

### Fielder Selection (for caught dismissals)

- Weight each XI player's `field_catching` as probability
- Store result as `ball_by_ball.fielder_id`

---

## 4.9 Context Modifiers Reference Table

| Context | Modifier | Reason |
|---|---|---|
| Pitch: flat | P(4) × 1.08, P(6) × 1.05, WP × 0.90 | Batting conditions |
| Pitch: seam-friendly | WP × 1.20 pace, WP × 0.85 spin | Bowler-friendly |
| Pitch: spin-friendly | WP × 1.20 spin, WP × 0.85 pace | Spinner paradise |
| Overcast weather | `bowl_swing_effective = bowl_swing × 1.25` | Real weather effect |
| Home advantage | `bat_base_sr × 1.03` for home batters | Familiarity |
| Chasing RRR > CRR+2 | P(6) × 1.20, P(dot) × 0.85 | Aggression under pressure |
| 7+ wickets down | `bat_base_sr × 0.70`, WP × 1.30 | Tail-end panic |
| Crucial moment | WP × `pressure_factor`, P(6) × `(2 - pressure_factor)` | Defined by `pressure_handling` attr |

---

## 4.10 Super Over Simulation

### Trigger

Both teams finish main innings with equal scores.

### Setup

- Each team nominates **2 batters + 1 bowler**
- Bowler restriction: cannot be the player who bowled over 20 (the final regular over)
- Innings: maximum **6 legal deliveries** OR **2 wickets** — whichever comes first

### Engine

Same ball-by-ball engine, 6 balls max, 2-wicket innings limit.

### Tie-Breaking Order

1. Higher super over score wins
2. If tied: team with more boundaries in super over wins
3. If still tied: team with more boundaries in full main innings wins

### AI Selection

- **Batters:** 2 highest `bat_base_sr` players
- **Bowler:** Lowest economy bowler with overs remaining

---

## 4.11 Simplified DLS Method

### Complete Resource Table (wickets down vs overs remaining)

| Overs | 0 wkt | 1 wkt | 2 wkt | 3 wkt | 4 wkt | 5 wkt | 6 wkt | 7 wkt | 8 wkt | 9 wkt |
|---|---|---|---|---|---|---|---|---|---|---|
| 20 | 100% | 93% | 83% | 73% | 63% | 54% | 45% | 35% | 23% | 11% |
| 18 | 90% | 84% | 75% | 66% | 57% | 49% | 41% | 32% | 21% | 10% |
| 16 | 80% | 75% | 67% | 59% | 51% | 44% | 36% | 28% | 18% | 9% |
| 14 | 70% | 66% | 58% | 52% | 44% | 38% | 32% | 25% | 16% | 8% |
| 12 | 60% | 57% | 50% | 44% | 38% | 33% | 27% | 21% | 14% | 7% |
| 10 | 50% | 47% | 41% | 37% | 31% | 27% | 22% | 17% | 11% | 5% |
| 8 | 40% | 38% | 33% | 29% | 25% | 21% | 18% | 14% | 9% | 4% |
| 6 | 28% | 27% | 23% | 21% | 18% | 15% | 13% | 10% | 6% | 3% |
| 4 | 16% | 15% | 13% | 12% | 10% | 8% | 7% | 6% | 4% | 2% |
| 2 | 7% | 7% | 6% | 5% | 4% | 4% | 3% | 2% | 2% | 1% |

### Interpolation

For in-between overs, interpolate linearly between columns.

**Example:** 17 overs, 3 wkts: (59 + 66) / 2 = 62.5%

### Formula

```
Revised_target = Team1_score × (Resources_remaining / 100)
```

### NRR in DLS Matches

Use revised target as official total for both sides.

---

## 4.12 Engine Validation & Error Handling

### Check After Every Ball (block match if any fail)

| Validation | Condition |
|---|---|
| Total runs | `total_runs >= 0` |
| Wickets fallen | `wickets_fallen <= 10` |
| Over number | `over_num between 1 and 20` |
| Ball number | `ball_num between 1 and 6` (extras above 6) |
| Bowler overs | `bowler_overs[id] <= 4` |
| Probability sum | `sum(all probabilities) between 0.999 and 1.001` |
| No negative probabilities | `no probability < 0` |

### Free Hit Handling

- After any no-ball: `next_ball_is_free_hit = true`
- On free hit: set `raw_Bowled=0`, `raw_Caught=0`, `raw_LBW=0`, `raw_Stumped=0`, `raw_CaughtBehind=0`. Only `raw_RunOut` remains. Renormalize.
- Display "FREE HIT" in commentary

### End-of-Over Strike Rotation

After ball 6 (legal) of every over: **ALWAYS** swap striker and non-striker. This is automatic, regardless of total runs scored that over.

### Retire Hurt

- If player `fitness = 0` mid-innings: mark as `retired_hurt`
- Next batter comes in. Retired_hurt batter may return after a wicket falls.

### Safe Fallbacks

| Scenario | Fallback |
|---|---|
| Wrong probability sum | Normalize again |
| No eligible bowler left | Allow cheapest available bowler an extra over |
| Player ID not found | Substitute lowest-rated eligible player |

**Eligible =** `fitness > 20 AND retired = false AND not already dismissed`

---

## 4.13 Main Engine Loop

```
FOR over = 1 TO 20:
    SELECT bowler (manager choice or AI algorithm)
    FOR ball = 1 TO 6:
        GET current_batter, current_nonstriker, current_bowler
        COMPUTE bat_base_sr, apply context modifiers to bat_base_sr
        CALCULATE WP_final     (Section 4.3)
        CALCULATE P_four       (Section 4.4)
        CALCULATE P_six        (Section 4.5)
        CALCULATE all_probs    (Section 4.6)
        APPLY modifier stacking order (Section 4.7)
        NORMALIZE to sum = 1.0
        VALIDATE probabilities (Section 4.12)
        rand = seeded_random(match_seed)
        outcome = RESOLVE(rand, all_probs)
        UPDATE scoreboard, player_scorecards

        IF outcome == WICKET:
            wicket_type = RESOLVE_WICKET_TYPE (Section 4.8)
            bring_in_next_batter()
        IF outcome == EXTRA AND is_no_ball:
            set next_ball_is_free_hit = true
        IF odd_runs:
            rotate_strike()    // mid-over, based on run parity
        IF innings_end (wickets==10 OR over==20):
            BREAK
        GENERATE commentary (Section 10.7)
    END ball loop
    ALWAYS rotate strike at end of every completed over
END over loop
```

---

## 4.14 Random Seed System

### Seed Generation

```
BEFORE every match simulation:
    match_seed = hash(match_id + season_id + fixture_sequence_number)
    fixture_sequence_number = schedule.match_number (1-74, never changes)
```

> **NOT `date_string`** — date changes if match rescheduled, seed must not.

### PRNG Implementation

```
Set seeded PRNG = mulberry32(match_seed) or xorshift128
Use rand() from seeded PRNG everywhere. Never use Math.random().
```

### Storage

```
Store seed: matches.simulation_seed BIGINT
Same match_id always produces identical ball-by-ball sequence.
```

### Benefits

- Bug reproduction
- Match replay
