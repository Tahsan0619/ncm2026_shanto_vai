# Section 8: Manager Control Systems — All Features

---

## 8.1 Pre-Match Decisions

| Feature | Detail |
|---|---|
| **Playing XI** | Choose 11. Validated: 1 keeper, 5+ bowlers, max 4 overseas, all fitness > 20. |
| **Batting Order** | Set positions 1–11. Order directly affects phase-specific batting modifiers. |
| **Bowling Rotation** | Pre-assign overs per bowler. Adjustable between overs mid-match. |
| **Fielding Positions** | 3 presets: Attacking (P(4) × 0.90, WP × 1.05) / Standard / Defensive (P(4) × 1.12, WP × 0.95). |
| **Team Tactics** | Aggressive / Balanced / Defensive. Multiplier on `bat_aggression` and WP for whole team. |
| **Impact Player** | Nominate substitution before match. Deploy between overs 7–18. |
| **Captain** | Captain gets +5 `pressure_handling` bonus for match duration. |

---

## 8.2 In-Match Decisions

| Feature | Detail |
|---|---|
| **Change Bowler** | Select next over bowler at any over break. Respects 4-over cap. |
| **Adjust Field** | Switch between Attacking/Standard/Defensive between overs. |
| **Batting Approach** | Instruct partnership to attack or defend. Modifies `bat_aggression` for next over. |
| **DRS Review** | Challenge umpire decision. Two reviews per innings. Correct = review retained. |
| **Impact Player Sub** | One per match, overs 7–18 only. Replacement can bat and bowl. |
| **Pinch Hitter** | Move a lower-order power hitter up the order earlier than planned. |
| **Timeout** | One per innings. AI uses timeout when `required_RR > 12`. |

---

## 8.3 All Other Manager Systems

| System | What Manager Controls |
|---|---|
| **Transfer Market** | Auction bids, direct negotiations, loans, free agent signings, scout report review. |
| **Contracts** | Length (1–3 seasons), base salary, match fees, performance bonuses, release clauses. |
| **Training** | Weekly schedule, individual attribute focus, match preparation, intensity management. |
| **Staff** | Head coach, batting/bowling/fielding coaches, physio, analyst. Staff quality affects training rate. |
| **Morale** | Pre-match team talks, innings-break talks, one-on-one player meetings, praise/criticise. |
| **Press & Media** | Pre/post-match Q&A. Positive/Neutral/Negative tone. Affects morale and board confidence. |
| **Finance** | Budget tracking, sponsorship negotiation, stadium upgrades, academy investment. |
| **Scouting** | Assign scouts to regions, receive reports, manage watch list, discover youth talent. |
| **Youth Academy** | Set investment level 1–5, receive annual intake, promote prospects, sell developed players. |
| **Board** | Meet season targets, request budget increases, manage board confidence 0–100. |
