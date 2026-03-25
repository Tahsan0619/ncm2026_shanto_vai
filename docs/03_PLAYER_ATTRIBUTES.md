# Section 3: Player Attributes — Complete System

Every player has exactly **42 numerical attributes** from 1 to 100. Every attribute listed here has a direct connection to a specific formula in Section 4. No attribute is stored without being used.

---

## 3.1 Batting Attributes (11)

| Attribute | Engine Connection |
|---|---|
| `bat_front_foot` | Drives, flicks, sweeps. Effectiveness against pace on good length. Used in `bat_SR` computation and `matchup_factor`. |
| `bat_back_foot` | Pulls, cuts, hooks. Short-pitched bowling. Used in `bat_SR` computation. |
| `bat_aggression` | Risk-taking. Drives `bat_SR` computation and the `Aggression_modifier` in run distribution. Higher = faster scoring, higher wicket risk. |
| `bat_vs_swing` | Resistance to in-swing and out-swing. Feeds `matchup_factor` when bowler has `bowl_swing > 60`. |
| `bat_vs_seam` | Resistance to lateral seam movement. Feeds `matchup_factor` on seam-friendly pitches. |
| `bat_vs_spin` | Ability to read spin. Feeds `matchup_factor` when bowler type is spin. |
| `bat_power` | Maximum hitting ability. Primary driver of P(4) boundary formula. |
| `bat_concentration` | Ability to build long innings. Feeds `concentration_factor` — high value REDUCES wicket probability. |
| `bat_death` | Overs 16–20 effectiveness. Modifies phase wicket probability in death overs. |
| `bat_powerplay` | Overs 1–6 effectiveness. Modifies phase wicket probability in powerplay. |
| `bat_running` | Running between wickets. Feeds P(3) formula. Higher = more 3-run opportunities taken. |

---

## 3.2 Fast Bowling Attributes (10)

| Attribute | Engine Connection |
|---|---|
| `bowl_pace` | Raw speed. Feeds `pace_factor` when pace > 75: increases wicket probability. |
| `bowl_accuracy` | Line and length. Drives P(dot), P(extra), `BOWLER_FACTOR` in boundary formula, `accuracy_factor` in wicket formula. |
| `bowl_swing` | In-swing/out-swing. Feeds `matchup_factor`. Active in overcast weather (×1.25). |
| `bowl_seam` | Seam off pitch. Feeds `matchup_factor` on seam pitches. Feeds `raw_LBW` in wicket type. |
| `bowl_slower_ball` | Change of pace. Surprise modifier in middle and death overs. Reduces set-batter modifier. |
| `bowl_bouncer` | Short-pitched delivery. Used in wicket type resolution for top-edge hook catches. |
| `bowl_yorker` | Death over specialist delivery. Combined with `bowl_death` for overs 16–20 effectiveness. |
| `bowl_death` | Overall overs 16–20 multiplier. Applied on top of all pace bowler probabilities in death phase. |
| `bowl_new_ball` | Overs 1–6 with new ball. Applied in powerplay alongside `bowl_swing` for effective opening attack. |
| `bowl_variation` | General deception. Reduces set-batter modifier in middle overs (balls faced 21–40). |

---

## 3.3 Spin Bowling Attributes (8)

| Attribute | Engine Connection |
|---|---|
| `bowl_off_spin` | Standard off-break quality. Primary wicket probability driver for off-spinners. |
| `bowl_leg_spin` | Leg-break quality. Higher wicket probability than off-spin, lower accuracy. |
| `bowl_googly` | Disguised opposite-spin. Applied as surprise modifier to increase wicket probability. |
| `bowl_doosra` | Off-spinner's reverse delivery. Same surprise modifier effect as googly. |
| `bowl_arm_ball` | Non-turning delivery — skids on. Increases `raw_LBW` probability for spinners. |
| `bowl_flight` | Arc and drift. Reduces P(4) and P(6) against spinners. Required for stumping calculation. |
| `bowl_spin_accuracy` | Line and length for spinners. Reduces wides and boundary concession rate. |
| `bowl_middle_overs` | Overs 7–15 effectiveness multiplier. The spinner's prime zone. |

---

## 3.4 Fielding & Keeping Attributes (6)

| Attribute | Engine Connection |
|---|---|
| `field_catching` | Catch probability. Weighting for fielder selection when `wicket_type = CAUGHT`. |
| `field_slip_catching` | Specialist cordon catching. Weighting for slip/gully catches specifically. |
| `field_ground` | Boundary saving and run-out prevention. Feeds `field_factor` in P(4) formula. |
| `field_throwing` | Direct-hit run-out accuracy. Feeds `raw_RunOut` in wicket type resolution. |
| `keep_stumping` | Keeper only. Speed off byes and stumping — feeds `raw_Stumped` (spin only). |
| `field_agility` | Coverage range. Contributes to `team_fielding_average` which feeds `field_factor`. |

