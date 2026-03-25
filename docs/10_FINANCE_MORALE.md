# Section 10: Finance, Sponsorship, Morale & Board

---

## 10.1 Revenue Calculation

### Match-Day Revenue (home matches only)

```
attendance_rate = 0.50 + (team_reputation / 200) + league_position_bonus
```

#### League Position Bonus

| Position | Bonus |
|---|---|
| 1st | 0.15 |
| 2nd | 0.12 |
| 3rd | 0.09 |
| 4th | 0.06 |
| Else | 0 |

```
match_day_revenue = stadium_capacity × avg_ticket_price × attendance_rate
```

### Ticket Prices (initial values by city tier)

| City Tier | Price per Seat |
|---|---|
| Mumbai / Delhi / Bangalore | 1,200 virtual credits |
| Chennai / Kolkata / Hyderabad | 900 credits |
| Smaller cities | 650 credits |

### Expenses (deducted weekly)

```
wages   = total_active_contract_salaries / 52   per week
staff   = total_staff_wages / 52                per week
academy = academy_level × 10L / 52              per week
```

---

## 10.2 Sponsorship System

### Generation (at season start)

- 2–4 sponsor offers per team
- Offer value = `team_reputation × random(40000, 60000)`

### Sponsor Types

| Type | Value Multiplier |
|---|---|
| Kit Sponsor | ×2.0 |
| Ground Sponsor | ×1.3 |
| Broadcast Sponsor | ×1.0 |

### Manager Decision

| Action | Outcome |
|---|---|
| Accept immediately | Guaranteed offer value |
| Wait 1 week | New offers may arrive, better or worse |
| Offers expire | After 4 weeks. If none accepted: 0 sponsorship income |

### Performance Clause (some sponsors)

Base + 15% if team reaches playoffs.

### Renewal

- Sponsor renews at **+5–10%** if team finished top 4
- Otherwise decreases

---

## 10.3 Stadium Upgrade System

### Upgrade Types

| Upgrade | Effect | Cost | Duration |
|---|---|---|---|
| Expand seating | `capacity += 5000` | 50 Cr | 1 season |
| Premium hospitality | `avg_ticket_price += 10%` | 20 Cr | Half-season |
| Practice facilities | `coach_quality modifier += 0.1` | 30 Cr | Immediate |
| LED lighting | Can host day-night | 15 Cr | 1 season |
| Youth academy wing | `academy_level += 1` free | 40 Cr | Immediate |

### Approval

Board must approve if cost > 20% of available budget.

### Timing

Upgrade begins next season. Completes after stated duration.

### Revenue Impact

```
upgrade_bonus = upgrade_level × 0.05 × base_gate_revenue
```

---

## 10.4 Board Confidence System

### Starting Confidence: 60/100

### Increases

| Event | Change |
|---|---|
| Win a match | +2 |
| Win crucial match | +5 |
| Beat top team | +4 |
| Reach playoffs | +8 |
| Win tournament | +20 |
| Sign star player | +3 |
| Develop youth | +2 |
| Beat season target | +10 |

### Decreases

| Event | Change |
|---|---|
| Lose a match | −1 |
| Lose 3 in a row | −5 |
| Lose to bottom team | −4 |
| Miss playoffs | −15 |
| Miss season target | −20 |
| Transfer request | −2 |
| Go over budget | −8 |

### Consequences

| Confidence Range | Status |
|---|---|
| 60–100 | Board happy. Job secure. |
| 40–59 | Board issues warning. |
| 20–39 | Vote of confidence — public pressure. |
| 0–19 | **SACKED.** Game over for this save. |

### Prestige Rewards (confidence > 80)

- Win tournament: board offers **15 crore** budget bonus
- 100/100 for 2 seasons: board increases salary cap by **10%**

### Season Targets (set by board based on squad_CA average)

| Squad CA | Target |
|---|---|
| < 55 (poor) | Avoid bottom 3 |
| 55–65 (mid) | Reach playoffs |
| 65–75 (strong) | Win tournament |
| > 75 (elite) | Win tournament again |

---

## 10.5 Individual Player Morale

### Starting Morale: 65 for all players (same as form initial value)

`players.morale` is the single source of truth. Section 10.5 modifies it directly.

### Increases

| Event | Change |
|---|---|
| Win match | +3 |
| Score 50+ | +5 |
| Take 3+ wickets | +5 |
| Player of match | +8 |
| Contract offered | +8 |
| Praised publicly | +5 |
| Win tournament | +20 |

