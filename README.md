# AI Email Assistant

An AI-powered customer support email automation system built with n8n, DeepSeek, Gmail API, MySQL and Docker.

The system automatically analyses incoming emails, retrieves relevant knowledge, generates customer reply drafts, assigns support teams, prioritises incidents and sends internal notifications while maintaining human oversight and database-backed processing records.

## Key Features

- **Email Automation:** Gmail integration using OAuth 2.0.
- **AI Email Classification:** Categorises incoming emails and determines priority, sentiment and language.
- **Knowledge Retrieval (RAG):** Retrieves relevant support articles from a local knowledge base using keyword-based relevance scoring.
- **AI Draft Generation:** Generates context-aware customer support responses.
- **AI Guardrails:** Validates structured AI outputs, knowledge references, mandatory fields and human review requirements.
- **Human-in-the-Loop:** Creates Gmail drafts instead of automatically sending customer replies.
- **Priority Routing:** Assigns support teams, queues and simulated SLA response targets.
- **Internal Notifications:** Sends internal email alerts for high-priority and urgent incidents.
- **Email Deduplication:** Uses MySQL records and execution-specific claim tokens to prevent repeated processing across separate workflow executions.
- **Processing State Management:** Persists processing states, draft identifiers and notification results.
- **Audit Logging:** Records successful processing, duplicate detection and handled validation failures.
- **Error Handling:** Captures workflow execution failures and flags affected records for manual review.

## Technology Stack

| Technology | Purpose |
|---|---|
| n8n | Workflow orchestration and automation |
| DeepSeek | Large language model |
| JavaScript | Data transformation, validation and business logic |
| Gmail API | Email retrieval, draft creation and internal notifications |
| OAuth 2.0 | Gmail authentication |
| MySQL 8.4 | Persistent application data |
| SQL | Database queries and processing state management |
| Adminer | Database administration |
| Docker Compose | Containerised local environment |
| JSON | Knowledge base and test fixtures |
| Git and GitHub | Version control |

## System Architecture

```mermaid
flowchart TD
    A[Gmail Trigger] --> B[Extract and Validate Email]
    B --> C[Register Email in MySQL]
    C --> D[Claim Email Processing]
    D --> E{Processing Claimed?}

    E -->|No| F[Skip Duplicate Email]
    F --> G[Audit Log]

    E -->|Yes| H[Retrieve Relevant Knowledge]
    H --> I[DeepSeek AI Analysis]
    I --> J[Validate AI Output]
    J --> K{Validation Passed?}

    K -->|No| L[Record Validation Failure]
    L --> G

    K -->|Yes| M[Save AI Analysis]
    M --> N[Verify Draft Permission]
    N --> O[Create Gmail Draft]
    O --> P[Persist and Verify Draft]
    P --> Q[Assign Support Team]
    Q --> R{Priority Router}

    R -->|Low or Medium| S[Standard Routing]
    R -->|High or Urgent| T[Claim Notification]
    T --> U[Send Internal Notification]
    U --> V[Persist Notification Result]

    S --> W[Save Processing Result]
    V --> W
    W --> X[Verify Final State]
    X --> G

    R -->|Fallback| Y[Record Routing Failure]
    Y --> G

    Z[Error Trigger] --> AA[Mark Record for Manual Review]
```

## Email Classification

The AI classifies incoming emails into six supported categories.

| Category | Assigned Team |
|---|---|
| Account Support | Account Support Team |
| Technical Support | Technical Support Team |
| Billing Support | Finance Team |
| System Incident | Incident Response Team |
| Account Security | Security Team |
| General Inquiry | Customer Success Team |

## Priority and SLA Policies

| Priority | Response Target | Internal Notification |
|---|---:|---|
| Low | 48 hours | No |
| Medium | 24 hours | No |
| High | 4 hours | Yes |
| Urgent | 30 minutes | Yes |

These are simulated business policies for demonstration purposes. Response targets use calendar time rather than business hours.

## Knowledge Retrieval

The system implements a lightweight retrieval-augmented generation pipeline.

1. Load the local JSON knowledge base.
2. Match keywords against the incoming email.
3. Calculate article relevance scores.
4. Retrieve up to three relevant articles.
5. Include the retrieved knowledge in the AI prompt.
6. Validate AI-generated knowledge references.

The demonstration knowledge base covers account access, CSV uploads, billing, platform incidents and account security.

When no relevant article is found, the AI is instructed not to invent company-specific policies or procedures.

## AI Safety and Guardrails

The system validates:

- Mandatory structured output fields.
- Supported email categories.
- Supported priority levels.
- Knowledge reference validity.
- Knowledge usage consistency.
- Mandatory human review.
- Exposure of internal knowledge identifiers.

Invalid AI outputs are blocked from customer draft creation and recorded in the database.

The AI prompt also instructs the model to treat incoming email content as untrusted input and avoid requesting passwords, verification codes or full payment card details.

All customer replies require human review.

## Database Design

The application uses a dedicated MySQL database separate from n8n's internal database.

### email_processing

Stores email identifiers, processing states, AI classification results, claim tokens, Gmail draft identifiers, support assignments, SLA targets and failure information.

### notification_logs

Stores internal notification records, delivery states, claim tokens, attempt counts and Gmail notification identifiers.

### audit_logs

Stores processing events, workflow stages, severity levels, execution identifiers and event details.

## Processing Lifecycle

