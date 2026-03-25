# Section 11: Complete Database Structure

Every table is required. Every column is listed individually. All constraints are specified.

**Key:** PK = Primary Key | FK = Foreign Key | UNIQUE = Uniqueness Constraint

---

## 11.1 Table: players

```sql
CREATE TABLE players (
    player_id           UUID PRIMARY KEY,
    full_name           VARCHAR(100) NOT NULL,
    age                 INT NOT NULL CHECK (age BETWEEN 17 AND 40),
    nationality         VARCHAR(50) NOT NULL,
    role                ENUM('batsman','bowler','allrounder','keeper') NOT NULL,
    batting_style       ENUM('right','left') NOT NULL,
    bowling_style       ENUM('fast','medium','off-spin','leg-spin','slow-left','none') NOT NULL,
    bat_position_pref   ENUM('opener','top','middle','lower','tail') NOT NULL,
    dominant_hand_bat   ENUM('right','left') NOT NULL,
    dominant_hand_bowl  ENUM('right','left') NOT NULL,
    debut_year          INT,
    retired             BOOLEAN NOT NULL DEFAULT false,
    mentor_id           UUID REFERENCES players(player_id) DEFAULT NULL,

    -- BATTING (11)
    bat_front_foot      TINYINT NOT NULL DEFAULT 50 CHECK (bat_front_foot BETWEEN 1 AND 100),
    bat_back_foot       TINYINT NOT NULL DEFAULT 50,
    bat_aggression      TINYINT NOT NULL DEFAULT 50,
    bat_vs_swing        TINYINT NOT NULL DEFAULT 50,
    bat_vs_seam         TINYINT NOT NULL DEFAULT 50,
    bat_vs_spin         TINYINT NOT NULL DEFAULT 50,
    bat_power           TINYINT NOT NULL DEFAULT 50,
    bat_concentration   TINYINT NOT NULL DEFAULT 50,
    bat_death           TINYINT NOT NULL DEFAULT 50,
    bat_powerplay       TINYINT NOT NULL DEFAULT 50,
    bat_running         TINYINT NOT NULL DEFAULT 50,

    -- FAST BOWLING (10)
    bowl_pace           TINYINT NOT NULL DEFAULT 40,
    bowl_accuracy       TINYINT NOT NULL DEFAULT 50,
    bowl_swing          TINYINT NOT NULL DEFAULT 30,
    bowl_seam           TINYINT NOT NULL DEFAULT 30,
    bowl_slower_ball    TINYINT NOT NULL DEFAULT 30,
    bowl_bouncer        TINYINT NOT NULL DEFAULT 30,
    bowl_yorker         TINYINT NOT NULL DEFAULT 30,
    bowl_death          TINYINT NOT NULL DEFAULT 40,
    bowl_new_ball       TINYINT NOT NULL DEFAULT 40,
    bowl_variation      TINYINT NOT NULL DEFAULT 30,

    -- SPIN BOWLING (8)
    bowl_off_spin       TINYINT NOT NULL DEFAULT 20,
    bowl_leg_spin       TINYINT NOT NULL DEFAULT 20,
    bowl_googly         TINYINT NOT NULL DEFAULT 15,
    bowl_doosra         TINYINT NOT NULL DEFAULT 15,
    bowl_arm_ball       TINYINT NOT NULL DEFAULT 15,
    bowl_flight         TINYINT NOT NULL DEFAULT 20,
    bowl_spin_accuracy  TINYINT NOT NULL DEFAULT 40,
    bowl_middle_overs   TINYINT NOT NULL DEFAULT 40,

    -- FIELDING & KEEPING (6)
    field_catching      TINYINT NOT NULL DEFAULT 50,
    field_slip_catching TINYINT NOT NULL DEFAULT 40,
    field_ground        TINYINT NOT NULL DEFAULT 50,
    field_throwing      TINYINT NOT NULL DEFAULT 50,
    keep_stumping       TINYINT NOT NULL DEFAULT 20,
    field_agility       TINYINT NOT NULL DEFAULT 50,

    -- MENTAL (7)
    experience          TINYINT NOT NULL DEFAULT 10,
    form                TINYINT NOT NULL DEFAULT 65,
    fitness             TINYINT NOT NULL DEFAULT 90,
    pressure_handling   TINYINT NOT NULL DEFAULT 50,
    morale              TINYINT NOT NULL DEFAULT 65,
    personality         TINYINT NOT NULL DEFAULT 50,
    determination       TINYINT NOT NULL DEFAULT 50,

    -- HIDDEN
    potential_ability   TINYINT NOT NULL,
    peak_ca             TINYINT NOT NULL DEFAULT 50,

    -- LINKS
    market_value        BIGINT NOT NULL DEFAULT 2000000,
    team_id             UUID REFERENCES teams(team_id)  -- NULL = free agent
);
```

