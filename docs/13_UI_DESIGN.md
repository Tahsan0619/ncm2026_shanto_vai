# Section 13: User Interface — Screen Design Guide

---

## 13.1 Onboarding (First-Time User Experience)

### Screen 1 — Welcome

- Enter manager name
- Choose difficulty
- Choose season length (7 or 14 matches/team)

### Screen 2 — Team Selection

- Show all 10 teams: name, city, reputation stars, budget, `ai_style`
- Brief description of each team's strengths and weaknesses

### Screen 3 — Tutorial Match

- Simulate one match with tooltips on every key screen
- **Cannot be bypassed on first launch.** Can be skipped on repeat runs.
- If player loses: show 3 tips based on what went wrong
- Tutorial always advances to "Season Begins" regardless of result

### Screen 4 — Season Begins

- Show season calendar
- Show board's season target
- Go to Auction or begin season

---

## 13.2 All Screens — 5-Element Specification

Every screen is specified with: **Primary purpose**, **Data shown**, **Links/actions**, **Empty state**, and **Access point**.

| Screen | 5-Element Spec | When Accessed |
|---|---|---|
| **Home / Dashboard** | Primary: check next fixture and league position. Data: next match, standing, inbox count, budget. Links: all major screens. Empty: no data yet — show tutorial prompt. | Every session |
| **Inbox** | Primary: read and act on notifications. Data: notifications sorted urgent > normal > info, read/unread. Tap navigates to `reference_id` screen. | Daily |
| **Squad Screen** | Primary: select XI and review player states. Data: role, 3 key attributes, form bar (last 5 matches as colour dots), fitness bar, contract expiry. Confirms: 1 keeper, 5+ bowlers. | Pre-match |
| **Match Tactics** | Primary: set batting order (drag-drop), bowling plan grid, field selector, tactics toggle. Field selector: 3 presets shown as top-down dot diagram. | Pre-match |
| **Live Match** | Primary: watch ball-by-ball or over summaries. Data: mini scorecard between balls (total, wkts, overs, batter runs-balls, bowler W-R-O, last ball tag). Commentary scrolls upward. | During match |
| **Post-Match Report** | Primary: review performance. Data: full scorecard, bowling figures, player ratings 1–10, partnership table. | After match |
| **Transfer Market** | Primary: find and sign players. Filters: role, nationality, age range, availability, price range. Sort: overall CA / age / value / form. | Transfer window |
| **Auction Room** | Primary: bid on players. Visible: current player, current bid, bidding team, your budget. All 10 team budgets shown as bar chart. Bidding timer shown. | Auction event |
| **Training Screen** | Primary: set weekly schedule and individual focus. Data: weekly grid, individual focus assignments, fitness log. One focus per player per week. | Weekly |
| **League Table** | Primary: monitor standings. Data: P, W, L, T, NR, pts, NRR, last 5 form dots. Next opponents shown. | Always accessible |
| **Player Profile** | Primary: review player in detail. Data: attribute radar chart, career stats, form history (last 5 `player_match_stats` ratings), contract details, injury log. | On player tap |
| **Finance Screen** | Primary: monitor financial health. Data: budget, weekly wage burn, revenue breakdown, sponsorship status, board confidence meter. | Weekly |
| **Staff Screen** | Primary: manage coaching team. Data: all staff, their 5 skill dimensions, `overall_rating`, wage, hire/fire buttons. | When needed |
| **Press Conference** | Primary: manage relationships. Data: 2–3 questions from pool, 3 tone buttons per question, morale/confidence impact preview. | Pre/post match |
| **Scouting Screen** | Primary: discover players. Data: scout assignment map, incoming report list, watch list, youth discovery notifications. | Weekly |
| **Settings** | Primary: configure preferences. Data: simulation speed, notification level, auto-simulate toggle, sound, tutorial hints. Accessible from home dashboard gear icon. | On demand |

---

## 13.3 Confirmation Screens — All Destructive Actions

| Action | Confirmation Message |
|---|---|
| Release player | "Are you sure you want to release [name]? This cannot be undone." |
| Accept contract | "Confirm signing [name] for [salary] per season?" |
| Transfer bid | "Confirm selling [name] for [fee]?" |

### Confirmation UX Rules

- All confirmations: **Confirm** (primary action) / **Cancel** (secondary action)
- **No destructive action executes without a two-step confirm**
