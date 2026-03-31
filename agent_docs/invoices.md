# Invoices

## Overview
PDF invoices generated with the Prawn gem. Each invoice covers one or more tutoring sessions (Logs)
for a student. Because each lesson can have a different price, the amount per Log must be captured
before an invoice can be generated.

## Email delivery
- Use ActionMailer + Resend (https://resend.com) — free tier covers 3,000 emails/month
- Student email is not currently captured on the User model — this needs to be added
- Do not set up a paid email service without asking first

## Key behaviours
- Before generating an invoice, check that every included Log has a price recorded
- If any Log is missing a price, prompt the user to provide it before proceeding
- Invoice PDFs should be attached to the mailer and sent to the student's email

## Implementation status
- Prawn not yet added to Gemfile
- ActionMailer exists but no mailers are implemented yet
- Student email field migration not yet written — ask before running it

## Data to capture (not yet in schema)
- `email` on User (for students)
- `amount` on Log (price per session)
- `invoice_date`, `invoice_number` (new Invoice model, to be designed)
