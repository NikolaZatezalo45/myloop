# Payments — Stripe

## Overview
Stripe is available in South Africa and is the chosen payment gateway for myloop.
Each tutoring session (Log) can have a different price — pricing is not fixed per student or per tutor.

## Key behaviours
- The price for a Log must be captured at the time of invoice generation, not assumed from any default
- When generating an invoice, always prompt for the lesson amount if it is not already stored on the Log
- Stripe is used for payment processing; invoices are separate (see agent_docs/invoices.md)

## Implementation status
- Not yet implemented — Stripe gem not yet added to Gemfile
- When adding Stripe: use `stripe` gem, store keys in Rails credentials (never hardcode)
- Webhook handling will be needed to confirm payment status

## Environment variables needed
- `STRIPE_SECRET_KEY`
- `STRIPE_PUBLISHABLE_KEY`
- `STRIPE_WEBHOOK_SECRET`
