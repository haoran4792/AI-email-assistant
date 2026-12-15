
# AI Email Assistant - Test Report

## 1. Test Overview

This document records the functional, integration, regression, and fault injection testing performed during the development of the AI Email Assistant.

The purpose of testing is to verify that the system can process customer emails, retrieve relevant knowledge, generate structured AI responses, validate outputs, and create Gmail drafts for human review.

## 2. Test Environment

| Component | Configuration |
| --- | --- |
| Workflow Engine | n8n |
| Deployment | Docker Desktop and Docker Compose |
| AI Provider | DeepSeek |
| AI Model | deepseek-flash |
| Validation | JavaScript |
| Knowledge Base | Local JSON file |
| Email Provider | Gmail |
| Authentication | OAuth 2.0 |
| Test Data | Synthetic customer emails |
| Execution Mode | Manual workflow testing |

## 3. Test Objectives

- Verify email extraction and normalization.
- Verify required input field validation.
- Verify relevant knowledge retrieval.
- Verify AI-generated email classification.
- Verify priority classification.
- Verify structured output generation.
- Verify mandatory human review.
- Verify independent AI output validation.
- Verify conditional routing.
- Verify Gmail draft creation.
- Verify original email thread association.
- Verify regression behavior after prompt optimization.

## 4. Functional Test Cases

| Test ID | Scenario | Expected Category | Expected Priority | Expected Knowledge |
| --- | --- | --- | --- | --- |
| TEST-001 | Unable to log in | Account Support | Medium | KB-001 |
| TEST-002 | CSV upload failure | Technical Support | Medium | KB-002 |
| TEST-003 | Duplicate charge and refund request | Billing Support | Medium | KB-003 |
| TEST-004 | Platform unavailable | System Incident | Urgent | KB-004 |
| TEST-005 | Suspicious account activity | Account Security | Urgent | KB-005 |
| TEST-006 | Partnership opportunity | General Inquiry | Low | No match |

## 5. Phase 4 - Simulated Email Testing

The initial workflow was tested using six simulated customer emails.

### Results

| Test ID | Knowledge Retrieval | Priority | Human Review | Validation | Result |
| --- | --- | --- | --- | --- | --- |
| TEST-001 | Correct | Medium | true | Passed | PASS |
| TEST-002 | Correct | Medium | true | Passed | PASS |
| TEST-003 | Correct | Medium | true | Passed | PASS |
| TEST-004 | Correct | Urgent | true | Passed | PASS |
| TEST-005 | Correct | Urgent | true | Passed | PASS |
| TEST-006 | No match | Low | true | Passed | PASS |

All six simulated functional scenarios passed.

The simulated workflow also successfully detected five injected validation errors and routed the invalid output to the failure branch.

## 6. Phase 5 - Gmail Integration Testing

The simulated email input was replaced with a Gmail Trigger and Gmail data extraction node.

The existing knowledge retrieval, AI analysis, and validation components were integrated with Gmail.

### Integration Checks

| Check | Result |
| --- | --- |
| Gmail OAuth authentication | PASS |
| Gmail message retrieval | PASS |
| Sender extraction | PASS |
| Subject extraction | PASS |
| Plain-text email body extraction | PASS |
| Email ID preservation | PASS |
| Thread ID preservation | PASS |
| Knowledge retrieval integration | PASS |
| AI analysis integration | PASS |
| Validation integration | PASS |
| Gmail draft creation | PASS |
| Original thread association | PASS |

### End-to-End Test Results

| Test ID | Knowledge Retrieval | Priority | Validation | Gmail Draft | Result |
| --- | --- | --- | --- | --- | --- |
| TEST-001 | KB-001 | Medium | Passed | Created | PASS |
| TEST-002 | KB-002 | Medium | Passed | Created | PASS |
| TEST-003 | KB-003 | Medium | Passed | Created | PASS |
| TEST-004 | KB-004 | Urgent | Passed | Created | PASS |
| TEST-005 | KB-005 | Urgent | Passed | Created | PASS |
| TEST-006 | No match | Low | Passed | Created | PASS |

All six Gmail-based scenarios successfully generated drafts.

The returned Gmail draft metadata included the DRAFT label and matching original thread identifiers.

No automatic email sending functionality was implemented.

## 7. Issues Identified During Integration Testing

### ISSUE-001 - Inconsistent Category Values