---

## 11.2 Table: teams

```sql
CREATE TABLE teams (
    team_id        UUID PRIMARY KEY,
    team_name      VARCHAR(100) NOT NULL,
    short_name     VARCHAR(5) NOT NULL,
    home_city      VARCHAR(100) NOT NULL,
    stadium_id     UUID REFERENCES stadiums(stadium_id),
    budget         BIGINT NOT NULL DEFAULT 0,
    reputation     TINYINT NOT NULL DEFAULT 50 CHECK (reputation BETWEEN 0 AND 100),
    primary_color  VARCHAR(7),
    ai_style       ENUM('aggressive','balanced','conservative') NOT NULL DEFAULT 'balanced',
    is_user_team   BOOLEAN NOT NULL DEFAULT false
);
```

---

## 11.3 Table: contracts

```sql
CREATE TABLE contracts (
    contract_id        UUID PRIMARY KEY,
    player_id          UUID NOT NULL REFERENCES players(player_id),
    team_id            UUID NOT NULL REFERENCES teams(team_id),
    start_season       INT NOT NULL,
    end_season         INT NOT NULL,
    base_salary        BIGINT NOT NULL,
    bonus_per_50       BIGINT NOT NULL DEFAULT 0,
    bonus_per_wicket   BIGINT NOT NULL DEFAULT 0,
    bonus_per_win      BIGINT NOT NULL DEFAULT 0,
    release_clause     BIGINT DEFAULT NULL,
    status             ENUM('active','expired','terminated') NOT NULL DEFAULT 'active'
);

-- Partial unique index: only one active contract per player
CREATE UNIQUE INDEX uc_active_contract ON contracts(player_id) WHERE status = 'active';

-- Salary view (single source of truth — never store salary in players table)
CREATE VIEW player_current_salary AS
    SELECT p.player_id, c.base_salary, c.end_season
    FROM players p
    LEFT JOIN contracts c ON p.player_id = c.player_id AND c.status = 'active';
```

---

## 11.4 Table: matches

```sql
CREATE TABLE matches (
    match_id               UUID PRIMARY KEY,
    season_id              UUID NOT NULL REFERENCES seasons(season_id),
    home_team_id           UUID NOT NULL REFERENCES teams(team_id),
    away_team_id           UUID NOT NULL REFERENCES teams(team_id),
    batting_first_team_id  UUID REFERENCES teams(team_id),  -- set at match start
    stadium_id             UUID NOT NULL REFERENCES stadiums(stadium_id),
    match_date             DATE NOT NULL,
    toss_winner_id         UUID REFERENCES teams(team_id),
    toss_decision          ENUM('bat','bowl'),
    innings1_score         INT DEFAULT NULL,
    innings1_wickets       INT DEFAULT NULL,
    innings2_score         INT DEFAULT NULL,
    innings2_wickets       INT DEFAULT NULL,
    winner_team_id         UUID REFERENCES teams(team_id),
    win_margin             INT DEFAULT NULL,
    win_type               ENUM('runs','wickets','DLS','super_over','no_result'),
    pitch_type             ENUM('flat','seam','spin','pace-friendly') NOT NULL DEFAULT 'flat',
    weather                ENUM('clear','overcast','humid','hot','rain') NOT NULL DEFAULT 'clear',
    simulation_seed        BIGINT,  -- hash(match_id + season_id + fixture_sequence_number)
    status                 ENUM('scheduled','live','completed','abandoned') NOT NULL DEFAULT 'scheduled'
);
```

---

## 11.5 Table: ball_by_ball