---

## 3.5 General / Mental Attributes (7)

| Attribute | Engine Role |
|---|---|
| `experience` | Feeds `experience_factor`: reduces performance variance. Gains +1/season until age 38. |
| `form` | Dynamic 0–100. Initial value = 65. Recalculated after every match. Modifies all attribute values ±8%. |
| `fitness` | 0–100. Initial value = 90. Decreases per match. Below 40: injury risk. Below 20: cannot play. |
| `pressure_handling` | Feeds `pressure_factor` in crucial moments (7+ wickets down, last-over chases). |
| `morale` | Individual 0–100. Initial value = 65. `players.morale` is the single source of truth — no separate table. |
| `personality` | Feeds `personality_factor` in training formula. Higher = faster attribute development. |
| `determination` | Feeds training rate for older players. Continues developing beyond typical age ceiling. |

---

## 3.6 Hidden Attributes (never shown to player)

| Hidden Attribute | Purpose |
|---|---|
| `potential_ability` (PA) | Hidden ceiling for `overall_CA`. Set once at creation and **NEVER changes**. Scouts estimate it as a range only. |
| `peak_ca` | Highest `overall_CA` this player ever reached. Used in retirement trigger and age-decline calculation. |

---

## 3.7 Player Generation — Correlated Algorithm

### Step 1: Assign Primary Role

```
PRIMARY ROLE: batsman | bowler | allrounder | keeper
```

### Step 2: Assign Tier

| Tier | Probability | Mean | Std Dev |
|---|---|---|---|
| Average | 50% | 58 | 8 |
| Good | 30% | 72 | 6 |
| Very Good | 15% | 82 | 5 |
| Elite | 5% | 91 | 4 |

### Step 3: Generate Primary Attributes from Tier (role-specific)

| Role | Primary Attributes |
|---|---|
| **Batsman** | `bat_front_foot`, `bat_back_foot`, `bat_aggression`, `bat_power` |
| **Bowler** | `bowl_accuracy`, `bowl_pace` OR `bowl_spin`, `bowl_death` |
| **Keeper** | `keep_stumping`, `bat_aggression`, `bat_power` (batting as top-order) |

Clamp all to range **20–99**.

### Step 4: Generate Secondary Attributes (correlated from primary)

```
secondary = primary_average × random_uniform(0.65, 0.95)
```

### Step 5: Generate Opposing Role Attributes (always low)

| Role | Opposing Attribute Range |
|---|---|
| Batsman bowling | `random_uniform(10, 35)` |
| Bowler batting | `random_uniform(15, 45)` |
| Keeper bowling | `random_uniform(10, 25)` |

### Step 6: Set Potential Ability (hidden, fixed at creation, never changes)

| Age Group | PA Formula |
|---|---|
| Under 21 | `PA = current_CA + random_uniform(20, 45)` |
| 21–25 | `PA = current_CA + random_uniform(5, 20)` |
| 26+ | `PA = current_CA + random_uniform(0, 8)` (little room left) |

### Step 7: Set Initial Mental Attributes

| Attribute | Initial Value |
|---|---|
| `experience` | 10 |
| `form` | 65 |
| `fitness` | 90 |
| `morale` | 65 |
| `pressure_handling` | `random(35, 65)` |
| `personality` | `random(30, 80)` |
| `determination` | `random(30, 80)` |

### All-Rounder Combined Rating

```
bat_CA      = average of all 11 batting attributes
bowl_CA     = average of best bowling group (fast vs spin, whichever is higher)
combined_CA = (bat_CA × 0.55) + (bowl_CA × 0.45)   // batting weighted more
```

---

## 3.8 Age Performance Curve & Retirement

### Attribute Decline (run at each season end)

#### Physical Attributes
`bowl_pace`, `field_agility`, `field_ground`, `fitness`, `bat_running`

- **Age 30+:** decline −1 to −3 points per season
- **`bowl_pace` specifically:** −2 to −4 per season after 30

#### Technical Attributes
`bat_front_foot`, `bat_back_foot`, `bowl_accuracy`, `bowl_off_spin`, `bowl_leg_spin`

- **Age 34+:** decline −0.5 to −1.5 points per season

#### Mental Attributes
`experience`, `pressure_handling`

- **Never decline.** Gain +1 per season until age 38, then static.

### Retirement Rules

```
overall_CA = average of all 42 attributes

IF age >= 36 AND overall_CA < (peak_ca × 0.55): retire_flag = true
IF age >= 40: force retire — no exceptions
```

AI teams release players before forced retirement automatically.
