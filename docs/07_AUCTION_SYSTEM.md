# Section 7: Player Auction System

---

## 7.1 Auction Rules

### Core Parameters

| Parameter | Value |
|---|---|
| Salary cap per team | 120 crore (virtual currency) |
| Minimum bid price | 20 lakh |
| Maximum squad size | 25 players |
| Minimum squad size | 15 players |
| Overseas cap (XI) | Maximum 4 |
| Retention before auction | Maximum 5 players per team |

### Retention Costs (deducted from cap)

| Retention Slot | Cost |
|---|---|
| 1st retention | 18 crore |
| 2nd retention | 14 crore |
| 3rd retention | 11 crore |
| 4th retention | 18 crore if overseas, else 14 crore |
| 5th retention | 14 crore if overseas, else 11 crore |

### RTM Cards (Right to Match)

| Retentions Used | RTM Cards Available |
|---|---|
| 0 retentions | 3 RTM cards |
| 1–2 retentions | 2 RTM cards |
| 3–5 retentions | 1 RTM card |

- RTM applies only to players **RELEASED** before auction (not retained ones)
- After another team wins bid: original team prompted "Use RTM? Cost = winning bid"
- If YES: original team re-signs at that price, deducted from their cap

### Bidding Increments

| Price Range | Increment |
|---|---|
| Below 1 crore | 10 lakh |
| 1–5 crore | 25 lakh |
| Above 5 crore | 50 lakh |

### Bidding Timer

- **15 seconds** per bid opportunity (configurable in settings)
- When timer expires without bid: team passes for this lot
- When **ALL** teams pass: player is **UNSOLD** → enters free agent pool

### Free Agent Pool

- Window opens day after auction
- Closes 3 in-game days before first match
- Teams can sign free agents up to minimum squad size (15)
- No fee, direct salary only

---

## 7.2 Prize Money Distribution

| Finish Position | Prize Money (virtual currency) |
|---|---|
| Tournament Winner | 50 crore — credited to budget immediately after Final |
| Runner-Up | 25 crore |
| 3rd place (Qualifier) | 15 crore |
| 4th place (Qualifier) | 10 crore |
| 5th–10th (league only) | 5 crore each |