```sql
CREATE TABLE ball_by_ball (
    delivery_id           BIGINT AUTO_INCREMENT PRIMARY KEY,
    match_id              UUID NOT NULL REFERENCES matches(match_id),
    innings_num           TINYINT NOT NULL,
    over_num              TINYINT NOT NULL CHECK (over_num BETWEEN 1 AND 20),
    ball_num              TINYINT NOT NULL,
    bowler_id             UUID NOT NULL REFERENCES players(player_id),
    batter_id             UUID NOT NULL REFERENCES players(player_id),
    non_striker_id        UUID NOT NULL REFERENCES players(player_id),
    runs_batter           TINYINT NOT NULL DEFAULT 0,
    runs_extras           TINYINT NOT NULL DEFAULT 0,
    extra_type            ENUM('wide','noball','bye','legbye','null') DEFAULT 'null',
    is_wicket             BOOLEAN NOT NULL DEFAULT false,
    wicket_type           ENUM('bowled','caught','lbw','runout','stumped','caughtbehind','null') DEFAULT 'null',
    fielder_id            UUID REFERENCES players(player_id) DEFAULT NULL,
    dismissed_player_id   UUID REFERENCES players(player_id) DEFAULT NULL,
    is_free_hit           BOOLEAN NOT NULL DEFAULT false,
    is_retired_hurt       BOOLEAN NOT NULL DEFAULT false,
    total_runs_innings    INT NOT NULL,
    total_wickets_innings TINYINT NOT NULL,
    commentary            TEXT
);

CREATE INDEX idx_bbb ON ball_by_ball(match_id, innings_num, over_num);
```

---

## 11.6 Table: player_match_stats

```sql
CREATE TABLE player_match_stats (
    stat_id           UUID PRIMARY KEY,
    player_id         UUID NOT NULL REFERENCES players(player_id),
    match_id          UUID NOT NULL REFERENCES matches(match_id),
    innings_num       TINYINT NOT NULL,
    runs_scored       INT NOT NULL DEFAULT 0,
    balls_faced       INT NOT NULL DEFAULT 0,
    fours_hit         INT NOT NULL DEFAULT 0,
    sixes_hit         INT NOT NULL DEFAULT 0,
    how_dismissed     ENUM('bowled','caught','lbw','runout','stumped',
                           'caughtbehind','notout','retired_hurt','dnb') NOT NULL,
    wickets_taken     INT NOT NULL DEFAULT 0,
    runs_conceded     INT NOT NULL DEFAULT 0,
    balls_bowled      INT NOT NULL DEFAULT 0,
    overs_bowled      DECIMAL(3,1) NOT NULL DEFAULT 0,
    catches_taken     INT NOT NULL DEFAULT 0,
    run_outs          INT NOT NULL DEFAULT 0,
    player_rating     DECIMAL(3,1) DEFAULT NULL  -- 1.0-10.0, calculated post-match
);

CREATE UNIQUE INDEX uidx_pms ON player_match_stats(player_id, match_id);
CREATE INDEX idx_pms_player ON player_match_stats(player_id);
```

---

## 11.7 Table: notifications

```sql
CREATE TABLE notifications (
    notification_id  UUID PRIMARY KEY,
    team_id          UUID NOT NULL REFERENCES teams(team_id),
    type             ENUM('match_result','injury','transfer','auction','scout','board') NOT NULL,
    priority         ENUM('urgent','normal','info') NOT NULL,
    title            VARCHAR(100) NOT NULL,
    message          TEXT NOT NULL,
    is_read          BOOLEAN NOT NULL DEFAULT false,
    action_required  BOOLEAN NOT NULL DEFAULT false,
    reference_type   ENUM('player','match','contract','transfer') DEFAULT NULL,
    reference_id     UUID DEFAULT NULL,
    created_at       DATETIME NOT NULL
);
```

### Notification Priority Rules

| Priority | Triggers |
|---|---|
| **URGENT** | Injury, match < 24hrs, contract expiry this week, bid received, auction tomorrow |
| **NORMAL** | Match result (own team), scout report, press conference required |
| **INFO** | AI match results, league table update, calendar reminder |

---

## 11.8 Other Required Tables