```text
received
    |
processing
    |
analysis_completed
    |
draft_creating
    |
draft_created
    |
awaiting_human_review
```

Alternative states include:

- validation_failed
- manual_review_required

Duplicate executions are skipped without replacing the original processing state.

## Deduplication and Reliability

The system uses unique email identifiers, conditional SQL updates and execution-specific claim tokens to control processing ownership.

Before creating a Gmail draft or sending an internal notification, the workflow verifies the corresponding database state.

External Gmail operations are not automatically retried when their outcomes are uncertain. Interrupted operations require manual reconciliation to reduce the risk of duplicate side effects.

## Error Handling

A dedicated n8n Error Trigger workflow captures automatic workflow execution failures.

The error handler records:

- Failed workflow stage.
- Execution error message.
- Manual review status.

Handled AI validation and routing failures have separate processing paths.

## Project Structure

```text
ai-email-assistant/
├── database/
│   ├── schema.sql
│   ├── 002_add_claim_token.sql
│   └── 003_add_notification_claim_token.sql
├── knowledge-base/
│   └── support-faq.json
├── workflows/
│   ├── email-processing.json
│   ├── gmail-email-processing.json
│   └── error-handler.json
├── tests/
│   ├── email-test-cases.json
│   └── test-report.md
├── .env.example
├── .gitignore
├── docker-compose.yml
└── README.md
```

## Getting Started

### Prerequisites

- Docker Desktop with Docker Compose
- Gmail test account
- Google Cloud project with Gmail API enabled
- Google OAuth 2.0 credentials
- DeepSeek API key

### 1. Configure Environment Variables

Create a local `.env` file based on `.env.example`.

```env
MYSQL_ROOT_PASSWORD=your_root_password
MYSQL_DATABASE=ai_email_assistant
MYSQL_USER=email_assistant
MYSQL_PASSWORD=your_application_password
```

Use strong, unique passwords and never commit the `.env` file.

### 2. Start the Environment

```bash
docker compose up -d
```

### 3. Access Local Services

| Service | Address |
|---|---|
| n8n | http://localhost:5678 |
| Adminer | http://localhost:8080 |
| MySQL | mysql:3306 (Docker internal network) |

### 4. Initialise the Database

For a fresh database, execute the following SQL files in order using Adminer:

```text
database/schema.sql
database/002_add_claim_token.sql
database/003_add_notification_claim_token.sql
```

Each migration should only be applied once.

### 5. Import Workflows

Import the JSON files from the `workflows` directory into n8n.

Configure the Gmail OAuth, DeepSeek and MySQL credentials.

For the MySQL credential, use the Docker service name `mysql` as the database host.

Configure the main Gmail workflow to use the imported error handler. Publish the error handler if required by the installed n8n version.

Replace the internal notification recipient with your own test email address.

### 6. Configure Gmail OAuth

Enable the Gmail API in Google Cloud and configure an OAuth client.

The local redirect URI is:

```text
http://localhost:5678/rest/oauth2-credential/callback
```

Connect the Gmail credential through n8n.

### 7. Test the Workflow

Send a synthetic test email with a subject beginning with `AI-TEST`.

The demonstration Gmail search filter is:

```text
in:inbox subject:AI-TEST -subject:INTERNAL-ALERT
```

Use manual execution for initial testing. Publish the main workflow only when automatic processing is required and the test filters have been verified.

## Testing

The project includes functional testing, regression testing, database verification and fault injection.

| Test Scenario | Core Result |
|---|---|
| Standard customer email processing | Passed |
| Urgent incident processing | Passed |
| Database-backed email deduplication | Passed |
| Invalid AI output rejection | Passed |
| Automatic Gmail trigger | Passed |
| Global execution error handling | Passed |

The tests use synthetic customer emails and simulated business policies.

Detailed test results, defects and verification limitations are documented in `tests/test-report.md`.

## Security and Privacy

- API keys and database passwords are excluded from version control.
- Local web services are bound to localhost.
- MySQL is accessible through the internal Docker network.
- Customer replies are created as drafts.
- Internal alerts use a configured test recipient.
- Incoming email content is treated as untrusted input.
- Synthetic emails are recommended because email content is processed by an external AI provider.

## Known Limitations

- Knowledge retrieval uses keyword matching rather than semantic embeddings.
- Negated keywords may retrieve irrelevant knowledge articles.
- AI classification and generated responses are not guaranteed to be correct.
- Output validation cannot detect every unsafe or inaccurate natural-language statement.
- The workflow currently processes one email at a time.
- Plain-text email processing is supported; HTML-only emails and attachments are not fully supported.
- SLA policies are simulated, and email timestamps may represent the sender's message date rather than actual receipt time.
- Team and queue assignments are database records rather than integrations with a live ticketing platform.
- Database-backed deduplication does not guarantee exactly-once execution of external Gmail operations.
- Interrupted draft or notification operations require manual reconciliation.
- Automatic recovery and advanced retry policies are not implemented.
- The global error handler does not maintain a separate audit event for every execution failure.

## Future Improvements

- Semantic search and vector-based knowledge retrieval.
- Ticketing platform integration.
- Automated reconciliation of interrupted operations.
- Monitoring dashboards and operational metrics.
- Multi-mailbox and batch processing support.
- More comprehensive automated regression tests.

## Author

Haoran Zhang

RMIT Computer Science Graduate

Built as a practical portfolio project demonstrating AI integration, workflow automation, API integration, SQL database management, software testing and reliability engineering.