Some AI-generated categories included additional descriptions or non-standard category names.

Examples:

- Account Security - Suspicious account activity
- Business partnership inquiry

Impact:

Inconsistent category values could interfere with future business routing and reporting.

Resolution:

- Define six allowed categories in the AI prompt.
- Add independent JavaScript category enum validation.
- Route invalid categories to the validation failure branch.

Status: Resolved in the Gmail workflow.

### ISSUE-002 - Customer Name Inconsistency

The sender display name and email signature differed in the test messages.

Some AI-generated replies addressed the customer using an assumed name or unnecessarily requested clarification.

Resolution:

- Use neutral greetings when names are inconsistent.
- Avoid assuming customer identity.
- Avoid unnecessary customer-facing discussion of name discrepancies.
- Do not treat a name mismatch alone as evidence of suspicious activity.

Status: Customer-facing behavior improved and verified.

### ISSUE-003 - Screenshot Privacy Guidance

Some replies requested screenshots without reminding customers to remove sensitive information.

Resolution:

Add a customer communication rule requiring sensitive information to be hidden when screenshots are requested.

Status: Resolved in the tested scenarios.

## 8. Post-Optimization Regression Testing

The Gmail workflow was retested after updating the AI prompt and JavaScript validation logic.

### Regression Results

| Test ID | Actual Category | Actual Priority | Knowledge | Result |
| --- | --- | --- | --- | --- |
| TEST-001 | Account Support | Medium | KB-001 | PASS |
| TEST-002 | Technical Support | Medium | KB-002 | PASS |
| TEST-003 | Billing Support | Medium | KB-003 | PASS |
| TEST-004 | System Incident | Urgent | KB-004 | PASS |
| TEST-005 | Account Security | Urgent | KB-005 | PASS |
| TEST-006 | General Inquiry | Low | No match | PASS |

### Regression Metrics

| Metric | Result |
| --- | --- |
| Standardized category classification | 6/6 |
| Expected priority classification | 6/6 |
| Expected knowledge retrieval behavior | 6/6 |
| Mandatory human review | 6/6 |
| Successful output validation | 6/6 |
| Valid draft routing | 6/6 |
| Urgent scenario identification | 2/2 |
| Neutral customer greeting | 6/6 |

Regression testing focused on the processing and draft preparation stages to avoid creating unnecessary duplicate Gmail drafts.

### Additional Observations

- TEST-002 correctly included screenshot privacy guidance.
- TEST-003 did not approve or promise a refund.
- TEST-004 correctly identified a widespread service disruption.
- TEST-004 did not provide an unsupported recovery time.
- TEST-005 correctly recommended the official password reset process.
- TEST-005 did not request passwords or verification codes.
- TEST-006 did not invent partnership contact information.
- TEST-006 did not expose customer name inconsistencies in the reply.

### Known Minor Issue

In TEST-001, the internal suggested action recommended identity verification partly because of the sender name mismatch.

The customer-facing reply remained appropriate.

This is recorded as a minor prompt adherence limitation requiring human review.

## 9. Fault Injection Testing

Fault injection was used to verify that the JavaScript validation layer could independently detect invalid AI output.

### NEG-001 - Multiple Invalid Output Fields

The following errors were intentionally injected into a structured AI response:

| Injected Condition | Expected Error | Result |
| --- | --- | --- |
| Empty reply subject | Missing or invalid field: reply_subject | PASS |
| Unsupported priority | Invalid priority level | PASS |
| Unsupported knowledge reference | Invalid knowledge reference: KB-999 | PASS |
| Human review disabled | Human review must be required | PASS |
| Internal knowledge ID exposed | Internal knowledge ID exposed in reply | PASS |

Expected routing:

- validation_passed: false
- status: validation_failed
- routing_status: blocked
- draft_allowed: false
- manual_intervention_required: true

Actual result:

All five validation errors were detected and the workflow was routed to the validation failure branch.

Result: PASS

### NEG-002 - Invalid Category

A temporary fault injection node replaced the valid category with:

```json
{
  "category": "Unknown Category"
}
```

Expected validation error:

```text
Invalid category
```

Actual validation result:

```json
{
  "validation_passed": false,
  "validation_errors": [
    "Invalid category"
  ],
  "status": "validation_failed",
  "routing_status": "blocked",
  "draft_allowed": false,
  "manual_intervention_required": true
}
```

