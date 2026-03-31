# myloop

A Rails app for a single tutoring business. Connects tutors (employees) to students (clients).
Supervisors receive a WhatsApp message via Twilio to confirm each session. Stripe payments and
PDF invoicing via Prawn are in active development.

## Stack
- Ruby on Rails (vanilla)
- PostgreSQL
- Twilio (WhatsApp session confirmations)
- Stripe (payments — in progress)
- Prawn (PDF invoices — in progress)
- Deployed on Railway

## Domain Language
| Code term         | Meaning                                           |
|-------------------|---------------------------------------------------|
| `Log`             | A tutoring session/lesson                         |
| `EmployeesClient` | Join record linking a tutor to a student          |
| `User`            | Auth model — covers tutors, supervisors, admins   |
| `Business`        | The single business entity (one per deploy)       |

## Running Locally
```bash
rails s
```

## Git Rules
- Always create a new branch before making any changes
- Branch naming: `feature/short-description` or `fix/short-description`
- Never commit directly to `main`
- Always ask before pushing — all changes go via PR

## Database Rules
- Always ask before running `rails db:migrate` or `rails db:rollback`

## Active Development Areas
See agent_docs/ for context on in-progress features:
- [agent_docs/payments.md](agent_docs/payments.md) — Stripe integration, per-lesson pricing
- [agent_docs/invoices.md](agent_docs/invoices.md) — PDF invoices with Prawn, email delivery
- [agent_docs/whatsapp.md](agent_docs/whatsapp.md) — Twilio WhatsApp confirmation flow
