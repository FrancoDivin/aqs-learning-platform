# Contract p11-q9: reason for the applicant when a request is declined

Plan tasks: Q-9 (P11), A4 gap
Status: draft (2 December 2026). Backend side written by Claude under Owen's authorisation of
2 December 2026. Waiting for Franco's agreement.
Migration number reserved: 0031 (`supabase/migrations/20261201140000_0031_review_fixes_q9.sql`)

## Function: public.decline_organization_request(p_id uuid, p_note text, p_applicant_reason text default null)

Who may call: Platform Admins only (`private.require_platform_admin()`); everyone else gets
"AQS: not permitted" (42501).
Arguments:
- `p_note`: the internal note (AQS only), required, 1 to 1,000 characters.
- `p_applicant_reason`: optional. When given, it is stored, shown on the request, and emailed to the
  applicant. 1 to 1,000 characters after trimming; no control characters.
Returns: nothing.
Errors (22023): missing or too long internal note; empty or too long applicant reason; a reason with
characters that cannot be sent; unknown request; review not started.
Compatibility: a call with two arguments works as before (no reason is sent).
pgTAP contract check: `098_onboarding_activation` (decline tests), `900_api_exposure` (signature).

## Function: public.organization_request_detail(p_id uuid)

Returns the existing columns plus `applicant_reason text` (null when no reason was sent).
pgTAP contract check: `098_onboarding_activation`.

## Screens that use it

`/platform/requests/:id` (decline dialog and the request detail). Frontend reference for Franco:
`be/q9-recovered` `72ed0d2` (`src/live/data/onboarding.ts`, `LiveOrganizationRequestDetail.tsx`, and two
e2e-live specs).

## Evidence

Sandbox (PostgreSQL 16, 2 December 2026, branch `be/backend-final`): database 1,882 tests in 36 files
pass; rollback check 0031 passes. Generated types include `p_applicant_reason` and `applicant_reason`.
Staging: not done (P11 staging step).