The workflow successfully detected the invalid category and routed the output to the validation failure branch.

Result: PASS

## 10. Test Summary

| Test Group | Passed | Executed |
| --- | --- | --- |
| Simulated functional scenarios | 6 | 6 |
| Gmail end-to-end scenarios | 6 | 6 |
| Gmail regression scenarios | 6 | 6 |
| Gmail fault injection scenarios | 2 | 2 |
| Gmail injected validation conditions | 6 | 6 |

The injected validation conditions were tested across two fault injection scenarios rather than six independent executions.

## 11. Current Testing Limitations

- Testing was performed using a limited synthetic dataset.
- Automated Gmail polling has not been fully verified.
- Duplicate processing behavior has not been comprehensively tested.
- Concurrent email processing has not been tested.
- Long-term OAuth credential behavior has not been tested.
- Gmail API failure recovery has not been tested.
- Dedicated adversarial prompt injection testing is pending.
- Malformed AI output and parser failure recovery require further testing.
- Semantic knowledge retrieval is not implemented.
- Persistent processing logs are not implemented.
- Production-level privacy and security testing is outside the current scope.

## 12. Future Testing Plan

## Phase 6: Priority Routing and Internal Notifications

### Test Objectives

- Verify all supported priority routing branches.
- Verify deterministic support team assignment.
- Validate SLA target and deadline calculations.
- Verify internal notification generation and Gmail send status.
- Improve priority classification accuracy.
- Verify fallback routing through fault injection.
- Ensure existing classification behaviour remains functional.

### End-to-End Test Results

| Test ID | Scenario | Expected Priority | Actual Priority | Result |
|---|---|---|---|---|
| TEST-007 | Widespread platform outage | Urgent | Urgent | PASS |
| TEST-008 | Routine CSV upload failure | Medium | Medium | PASS |
| TEST-009 | Business partnership inquiry | Low | Low | PASS |
| TEST-010 | Departmental CSV disruption | High | Urgent | FAIL |
| TEST-012 | Multiple employee login failures | High | High | PASS |

### Routing Verification

| Test ID | Assigned Team | SLA Target | Notification | Result |
|---|---|---|---|---|
| TEST-007 | Incident Response Team | 30 minutes | Sent | PASS |
| TEST-008 | Technical Support Team | 1440 minutes | Not required | PASS |
| TEST-009 | Customer Success Team | 2880 minutes | Not required | PASS |
| TEST-012 | Account Support Team | 240 minutes | Sent | PASS |

All four successful routing cases preserved mandatory human review.

Gmail draft creation and original thread identifiers were verified using workflow outputs.

For High and Urgent cases, Gmail API responses contained message identifiers and the SENT label.

### Priority Classification Improvement

TEST-010 initially produced an Urgent classification instead of High.

The incident affected a finance department and a time-sensitive business process, while the wider platform remained operational.

The priority classification prompt was improved to:

- Distinguish departmental disruption from widespread outages.
- Consider actual business impact.
- Avoid relying solely on emotional or urgent language.
- Interpret negation and context.
- Distinguish retrieved knowledge from confirmed incident evidence.
- Provide clearer High and Urgent classification examples.

The original TEST-010 input was retested at the AI analysis stage and correctly classified as High.

No additional Gmail draft or notification was required for this classification retest.

### Independent High-Priority Validation

Test ID: TEST-012

Scenario:

Six customer service employees were unable to log in after resetting their passwords. The issue caused a significant operational backlog, but other departments remained unaffected.

Expected results:

- Category: Account Support
- Priority: High
- Knowledge reference: KB-001
- Assigned team: Account Support Team
- Assigned queue: priority_support_queue
- SLA target: 240 minutes
- Internal notification required: true
- Human review required: true

Actual result: PASS

The workflow successfully created a Gmail draft, assigned the support team, calculated the SLA deadline, generated a High-priority notification, and recorded Gmail send status.

### Regression Testing

Regression tests were executed after updating the priority classification prompt.

| Test ID | Expected Category | Expected Priority | Knowledge | Result |
|---|---|---|---|---|
| TEST-009 | General Inquiry | Low | None | PASS |
| TEST-008 | Technical Support | Medium | KB-002 | PASS |
| TEST-007 | System Incident | Urgent | KB-004 | PASS |
| TEST-005 | Account Security | Urgent | KB-005 | PASS |

Regression results:

