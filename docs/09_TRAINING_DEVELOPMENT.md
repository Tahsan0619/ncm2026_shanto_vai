# Section 9: Training, Development & Youth Academy

---

## 9.1 Training Improvement Formula

Runs **once per in-game week per player:**

```
improvement = base_rate × coach_quality × personality_factor × age_factor × session_type
```

### Component Definitions

| Component | Formula | Range |
|---|---|---|
| `base_rate` | 0.15 (attribute points per week — conservative, realistic rate) | Fixed |
| `coach_quality` | `coaching_staff.technical_coaching / 60` | 0.3 to 1.8 |
| `personality_factor` | `player.personality / 60` | 0.5 to 1.6 |
| `age_factor` | See table below | — |
| `session_type` | See table below | — |

### Age Factor

| Age Range | Factor |
|---|---|
| Under 21 | 1.5× |
| 21–25 | 1.2× |
| 26–30 | 0.9× |
| 31+ | 0.5× |

### Session Type

| Type | Factor |
|---|---|
| `individual_focus` | 1.5× |
| `team_training` | 1.0× |
| `rest` | 0.0× |

### Off-Season Bonus

If no match this week, add 0.30 to `base_rate` (0.15 → 0.45).

### Worked Example

```
Age 20, personality=75, focus, coach_rating=70, bat_power=58:

improvement = 0.15 × (70/60) × (75/60) × 1.5 × 1.5 = 0.55 pts/week

After 20-week off-season: bat_power 58 → 69   [realistic]
Takes 3–5 seasons of dedicated training to reach 90 from 60.
```

---

## 9.2 Training Ceiling — Two-Level Cap

### Level 1: Individual Attribute Hard Cap

```
Individual attribute hard cap = 99 (never exceed)
```

### Level 2: Overall CA Soft Cap

```
overall_CA soft cap = player.potential_ability
overall_CA = average of all 42 attributes (simple mean)
```

### Before Applying Improvement

```
IF overall_CA >= player.potential_ability:
    NO improvement, any attribute

IF target_attribute >= 95:
    improvement × 0.10   (diminishing returns near cap)

ELSE:
    apply normally
```

---

## 9.3 Weekly Training Rules

### Weekly Schedule (manager sets this)

| Day | Activity |
|---|---|
| Monday | `team_training` (all players) |
| Tuesday–Thursday | `individual_focus` OR `rest` (manager assigns per player) |
| Friday | `match_preparation` (set piece focus before upcoming match) |

### Constraints

- MAX individual sessions per player per week: **1**
- Cannot focus on two attributes simultaneously

### Overtraining Injury Risk

| Intensity | Risk |
|---|---|
| Normal (1–2 sessions/week) | Zero injury risk from training |
| High (3+ sessions/week) | `injury_risk_cumulative += 2%` per week |

### Risk Reset Conditions

`injury_risk_cumulative` resets to 0 on:

1. Rest week taken (intensity = 0)
2. Player gets injured (risk consumed)
3. Season ends (full off-season reset)

---

## 9.4 Mentoring System

- Manager assigns **1 mentor per junior player** (age < 24)
- Mentor requirements: `age >= 30 AND experience >= 70 AND same role`

### Weekly Effect

```
junior.personality    += 0.2
junior.determination  += 0.2
```

### Duration

1 full season. Visible in player profile.

### Database

```sql
ADD to players table: mentor_id UUID REFERENCES players(player_id) DEFAULT NULL
```

---

## 9.5 Youth Academy Intake

Runs **once per season** (after Final, before next auction).

### Players Generated

```
players_generated = 3 + (academy_investment_level × 2)
```

### Quality by Investment Level

| Level | Cost per Season | Average | Good | Very Good | Elite |
|---|---|---|---|---|---|
| 1 | 50L | 60% | 35% | 5% | 0% |
| 2 | 1 Cr | 50% | 38% | 12% | 0% |
| 3 | 1.5 Cr | 40% | 40% | 18% | 2% |
| 4 | 3 Cr | 30% | 40% | 24% | 6% |
| 5 | 5 Cr | 20% | 40% | 30% | 10% |

### Youth Player Properties

- All youth players: age **16–19**
- `PA = current_CA + random_uniform(15, 45)`

### Review Process

1. After generation: send **"Youth Intake Available"** notification
2. Manager sees each youth player: name, age, role, PA range estimate
3. Manager decides: **promote to senior squad** OR **keep in academy** OR **release**
4. Released youth enter free agent pool immediately
