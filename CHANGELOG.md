# Changelog

## Unreleased
- Challenge rules and tests
- Database migration and tests
- Sign up, log in and saved session
- Dashboard, recording and profile screens
- get_dashboard() database function
- Calendar tab: month view, day detail, yearly statistics
- History tab and get_history() database function
- Fix: History ignores old replies, cancels requests for left months, and refreshes its own month
- Daily progress is capped at the target (new migration); History keeps every submitted set
- Fix: drop the cap constraint so old over-target missions stay updatable (new migration)
