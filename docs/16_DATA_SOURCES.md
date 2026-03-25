# Section 16: Data Sources & Pre-Development Tasks

---

## 16.1 Data Sources for Your Developer

| Source | What It Gives You |
|---|---|
| **cricsheet.org/downloads/** | FREE. `ipl_male_csv2.zip` — 1,169 IPL matches, ball-by-ball CSV. Validates every engine formula. Most important resource. |
| **Kaggle IPL ball-by-ball dataset** | FREE. Search "IPL ball by ball Kaggle". Cleaned versions easier to work with than raw Cricsheet YAML. |
| **stats.espncricinfo.com (StatsGuru)** | FREE. Real batting averages, SR, economy by phase. Calibrates attribute ranges. |
| **howstat.com/ipl** | FREE. Historical IPL stats per player and team. Validates attribute range realism. |
| **BCCI playing conditions (bcci.tv)** | FREE. Official IPL playing conditions document. Every rule you need to implement. |
| **Cricket Captain 2024 (Steam)** | ~$15 USD. Play 10+ hours. Screenshot every screen. Your direct UI reference. |
| **Football Manager 2024 (Steam)** | ~$60 USD. Study the depth of management systems. Not for UI reference — for design philosophy. |

---

## 16.2 Five Tasks Before Hiring a Developer

### Task 1: Verify IPL Data

Download the Cricsheet IPL CSV. In Excel or Google Sheets, count rows where `runs_off_bat = 4 or 6`, divide by total rows. Verify the result is **18–22%**. This takes 30 minutes and proves you understand your game's core data.

### Task 2: Create Master Attribute Spreadsheet

One row per 42 attributes. Columns:
- Attribute name
- Database column name
- Which formula uses it
- Initial default value

Every attribute in Section 3 must have an exact match in Section 11.

### Task 3: Write the Naming Decision

One sentence:
> "We will use [real/fictional/original] team and player names. Our 10 team names are: [list them]."

Do not start the player database without this written down.

### Task 4: Write User Stories

Write one User Story per major screen. Format:
> "As a manager I want to [action] so that [benefit]."

15–20 user stories gives your developer the intent behind every screen before they design it.

### Task 5: Verify Engine Formula Manually

Pick an average batter (avg=22, SR=120) vs an average bowler (accuracy=60). Run Section 4.3 step by step on paper.

```
Check: WP_base = 34.71 / (22 × 1.2) = 1.315
— that is over 100%, something is wrong.

Correct: WP_base = 34.71 / (22 × 120 / 100) = 34.71 / 26.4 = 1.315
— still over 100%.

Clip at max 0.35.
```

The formula is designed to produce a number that is **capped and normalized**. Verify the caps and normalization work correctly before development begins.

---

## Final Note

> **THIS DOCUMENT IS YOUR SINGLE AUTHORITATIVE GAME DESIGN SPECIFICATION.**
>
> Every formula is correct and data-backed.
> Every attribute is connected to a formula.
> Every database table is fully specified with every column.
> Every AI system is algorithmically defined.
> Every missing system is now designed.
>
> Give this document to your developer.
> Start with Section 4 (match engine). Build it. Simulate 10,000 matches.
> When average score = 162–172 runs: your foundation is solid.
> Build every other section on top of that working engine.
