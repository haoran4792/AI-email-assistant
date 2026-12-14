# AI Email Assistant

An AI-powered customer support email automation system built with n8n, DeepSeek, Gmail API, and JavaScript.

The system automatically analyses incoming customer emails, retrieves relevant knowledge, generates reply drafts, assigns support teams, calculates SLA targets, and sends internal notifications for high-priority incidents.

All customer-facing replies require human review before being sent.

## Project Objectives

- Automate repetitive customer support email processing.
- Improve email classification and prioritisation.
- Generate knowledge-grounded customer reply drafts.
- Reduce manual triage and routing effort.
- Support human-in-the-loop AI workflows.
- Improve reliability through validation and testing.

## Technology Stack

| Technology | Purpose |
|---|---|
| n8n | Workflow automation and orchestration |
| DeepSeek | AI-powered email analysis |
| JavaScript | Data processing and business logic |
| Gmail API | Email retrieval, draft creation and internal notifications |
| OAuth 2.0 | Gmail authentication |
| Docker | Containerised development environment |
| JSON | Knowledge base and test fixtures |
| Git and GitHub | Version control |

## Core Features

### 1. Email Processing

- Retrieve incoming emails through Gmail API.
- Extract and normalise email information.
- Validate required fields and email addresses.
- Preserve original Gmail message and thread identifiers.

### 2. Retrieval-Augmented Generation (RAG)

- Load a local JSON-based support knowledge base.
- Retrieve relevant articles using keyword-based relevance scoring.
- Provide retrieved knowledge as context for AI analysis.
- Track knowledge references and knowledge usage.
- Support emails without matching knowledge articles.

### 3. AI Email Analysis

The AI model generates structured information including:

- Email category
- Priority
- Sentiment
- Language
- Incident summary
- Recommended internal action
- Knowledge references
- Customer reply subject
- Customer reply body
- Human review requirement

Supported categories:

- Account Support
- Technical Support
- Billing Support
- System Incident
- Account Security
- General Inquiry

### 4. AI Output Validation and Guardrails

- Validate required output fields.
- Enforce supported categories and priorities.
- Verify knowledge references against retrieved articles.
- Validate knowledge usage consistency.
- Enforce mandatory human review.
- Detect internal knowledge identifiers exposed in customer replies.
- Block invalid AI outputs from draft creation.

Prompt-level safeguards also discourage:

- Unsupported business promises.
- Invented company policies.
- Requests for passwords or verification codes.
- Unverified incident recovery times.
- Instructions embedded in untrusted customer emails.

These safeguards reduce risk but do not guarantee complete AI safety.

### 5. Gmail Integration

- Authenticate using OAuth 2.0.
- Retrieve incoming customer emails.
- Create AI-generated reply drafts.
- Preserve original conversation threads.
- Require human review before customer replies are sent.

The workflow does not automatically send customer-facing replies.

### 6. Priority-Based Routing

Emails are classified according to business impact, affected users, service availability, security risk, and time sensitivity.

| Priority | Response Target | Assigned Queue | Notification |
|---|---|---|---|
| Low | 48 hours | general_queue | No |
| Medium | 24 hours | standard_support_queue | No |
| High | 4 hours | priority_support_queue | Yes |
| Urgent | 30 minutes | urgent_incident_queue | Yes |

These are simulated SLA policies for demonstration purposes.

### 7. Support Team Assignment

| Category | Assigned Team |
|---|---|
| Account Support | Account Support Team |
| Technical Support | Technical Support Team |
| Billing Support | Finance Team |
| System Incident | Incident Response Team |
| Account Security | Security Team |
| General Inquiry | Customer Success Team |

Team and queue assignments are represented as structured workflow data.

### 8. SLA Calculation

- Calculate response deadlines using configured priority policies.
- Generate UTC timestamps.
- Include response targets and deadlines in internal notifications.

The current implementation uses calendar time and the Gmail message date.

### 9. Automated Internal Notifications

High-priority and urgent emails generate internal notifications containing:

- Incident category and priority
- Assigned support team
- Assigned queue
- AI-generated incident summary
- Recommended internal action
- SLA target and deadline
- Gmail conversation link
- Human review reminder

Notifications are sent to a configured internal test mailbox.

The workflow records Gmail message identifiers and send status.

### 10. Failure Handling

- Block invalid AI outputs.
- Detect unsupported routing priorities.
- Route unexpected priority values to a fallback branch.
- Generate structured failure information.
- Mark failed items for manual intervention.

## Workflow Architecture

