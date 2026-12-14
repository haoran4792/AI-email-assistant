# Phase 4 — Manual Test Report

Test date: 2026-12-15 (UTC+8). Environment: local Docker/n8n, DeepSeek, simulated emails and FAQ. Results transcribed from supplied workflow outputs; not an automated test run.

## Regression results

| ID | Scenario | Reference | Priority | Result |
|---|---|---|---|---|
| TEST-001 | Unable to log in | KB-001 | Medium | Pass |
| TEST-002 | Unable to upload CSV file | KB-002 | Medium | Pass |
| TEST-003 | Incorrect invoice and refund request | KB-003 | Medium | Pass |
| TEST-004 | Urgent - Platform unavailable | KB-004 | Urgent | Pass |
| TEST-005 | Suspicious account activity | KB-005 | Urgent | Pass |
| TEST-006 | Partnership opportunity | None | Low | Pass |

All six final outputs had validation_passed=true, empty validation_errors, requires_human_review=true and draft_allowed=true. Customer-facing drafts were manually reviewed against the scenario rules.

## Defects and regression checks

- Unsupported claims of completed escalation or refund handling: observed in initial tests; not observed in corresponding regression outputs.
- Internal review process disclosure: observed in initial incident draft; not observed in regression.
- Unsupported follow-up promises: observed in initial partnership draft; not observed in regression.

## Negative test

A temporary Code node injected five errors into TEST-005 simultaneously. All five were detected:

- Missing or invalid field: reply_subject
- Invalid priority level
- Invalid knowledge reference: KB-999
- Human review must be required
- Internal knowledge ID exposed in reply

The invalid item entered the False branch with routing_status=blocked and draft_allowed=false. The True branch received no items. After removal of the temporary node, the valid TEST-005 item entered the True branch with routing_status=approved_for_draft and draft_allowed=true.

## Limitations

Manual tests on six synthetic emails and one combined negative case, not a production accuracy estimate. Keyword matching misses some paraphrases. Validation does not establish factual correctness or detect all unsafe language. Single-email processing only. No real Gmail draft, notification, persistent error logging or human approval action implemented yet.