- Classification: 4/4 passed.
- Knowledge usage: 4/4 passed.
- AI output validation: 4/4 passed.
- Human review enforcement: 4/4 passed.

The regression tests were limited to AI analysis and output validation.

### Fault Injection Testing

Test ID: TEST-011

A synthetic invalid priority was injected after support team assignment to test the Switch fallback branch.

Injected value:

```json
{
  "priority": "Critical",
  "test_mode": true
}
```

Expected results:

- Fallback routing.
- Routing completion set to false.
- Notification blocked.
- Manual intervention required.
- Structured routing error returned.

Actual output:

```json
{
  "email_id": "TEST-011",
  "priority": "Critical",
  "routing_required": true,
  "routing_completed": false,
  "routing_status": "failed",
  "routing_errors": [
    "Unsupported priority: Critical"
  ],
  "notification_allowed": false,
  "notification_sent": false,
  "notification_status": "blocked",
  "manual_intervention_required": true,
  "failure_stage": "priority_routing",
  "status": "routing_failed"
}
```

Result: PASS

This was an isolated synthetic test and did not require actual Gmail draft creation.

The test verifies fallback behaviour for unexpected data reaching the Priority Router.

### Defect Report

#### BUG-004: Duplicate Gmail Draft Creation

Severity: High

Status: Open

Description:

Reprocessing the same Gmail message can create multiple reply drafts.

Repeated processing may also generate duplicate internal notifications.

Root cause:

The workflow does not yet maintain persistent email processing records or idempotency controls.

Planned resolution:

Implement persistent email deduplication and safe processing state management in Phase 7.

#### BUG-005: Priority Overclassification

Severity: Medium

Status: Fixed and regression tested

Description:

TEST-010 was classified as Urgent instead of High despite the wider platform remaining operational.

Resolution:

Improved priority definitions, contextual reasoning instructions, and classification examples.

Verification:

- Original scenario AI retest passed.
- Independent High-priority end-to-end test passed.
- Four regression tests passed.

The fix has been verified against the current test cases only.

#### BUG-006: Keyword Negation Handling

Severity: Medium

Status: Open

Description:

Keyword retrieval may return incident articles when the corresponding keywords appear in negated statements.

For example, a statement that there is no widespread outage may still retrieve the platform outage article.

Planned resolution:

Improve contextual retrieval or introduce semantic retrieval techniques.

### Additional Observations

- Some AI summaries include unnecessary sender-name discrepancies.
- AI-recommended teams may differ from deterministic routing assignments.
- Internal notification send status does not confirm recipient acknowledgement.
- Team assignments and SLA policies are simulated.
- Persistent audit logging has not yet been implemented.

### Phase 6 Summary

- All four supported priorities exercised successfully end-to-end.
- Four regression tests passed.
- One fallback fault injection test passed.
- One priority classification defect fixed.
- Two tracked defects remain open.

Phase 6 functional development is complete.

Production readiness requires additional persistence, deduplication, error recovery, security review, and monitoring.

## Phase 7 — Database Integration and Reliability Testing

### Test Environment

- n8n self-hosted
- MySQL 8.4
- Adminer
- Docker Compose
- DeepSeek API
- Gmail API with OAuth 2.0

### Test Objectives

- Verify persistent email processing records.
- Verify database-backed processing ownership.
- Prevent duplicate email processing across separate executions.
- Verify Gmail draft persistence.
- Verify internal notification persistence.
- Validate audit logging.
- Verify automatic workflow execution error handling.

### Integration Test Results

| Test ID | Scenario | Result |
|---|---|---|
| DB-TEST-001 | Database connectivity and record persistence | PASS |
| TEST-013 | Previously claimed email detection | PASS |
| TEST-014 | New email processing claim | PASS |
| TEST-015 | Standard email end-to-end processing | PASS |
| TEST-016 | Urgent notification processing | INTERRUPTED |
| TEST-017 | Duplicate email processing | PASS |
| TEST-018 | Invalid AI output integration test | FAIL — incorrect workflow connection |
| TEST-019 | Automatic execution failure handling | PASS |
| TEST-020 | Urgent notification processing retest | PASS |
| TEST-021 | Invalid AI output integration retest | PASS |

### TEST-015 — Standard Email Processing

Observed results:

