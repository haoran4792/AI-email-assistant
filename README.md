# AI-email-assistant
AI-powered email automation assistant using n8n and LLMs
# AI Email Assistant

An AI-powered email automation assistant designed to streamline email management, customer service, and technical support workflows.

## Project Overview

AI Email Assistant aims to reduce repetitive manual work by using large language models (LLMs) and workflow automation to analyse incoming emails, identify customer needs, and generate professional email responses.

The project focuses on practical business applications, including IT support, customer service, and general email management.

## Planned Features

- Automatic email retrieval from Gmail
- AI-powered email classification
- Email summarisation
- Priority and urgency detection
- Knowledge-based response generation
- Automatic email draft creation
- Human-in-the-loop review before sending
- Email processing logs and tracking
- Multilingual email support
- Error handling and workflow testing

## Technology Stack

| Technology | Purpose |
|---|---|
| n8n | Workflow automation |
| Docker | Containerised deployment |
| Docker Compose | Environment configuration |
| LLM API | Email analysis and response generation |
| Gmail API | Email retrieval and draft creation |
| Google Sheets | Email processing logs |
| JavaScript | Custom workflow logic |
| GitHub | Version control and documentation |

## Planned Workflow

1. Receive an incoming email.
2. Extract the email content.
3. Classify the email and determine its priority.
4. Generate a concise summary.
5. Retrieve relevant information from a knowledge base.
6. Generate an appropriate email response.
7. Save the response as a Gmail draft.
8. Record the processing result.
9. Allow human review before sending.

## Getting Started

### Prerequisites

- Docker Desktop
- Docker Compose
- Git

### Installation

Clone this repository and navigate to the project directory.

Start the application using:

```bash
docker compose up -d
```

Access the n8n interface at:

http://localhost:5678

To stop the application:

```bash
docker compose stop
```

## Security and Privacy

- API keys and credentials must not be committed to the repository.
- Email responses require human approval before being sent.
- Sensitive customer information should be protected.
- AI-generated responses should be reviewed for accuracy.

## Project Status

Currently under active development.

## Author

Haoran Zhang