# charlies-faith

A personal discipleship iPhone app for Charlie only, installed from his Mac. It will never go on the App Store, so never frame anything in terms of users, distribution or growth.
- Stack: native SwiftUI + Screen Time extensions, no backend.
- Slack is Charlie's **work** tool. Church does not use it.
- Before asking Charlie anything, read `BRIEF.md` (decision log), `PLAN.md` (plan) and `research/` (sourced feasibility). Don't re-ask settled decisions.
- Prayer, response and note content never goes into logs, notifications, analytics or agent briefs.

## Agent skills

### Issue tracker

Issues and specs live as local markdown files under `.scratch/<feature>/`. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default labels (needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix), recorded as a `Status:` line in each issue file. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root, created only when they're first needed. See `docs/agents/domain.md`.
