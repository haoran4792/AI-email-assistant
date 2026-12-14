# AI Email Assistant

An AI-powered customer support email automation system built with n8n, DeepSeek, Gmail API, and Docker.

The project demonstrates how large language models can be integrated into practical business workflows using knowledge retrieval, structured output validation, conditional routing, and human-in-the-loop review.

## Project Overview

Customer support teams often spend significant time reading incoming emails, identifying customer issues, searching internal documentation, and preparing responses.

This project automates these repetitive tasks while maintaining human oversight and preventing unvalidated AI-generated responses from being sent directly to customers.

The system retrieves incoming Gmail messages, analyses customer requests, retrieves relevant knowledge, generates structured AI responses, validates the results, and creates reply drafts for human review.

## Key Features

### Email Processing

- Gmail API integration using OAuth 2.0
- Gmail Trigger for incoming email retrieval
- Email extraction and data normalization
- Input validation and email address validation
- Preservation of Gmail message and thread identifiers
- Support for simulated and Gmail-based email workflows

### AI-Powered Email Analysis

- Customer request classification
- Priority classification
- Sentiment analysis
- Language detection
- Internal email summarization
- Recommended follow-up actions
- AI-generated customer reply drafts
- Structured JSON output

### Retrieval-Augmented Generation (RAG)

- Local JSON-based support knowledge base
- Keyword-based knowledge retrieval
- Relevance scoring and ranking
- Retrieval of up to three relevant knowledge articles
- Knowledge reference tracking
- Fallback handling when no relevant knowledge is found

The current implementation uses lightweight keyword-based retrieval rather than vector embeddings or a vector database.

### AI Guardrails and Validation

- Required field validation
- Category enum validation
- Priority enum validation
- Knowledge reference validation
- Knowledge usage consistency checks
- Mandatory human review
- Internal knowledge ID leakage detection
- Conditional routing for invalid AI outputs
- Prompt-level protection against instruction injection
- Restrictions against unsupported company policies and commitments
- Customer privacy and sensitive information protection

### Gmail Draft Integration

- Create Gmail reply drafts through the Gmail API
- Associate drafts with the original email thread
- Automatically populate recipient, subject, and reply content
- Block invalid AI outputs from draft creation
- Require human review before sending
- No automatic email sending

## Technology Stack

| Technology | Purpose |
| --- | --- |
| n8n | Workflow automation and orchestration |
| DeepSeek | Large language model |
| JavaScript | Data processing and validation |
| Gmail API | Email retrieval and draft creation |
| OAuth 2.0 | Gmail authentication |
| Docker | Containerized deployment |
| Docker Compose | Environment configuration |
| JSON | Knowledge base and structured data |
| Git and GitHub | Version control |
| Markdown | Project documentation |

## System Architecture

```mermaid
flowchart TD
    A[Gmail Trigger] --> B[Extract Gmail Data]
    B --> C[Validate and Normalize Email]
    C --> D[Load Knowledge Base]
    D --> E[Parse Knowledge Base]
    E --> F[Retrieve Relevant Knowledge]
    F --> G[AI Email Analysis]
    H[DeepSeek Chat Model] -.-> G
    I[Structured Output Parser] -.-> G
    G --> J[Validate AI Output]
    J --> K{Check Validation Result}
    K -->|Valid| L[Prepare Email Draft]
    L --> M[Create Gmail Draft]
    M --> N[Human Review in Gmail]
    K -->|Invalid| O[Handle Validation Failure]
```

## Workflow Description

### 1. Email Retrieval

The Gmail Trigger retrieves incoming test emails using OAuth 2.0 authentication.

The current workflow uses a restricted Gmail search filter to limit processing to designated test emails.

### 2. Email Extraction and Normalization

Incoming Gmail data is transformed into a consistent structure containing:

- Email ID
- Thread ID
- Message ID
- Sender
- Customer name
- Subject
- Email body
- Email date
- Processing status

Required fields and sender email addresses are validated before further processing.

### 3. Knowledge Retrieval

The workflow loads a local support knowledge base and compares email content against article keywords.

Relevant articles are ranked by matching keyword count.

The highest-ranked articles are provided to the AI model as additional context.

### 4. AI Email Analysis

DeepSeek analyses the email and retrieved knowledge to generate structured business information and a customer-facing reply draft.

