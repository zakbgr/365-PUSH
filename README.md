# 365 PUSH

### One year. One mission. 365 days of progress.

**365 PUSH** is a daily push-up challenge application built around one simple idea: complete your daily push-up goal, stay consistent, and become stronger throughout the year.

Starting with 1 push-up on January 1 and increasing the target by one every day, the challenge takes users through 365 days of progressive training.

Track your daily missions, monitor your streaks, review your workout history, and compete with other participants.

---

## Features

### Daily Push-Up Challenge

- A progressive 365-day challenge.
- January 1 starts with 1 push-up.
- The daily target increases by 1 every day.
- Complete your daily mission to maintain your streak.
- Missed missions reset your current streak.
- Your challenge progress is calculated using your registered account and saved timezone.

**Total challenge target: 66,795 push-ups.**

### Smart Daily Target Cap

Multiple sets can be submitted throughout the day.

Your counted progress can never exceed your daily target.

For example, if your target is 10:

| Set | Submitted | Counted |
|---|---:|---:|
| Set 1 | 5 | 5 |
| Set 2 | 4 | 4 |
| Set 3 | 2 | 1 |
| **Total** | **11** | **10** |

The application preserves the original number of repetitions in workout History, while only counting the remaining repetitions toward the challenge.

Additional submissions after completing the mission are also preserved in History without increasing challenge progress.

### Dashboard

See your daily progress at a glance:

- Today's target.
- Completed push-ups.
- Mission status.
- Current streak.
- Overall challenge progress.

### Challenge Calendar

- View your daily challenge activity.
- Navigate between months.
- Track completed, missed, and upcoming missions.
- Review your progress throughout the year.

### Workout History

- Review previously submitted sets.
- See daily workout totals.
- Navigate through monthly History.
- Preserve original submitted repetitions independently of capped challenge progress.

### Profile and Statistics

Track your challenge performance and overall progress throughout the year.

---

## Upcoming Features

The following features are planned for future releases.

### Free Push-Ups

A separate workout section for extra push-ups outside the daily challenge.

Users will be able to record additional repetitions without affecting:

- Daily challenge progress.
- Challenge completion.
- Overall challenge totals.
- Leaderboard rankings.
- Challenge achievements.

Free Push-Ups will have their own records and statistics.

### Achievements and Badges

Earn badges by reaching milestones and completing challenges.

Planned achievements include:

| Achievement | Requirement |
|---|---|
| First Push | Record your first challenge set |
| First Mission | Complete your first daily mission |
| Week Warrior | Reach a 7-day streak |
| Monthly Beast | Complete 30 challenge days |
| Century Club | Complete 100 challenge days |
| Halfway Hero | Reach 50% challenge completion |
| 365 Champion | Complete the entire challenge |

Badges will be permanently unlocked once earned.

### Titles and Ranks

Unlock titles as you progress through the challenge.

Planned titles include:

- Beginner
- Rookie
- Disciplined
- Warrior
- Elite
- Legend
- 365 Champion

Users will be able to display an unlocked title on their profile.

### Global Leaderboard

Compete with all registered 365 PUSH users.

Two ranking views are planned:

**Weekly Leaderboard**
- Ranks participants by counted challenge push-ups during the current week.

**Overall Leaderboard**
- Ranks participants by their counted challenge progress throughout the 2027 challenge.

Leaderboard profiles will display rankings, usernames, streaks, completion percentages, titles, and earned badges.

Free Push-Ups will never contribute to leaderboard scores.

---

## Technology Stack

| Technology | Purpose |
|---|---|
| Blood Native | Application development |
| Expo / React Native ecosystem | Android application platform |
| Supabase | Backend infrastructure |
| PostgreSQL | Database |
| Supabase Auth | Authentication |
| SQL RPC functions | Secure challenge operations |

---

## Design

365 PUSH uses a dark, minimal interface with a green and cyan accent palette.

The design focuses on readability, progress visibility, and a distraction-free workout experience.

---

## Development and Testing

Install project dependencies:

```bash
npm install
```

Run the application tests:

```bash
npm test
```

Run the database test suite:

```bash
./supabase/tests/run.sh
```

The database test runner requires PostgreSQL server tools, including `initdb`, `pg_ctl`, and `psql`, to be available in your `PATH`.

### Environment Configuration

Create a local `.env` file using `.env.example` as a reference.

Configure your Supabase project:

```env
EXPO_PUBLIC_SUPABASE_URL=your_supabase_project_url
EXPO_PUBLIC_SUPABASE_ANON_KEY=your_supabase_publishable_key
```

Never commit real credentials or private keys to the repository.

---

## Project Status

365 PUSH is under active development.

The core challenge, authentication, dashboard, calendar, profile, History, and daily target cap have been implemented and covered by automated tests.

The next development stages include:

1. Expired-session submission reliability.
2. Separate Free Push-Ups tracking.
3. Achievement and badge system.
4. Unlockable titles.
5. Global weekly and overall leaderboards.
6. Android device testing and release preparation.

Features listed under Upcoming Features are planned and are not yet available.

---

## Distribution

The initial release is intended for private Android distribution.

The goal is to produce a signed APK that can be shared directly with friends without requiring publication on the Google Play Store.

A public Play Store release may be considered later.

---

## The Challenge

**365 days. 66,795 push-ups. One day at a time.**

Consistency beats intensity. Start small, keep showing up, and finish what you started.

