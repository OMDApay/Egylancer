# Product Requirements — EgyLancer

## Product intent
A responsive freelance marketplace connecting global clients with freelancers who are Egyptian. Arabic (RTL) and English (LTR), plus light and dark themes.

## Marketplace rules
- Service discovery separates Seasoned Professionals (standard rate) from Rising Professionals (50% of the standard rate).
- Rising-tier promotion rule: after three successful orders with an average rating of at least 4.5.
- Queue order is turn-based (Round Robin), never random or rating-ranked.
- Queue states: available; in negotiation (six-hour reply window in the intended product); busy during an order; paused while holding place.
- If negotiation ends without agreement, return the freelancer to the agreed prior queue position; unanswered contact returns them to the queue back. Completed work rejoins the back.
- Default platform commission 15%; optional freelancer slider from 15% to 50%. Preview formula: `max(1, round(currentPosition / (selectedCommission / 15)))`.

## Roles
- Client: post a project, browse tiered queues, negotiate, hire, review/complete, dispute.
- Egyptian freelancer: verification-pending until admin approval; manage availability and commission, view wallet, request local payouts.
- Super admin: review KYC, manage payouts and USD/EGP rate, record receipts, resolve disputes, download monthly financial reports.

## Prototype scope (explicitly approved)
- Interactive client, freelancer, and admin views with fictitious seed data; local browser persistence only.
- Implement visible queue/commission controls, contact/no-agreement/hire simulation, role-specific panels, demo payout/KYC/dispute/report affordances, language/theme switching, and responsive layouts.
- Generate a demo CSV ledger locally.
- Provide Supabase/PayPal setup notes, an environment-variable example, and a PostgreSQL schema as future integration scaffolding.

## Excluded from this prototype
- Real user accounts, authorization, live chat, timers, file transfer, identity uploads or review, external storage, payment capture/escrow, withdrawals, currency conversion, admin financial transfers, and dispute decisions.
- No actual money, credentials, personal data, or national-ID documents are collected. Demo actions must be labelled as simulations.
- No public launch is requested.