| Table | Key Columns |
|---|---|
| **standings** | `season_id`, `team_id`, `P`, `W`, `L`, `T` (ties), `NR`, `points`, `nrr` — live points table |
| **player_season_stats** | `player_id`, `season_id`, `matches`, `innings_batted`, `runs`, `times_out`, `balls_faced`, `bat_SR` (computed), `highest`, `50s`, `100s`, `innings_bowled`, `wickets`, `runs_conceded`, `balls_bowled`, `economy`, `bowl_avg`, `catches` |
| **seasons** | `season_id`, `year`, `start_date`, `end_date`, `status`, `champion_team_id` |
| **stadiums** | `stadium_id`, `name`, `city`, `capacity`, `avg_ticket_price`, `pitch_type`, `avg_score`, `upgrade_level`, `upgrade_in_progress`, `upgrade_completes_season` |
| **schedule** | `fixture_id`, `season_id`, `match_number`, `match_type`, `home_team_id`, `away_team_id`, `scheduled_date`, `original_date` (if rescheduled), `venue_id`, `status` ENUM including `'postponed'` |
| **transfers** | `transfer_id`, `player_id`, `from_team`, `to_team`, `fee`, `date`, `type` ENUM(`'buy'`,`'sell'`,`'loan'`,`'free'`), `loan_return_season` |
| **training_sessions** | `session_id`, `player_id`, `week`, `type`, `attribute_improved`, `old_value`, `new_value` |
| **injuries** | `injury_id`, `player_id`, `injury_type` ENUM(`'hamstring'`,`'quad'`,`'calf'`,`'ankle'`,`'knee'`,`'back'`,`'shoulder'`,`'side_strain'`,`'finger'`,`'wrist'`,`'concussion'`,`'fatigue'`), `match_date`, `games_out`, `fitness_on_return` |
| **staff** | `staff_id`, `team_id`, `role`, `technical_coaching`, `man_management`, `tactical_knowledge`, `motivation`, `speciality_rating`, `overall_rating` (generated), `wage`, `coaching_speciality` |
| **finances** | `record_id`, `team_id`, `season`, `matchday_revenue`, `prize_money`, `sponsorship`, `transfer_spend`, `wage_bill`, `net_balance` |
| **match_finances** | `id`, `match_id`, `team_id`, `gate_revenue`, `match_bonus` |
| **awards** | `award_id`, `season_id`, `award_type` ENUM(`'orange_cap'`,`'purple_cap'`,`'player_of_season'`), `player_id`, `stat_value`, `is_all_time_record` |
| **auctions** | `bid_id`, `auction_season_id`, `player_id`, `bidding_team_id`, `bid_amount`, `bid_sequence`, `timestamp`, `is_winning_bid` |
| **sponsorships** | `id`, `team_id`, `season_id`, `sponsor_name`, `type`, `base_value`, `performance_bonus`, `playoff_multiplier`, `status` ENUM(`'offered'`,`'active'`,`'expired'`,`'declined'`) |
| **scout_assignments** | `id`, `scout_staff_id`, `team_id`, `region`, `assigned_date`, `status` ENUM(`'active'`,`'completed'`) |
| **scout_reports** | `id`, `scout_assignment_id`, `player_id`, `report_date`, `ca_estimate`, `pa_estimate_low`, `pa_estimate_high`, `recommended`, `notes` |
| **press_questions** | `id`, `question_text`, `topic`, `tone_positive_effect`, `tone_neutral_effect`, `tone_negative_effect` |
| **commentary_templates** | `id`, `outcome_type`, `wicket_type`, `template_text`, `is_milestone` |

---

## 11.9 Required Database Indexes

```sql
CREATE INDEX idx_pss       ON player_season_stats(season_id, player_id);
CREATE INDEX idx_matches   ON matches(season_id);
CREATE INDEX idx_bbb       ON ball_by_ball(match_id, innings_num, over_num);
CREATE INDEX idx_standings ON standings(season_id, points DESC, nrr DESC);
CREATE INDEX idx_players   ON players(team_id) WHERE retired = false;
CREATE INDEX idx_notif     ON notifications(team_id, is_read, priority);
CREATE INDEX idx_pms       ON player_match_stats(player_id);
```

### Archiving Strategy

- After **5 seasons**, move `ball_by_ball` to `ball_by_ball_archive`
- Keep only last 2 seasons in main table
- Archive queryable for records

### Save File Storage

- Do **NOT** store `ball_by_ball` in save file
- `ball_by_ball` is in-memory only during live match. Discard after match.
- Store only `player_match_stats` (aggregates) in save file
- **Revised save file estimate:** 500KB–2MB per slot