The model is instructed to avoid unsupported claims, unauthorized actions, and unnecessary requests for sensitive information.

### 5. Output Validation

A JavaScript validation layer independently checks the structured AI output.

Invalid categories, priorities, missing fields, unsupported knowledge references, and other validation failures are detected before draft creation.

### 6. Conditional Routing

Valid outputs are routed to the draft preparation process.

Invalid outputs are routed to a validation failure branch for manual intervention.

### 7. Gmail Draft Creation

Validated reply content is used to create a Gmail draft associated with the original email thread.

The workflow does not automatically send emails.

A human reviewer must inspect the draft before sending it.

## Email Classification

The system supports six standardized email categories.

| Category | Description |
| --- | --- |
| Account Support | Login and account access issues |
| Technical Support | Software errors and technical issues |
| Billing Support | Invoices, payments, and refund requests |
| System Incident | Platform outages and service disruptions |
| Account Security | Suspicious activity and account compromise |
| General Inquiry | General questions and partnership requests |

## Priority Classification

| Priority | Description |
| --- | --- |
| Low | General and informational requests |
| Medium | Routine customer support issues |
| High | Significant customer impact |
| Urgent | Critical incidents and security issues |

Priority values are validated against a predefined list.

## Knowledge Base

The project includes five simulated customer support knowledge articles.

| Reference | Category | Topic |
| --- | --- | --- |
| KB-001 | Account Support | Unable to log in |
| KB-002 | Technical Support | CSV file upload failure |
| KB-003 | Billing Support | Incorrect invoice or payment |
| KB-004 | System Incident | Platform unavailable |
| KB-005 | Account Security | Suspicious account activity |

Each article contains:

- Article ID
- Category
- Title
- Search keywords
- Recommended solutions
- Escalation guidance

The knowledge base contains simulated company information for demonstration purposes.

## Structured AI Output

The AI model returns the following structured fields:

```json
{
  "category": "Account Support",
  "priority": "Medium",
  "sentiment": "Neutral",
  "language": "English",
  "summary": "Customer reports a login issue.",
  "requires_human_review": true,
  "knowledge_used": true,
  "knowledge_references": [
    "KB-001"
  ],
  "suggested_action": "Review account access troubleshooting guidance.",
  "reply_subject": "Re: Unable to log in",
  "reply_body": "Hello, thank you for contacting us."
}
```

## Validation Rules

The independent validation layer checks:

1. Valid AI output structure.
2. Required non-empty string fields.
3. Allowed email categories.
4. Allowed priority levels.
5. Valid knowledge references.
6. Knowledge usage consistency.
7. Mandatory human review.
8. Internal knowledge ID exposure in customer replies.

Failed validation prevents the workflow from proceeding to the Gmail draft creation branch.

## Human-in-the-Loop Design

The system follows a draft-only approach.

AI-generated responses are treated as suggestions rather than final business decisions.

The workflow does not automatically:

- Send customer emails
- Approve refunds
- Modify customer accounts
- Reset customer passwords
- Resolve technical incidents
- Perform operational escalation actions

Human reviewers retain responsibility for reviewing responses and performing business operations.

## Project Structure

```text
ai-email-assistant/
├── knowledge-base/
│   └── support-faq.json
├── tests/
│   ├── email-test-cases.json
│   └── test-report.md
├── workflows/
│   ├── email-processing.json
│   └── gmail-email-processing.json
├── .gitignore
├── docker-compose.yml
└── README.md
```

## Getting Started

### Prerequisites

- Docker Desktop
- Docker Compose
- DeepSeek API account
- Google Cloud project
- Gmail account for testing

### 1. Clone the Repository

Clone this repository and open the project directory.

### 2. Start n8n

```bash
docker compose up -d
```

Open n8n in your browser:

```text
http://localhost:5678
```

### 3. Import Workflows

Import the workflow JSON files from the workflows directory.

Available workflows:

- email-processing.json: simulated email processing workflow
- gmail-email-processing.json: Gmail-integrated workflow

### 4. Configure DeepSeek Credentials

Create a DeepSeek credential within n8n using your own API key.

Associate the credential with the DeepSeek Chat Model node.

Do not store API keys in the repository.

### 5. Configure Gmail OAuth

1. Create a Google Cloud project.
2. Enable the Gmail API.
3. Configure the OAuth consent screen.
4. Add a test user when using testing mode.
5. Create a Web Application OAuth client.
6. Configure the following authorized redirect URI:

