# WhatsApp — Twilio

## Overview
When a Log (session) is created or confirmed, a WhatsApp message is sent to the supervisor
via Twilio to confirm the session took place.

## Implementation
- Service object: `app/services/whatsapp_message_service.rb`
- Controller: `app/controllers/twilio_controller.rb`
- Twilio credentials stored in Rails credentials / environment variables

## Environment variables needed
- `TWILIO_ACCOUNT_SID`
- `TWILIO_AUTH_TOKEN`
- `TWILIO_WHATSAPP_FROM` (the Twilio WhatsApp sender number)

## Key behaviours
- Never hardcode Twilio credentials
- The supervisor's WhatsApp number is tied to the Business record
- Do not modify Twilio config or credentials without asking first