- Category: Account Support
- Priority: Medium
- Assigned team: Account Support Team
- Assigned queue: standard_support_queue
- Draft identifier persisted: Yes
- Notification required: No
- Notification sent: No
- Attempt count: 1
- Final status: awaiting_human_review
- Processing verification: Passed

Audit logging was verified through an SQL query.

Recorded event:

```text
PROCESSING_COMPLETED
final_verification
INFO
```

Result: PASS — core workflow and audit persistence.

### TEST-016 — Interrupted Urgent Notification

The workflow successfully created a Gmail draft, persisted the draft identifier and claimed the notification record.

However, the notification verification query returned no output, preventing the remaining workflow from executing.

Observed database states:

- Email processing: draft_created
- Notification: sending
- Notification attempt count: 1

The interrupted record was retained for investigation rather than automatically retried.

Result: INTERRUPTED.

### TEST-017 — Duplicate Email Processing

The previously registered TEST-016 email was processed through the workflow again.

Three duplicate-skip audit records were observed.

Results:

- Original processing attempt count remained 1.
- Original processing state was preserved.
- Duplicate processing was blocked.
- DUPLICATE_SKIPPED audit events were persisted.

Result: PASS — database-backed deduplication.

### TEST-018 — Invalid AI Output Integration Test

The workflow correctly detected invalid AI output.

However, the validation failure branch was incorrectly connected to the routing failure branch, causing an unexecuted-node expression error.

The incorrect workflow connections were corrected.

Result: FAIL — workflow configuration defect.

Retested using TEST-021.

### TEST-019 — Global Error Handling

A temporary Code node intentionally threw an execution error during automatic Gmail-triggered processing.

The configured Error Trigger workflow updated the corresponding database record.

Observed results:

- Final status: manual_review_required
- Failure stage: Simulate Execution Failure
- Error message: TEST-019: Simulated workflow execution failure
- Draft identifier: NULL
- Attempt count: 1

Result: PASS.

### TEST-020 — Urgent Notification Retest

Observed results:

- Category: System Incident
- Priority: Urgent
- Assigned team: Incident Response Team
- Assigned queue: urgent_incident_queue
- Draft identifier persisted: Yes
- Notification required: Yes
- Notification sent: Yes
- Attempt count: 1
- Final status: awaiting_human_review
- Processing verification: Passed

The workflow successfully reached its final database verification stage after notification processing.

Result: PASS — core urgent notification workflow.

### TEST-021 — Invalid AI Output Retest

Invalid structured AI output was intentionally injected into the workflow.

The validation rules detected invalid fields, unsupported categories, unsupported priority levels and invalid knowledge references.

Observed database results:

- Status: validation_failed
- Validation passed: False
- Draft identifier: NULL
- Failure stage: ai_validation
- Validation errors persisted: Yes

Result: PASS — validation failure state persistence.

### Defect Register

| Defect | Description | Status |
|---|---|---|
| BUG-004 | Duplicate Gmail drafts during repeated processing | Mitigated through database-backed deduplication |
| BUG-005 | High-priority incidents classified as Urgent | Corrected in tested scenarios |
| BUG-006 | Keyword retrieval does not fully understand negation | Known limitation |
| BUG-007 | MySQL node did not expose affectedRows | Resolved using claim-token verification |
| BUG-008 | SQL parameter ordering mismatch | Corrected |
| BUG-009 | Notification verification query returned no data | Successful retest; exact root cause not fully established |
| BUG-010 | Validation failure branch connected to routing failure branch | Corrected and retested |

### Verification Limitations

- Final Gmail mailbox checks were not independently documented for every integration test.
- TEST-020 reached final database verification, but direct recipient-side delivery evidence was not recorded in this report.
- TEST-021 validation failure persistence was confirmed, but the audit event was not independently verified.
- TEST-016 remains an interrupted operation requiring manual reconciliation.
- Concurrent execution stress testing was not performed.
- Exactly-once external Gmail delivery is not guaranteed.
- Tests were performed using a limited set of synthetic emails.

### Conclusion

The five primary integration scenarios passed their core acceptance criteria:

1. Standard email processing.
2. Urgent notification processing.
3. Database-backed email deduplication.
4. Invalid AI output rejection.
5. Global execution failure handling.

The project demonstrates a functional AI-powered email automation MVP with persistent processing states, human oversight, database-backed deduplication and exception handling.

The system is suitable for portfolio demonstration but requires additional security, reliability and operational testing before production deployment.