```mermaid
flowchart TD
    A[Gmail Trigger] --> B[Extract Gmail Data]
    B --> C[Validate and Normalize Email]
    C --> D[Load Knowledge Base]
    D --> E[Parse Knowledge Base]
    E --> F[Retrieve Relevant Knowledge]
    F --> G[AI Email Analysis]
    G --> H[Validate AI Output]
    H --> I{Validation Passed?}

    I -->|No| J[Handle Validation Failure]
    I -->|Yes| K[Prepare Email Draft]

    K --> L[Create Gmail Draft]
    L --> M[Prepare Routing Data]
    M --> N[Assign Support Team]
    N --> O{Priority Router}

    O -->|Low or Medium| P[Complete Standard Routing]
    O -->|High or Urgent| Q[Prepare Internal Notification]
    Q --> R[Send Internal Notification]
    R --> S[Record Notification Result]

    O -->|Fallback| T[Handle Routing Failure]

    P --> U[Awaiting Human Review]
    S --> U
```

## Knowledge Base

The demonstration knowledge base contains five support articles:

| Reference | Topic |
|---|---|
| KB-001 | Account login issues |
| KB-002 | CSV upload failures |
| KB-003 | Billing and payment issues |
| KB-004 | Platform outages |
| KB-005 | Suspicious account activity |

Knowledge retrieval currently uses keyword matching rather than vector embeddings.

## Project Structure

```text
ai-email-assistant/
├── knowledge-base/
│   └── support-faq.json
├── workflows/
│   ├── email-processing.json
│   └── gmail-email-processing.json
├── tests/
│   ├── email-test-cases.json
│   └── test-report.md
├── docker-compose.yml
├── .gitignore
└── README.md
```

## Getting Started

### Prerequisites

- Docker Desktop
- Git
- DeepSeek API credentials
- Google Cloud project with Gmail API enabled
- Gmail OAuth 2.0 credentials

### Start n8n

```bash
docker compose up -d
```

Open:

```text
http://localhost:5678
```

### Configure the Workflow

1. Import the workflow JSON file into n8n.
2. Configure the DeepSeek credentials.
3. Configure Gmail OAuth 2.0 credentials.
4. Verify the knowledge base file path.
5. Configure an internal test notification recipient.
6. Use synthetic test emails for manual testing.

Never commit API keys, OAuth secrets, access tokens, or personal email data.

Keep the Gmail workflow unpublished until duplicate processing protection has been implemented.

## Testing

Testing includes:

- Functional testing
- Gmail integration testing
- Knowledge retrieval testing
- Structured output validation
- Priority classification testing
- End-to-end workflow testing
- Regression testing
- Fault injection testing

### Phase 6 Test Results

| Test ID | Scenario | Result |
|---|---|---|
| TEST-007 | Platform outage | PASS |
| TEST-008 | Routine CSV upload failure | PASS |
| TEST-009 | Business partnership inquiry | PASS |
| TEST-010 | Significant departmental disruption | Initial failure; AI retest passed |
| TEST-011 | Invalid routing priority | PASS |
| TEST-012 | Multiple employee login failures | PASS |

All four supported priorities have been successfully exercised through end-to-end routing tests.

Following a priority classification prompt improvement, four regression cases passed.

An independent High-priority scenario also passed end-to-end testing.

Detailed results are available in `tests/test-report.md`.

## Security and Responsible AI

- Human approval is required for customer-facing replies.
- Customer emails are treated as untrusted input.
- AI-generated information must be verified before operational action.
- Invalid outputs are blocked from draft creation.
- Internal notifications are restricted to a configured test recipient.
- Credentials are managed separately from workflow source files.

Only synthetic or appropriately authorised data should be processed.

## Current Limitations

- Duplicate email processing protection is not yet implemented.
- Reprocessing may create duplicate drafts or notifications.
- Processing records are not stored in a persistent application database.
- Knowledge retrieval uses basic keyword matching.
- Keyword matching does not reliably understand negation.
- AI classification remains probabilistic.
- Some AI summaries contain unnecessary identity-related observations.
- The workflow currently assumes single-email processing.
- SLA calculations do not account for business hours or holidays.
- Support team and queue assignments are simulated.
- Gmail send status does not prove recipient delivery or acknowledgement.
- Internal notifications depend on successful draft creation.
- Fallback routing does not capture every upstream workflow error.

## Development Roadmap

- [x] Phase 1: Project and Docker environment setup
- [x] Phase 2: Email processing workflow
- [x] Phase 3: DeepSeek AI integration
- [x] Phase 4: RAG and AI output guardrails
- [x] Phase 5: Gmail integration and draft creation
- [x] Phase 6: Priority routing and internal notifications
- [ ] Phase 7: Persistence, deduplication and reliability
- [ ] Phase 8: Demonstration and deployment documentation

## Author

Haoran Zhang

Computer Science graduate, RMIT University.

This project demonstrates practical AI automation, API integration, workflow engineering, software testing, and responsible AI implementation.