```text
http://localhost:5678/rest/oauth2-credential/callback
```

7. Enter the OAuth client credentials in n8n.
8. Connect the Gmail test account.
9. Associate the credential with the Gmail Trigger and Gmail Draft nodes.

OAuth testing-mode credentials may require periodic reauthorization.

### 6. Run the Workflow

Use simulated emails or designated Gmail test messages.

The Gmail workflow currently uses the following search filter:

```text
in:inbox subject:AI-TEST
```

For individual test cases, use a more specific subject filter.

Example:

```text
in:inbox subject:AI-TEST-001
```

Review generated drafts manually in Gmail.

Keep the workflow unpublished during development until duplicate processing protection and operational error handling are implemented.

## Testing

The project includes functional testing, Gmail integration testing, regression testing, and fault injection testing.

### Functional and Regression Testing

| Test ID | Scenario | Expected Category | Priority | Result |
| --- | --- | --- | --- | --- |
| TEST-001 | Login failure | Account Support | Medium | PASS |
| TEST-002 | CSV upload failure | Technical Support | Medium | PASS |
| TEST-003 | Duplicate charge and refund | Billing Support | Medium | PASS |
| TEST-004 | Platform outage | System Incident | Urgent | PASS |
| TEST-005 | Suspicious account activity | Account Security | Urgent | PASS |
| TEST-006 | Partnership inquiry | General Inquiry | Low | PASS |

### Fault Injection Testing

The following validation conditions were successfully detected across two fault injection tests:

- Missing required field
- Invalid priority
- Invalid knowledge reference
- Attempted human review bypass
- Internal knowledge ID exposure
- Invalid category

Both fault injection tests were routed to the validation failure branch.

### Gmail Integration Results

- Six Gmail-based end-to-end test scenarios completed
- Gmail draft creation verified
- Original email thread association verified
- Six post-optimization regression scenarios passed
- Five knowledge-supported scenarios retrieved expected articles
- One unsupported scenario correctly returned no knowledge match
- Two urgent scenarios correctly identified
- Mandatory human review retained in all normal test cases

These results represent the selected test dataset and do not establish production-level accuracy or reliability.

See tests/test-report.md for detailed testing information.

## Security and Privacy

- API credentials are managed within n8n.
- Sensitive credentials must not be committed to GitHub.
- Test emails should contain synthetic customer information.
- Customer-facing responses must not expose internal knowledge IDs.
- AI responses are independently validated before draft creation.
- Customer passwords and verification codes must not be requested.
- Email content is processed by an external AI provider.
- Real customer data requires appropriate privacy and security controls.

## Current Limitations

- The workflow is currently designed for single-email processing.
- Knowledge retrieval uses keyword matching rather than semantic search.
- The knowledge base is small and simulated.
- Automated polling has not been fully verified.
- Duplicate email processing prevention is not yet implemented.
- Persistent processing logs are not yet implemented.
- Comprehensive error handling and retry mechanisms are pending.
- Email extraction currently relies on plain-text content.
- Prompt-level guardrails cannot guarantee complete protection against prompt injection or hallucinations.
- AI-generated recommendations may occasionally require correction during human review.
- The current tests use a limited number of synthetic scenarios.
- The system is not intended for unattended production use.

## Development Roadmap

- [x] Phase 1 - Docker and Project Setup
- [x] Phase 2 - Email Processing Workflow
- [x] Phase 3 - DeepSeek AI Integration
- [x] Phase 4 - RAG and AI Guardrails
- [x] Phase 5 - Gmail Integration
- [ ] Phase 6 - Priority Routing and Notifications
- [ ] Phase 7 - Logging, Deduplication and Error Handling
- [ ] Phase 8 - Documentation and Portfolio Demo

## Learning Objectives

This project demonstrates practical experience in:

- Workflow automation
- API integration
- OAuth 2.0 authentication
- Large language model integration
- Prompt engineering
- Retrieval-augmented generation
- Structured data processing
- JavaScript validation
- Business rule implementation
- Conditional workflow routing
- Software testing and regression testing
- Human-in-the-loop AI system design
- Docker-based deployment
- Git version control

## Author

Haoran Zhang

RMIT University - Computer Science Graduate

This project was developed as a personal portfolio project to explore practical AI automation and customer support workflows.