### Decreases

| Event | Change |
|---|---|
| Benched 1 match | −4 |
| Benched 3+ consecutive | −10 extra (max −25 total per event) |
| Lose match | −1 |
| Transfer refused | −12 |
| Criticised publicly | −6 |

### Morale Effect on Attributes

| Morale Range | All Attributes Modifier |
|---|---|
| 80–100 | × 1.08 (8% bonus) |
| 60–79 | × 1.00 (neutral) |
| 40–59 | × 0.94 (6% penalty) |
| 0–39 | × 0.85 (15% penalty) |

### Team Morale

```
team_morale = average of all 11 playing XI morale values
```

### Combined Modifier

```
combined_modifier = (individual_modifier × 0.7) + (team_modifier × 0.3)
```

Apply `combined_modifier` to all effective attribute calculations.

---

## 10.6 Press Conference System

### Triggers

Required **before each home match** and **after each match**.

### Question Pool

20 pre-written questions across topics:
- Selection decisions
- Upcoming opponent
- Recent poor form
- Injury news
- Transfer rumours
- Contract negotiations
- Season expectations
- Team morale

### Per Conference

2–3 questions drawn from pool. Each answer has **3 tones:** Positive / Neutral / Negative.

### Consequence Examples

| Response | Effect |
|---|---|
| "Positive about player X" | Player X morale +5, board confidence +1 |
| "Critical of performance" | Team morale −3, focus effect (WP × 0.97 next match) |
| "Confident about season" | Board confidence +2 |
| "Dismiss opponent" | Opponent player morale +3 (they're motivated) |

### Database

```sql
press_questions table (
    id,
    question_text,
    topic,
    tone_positive_effect,
    tone_neutral_effect,
    tone_negative_effect
)
-- 20 rows
```

---

## 10.7 Commentary Template Engine

### Structure

8 outcome types × 5+ templates = **40+ base templates**

### Variables

```
{batter}, {bowler}, {runs_this_over}, {team_total}, {wickets},
{over_num}, {balls_remaining}, {team_name}
```

### DOT Templates (pick random from 5)

1. `"Good length from {bowler}. {batter} defends solidly."`
2. `"{batter} beaten outside off stump. Dot ball."`
3. `"Tight line from {bowler}, pushed to mid-on. No run."`
4. `"{batter} plays and misses at a delivery from {bowler}."`
5. `"Well bowled by {bowler}. {batter} cramped for room."`

### 1 RUN Templates (pick from 4)

1. `"{batter} works it through mid-wicket. They cross for one."`
2. `"Driven to cover, sharp single taken."`
3. `"Flicked off the pads, one run."`
4. `"{batter} pushes into the gap, quick single."`

### FOUR Templates (pick from 4)

1. `"FOUR! {batter} drives through the covers beautifully!"`
2. `"FOUR! Pulled powerfully through mid-wicket!"`
3. `"FOUR! Swept hard, beats the fielder!"`
4. `"FOUR! Edged and it races to the third man boundary!"`

### SIX Templates (pick from 4)

1. `"SIX! {batter} launches {bowler} over long-on!"`
2. `"SIX! Down the ground, enormous hit!"`
3. `"SIX! {batter} goes over the top! {team_total} now!"`
4. `"SIX! Picked up from off-stump and cleared mid-wicket!"`

### WICKET Templates (by type)

| Wicket Type | Template |
|---|---|
| BOWLED | `"{batter} is BOWLED! {bowler} finds the gap!"` |
| CAUGHT | `"{batter} is CAUGHT! Goes aerial and taken!"` |
| LBW | `"{batter} is LBW! Struck on pad, finger up!"` |
| RUN OUT | `"RUN OUT! Direct hit! {batter} short of crease!"` |
| STUMPED | `"{batter} STUMPED! Down the pitch and bails off!"` |

### Milestone Templates

1. `"{batter} reaches 50! Half-century off {balls_faced} balls!"`
2. `"{batter} brings up a brilliant CENTURY!"`
3. `"{bowler} has taken a FIVE-WICKET HAUL!"`
4. `"{team_name} need {runs_needed} off {balls_remaining} balls!"`

### Database Storage

```sql
commentary_templates table (
    id,
    outcome_type,
    wicket_type,
    template_text,
    is_milestone
)
```

### Runtime

```
SELECT random template WHERE outcome_type = X
then str.replace() each variable
```
