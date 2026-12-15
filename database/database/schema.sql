-- AI Email Assistant
-- Database Schema
-- MySQL 8.4
-- Phase 7: Persistence and Reliability

USE ai_email_assistant;

-- ==========================================
-- Table 1: Email Processing
-- ==========================================

CREATE TABLE IF NOT EXISTS email_processing (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    email_id VARCHAR(255) NOT NULL,
    thread_id VARCHAR(255) NOT NULL,
    message_id VARCHAR(512),

    sender VARCHAR(320),
    subject VARCHAR(998),

    category VARCHAR(50),
    priority ENUM(
        'Low',
        'Medium',
        'High',
        'Urgent'
    ),

    status ENUM(
        'received',
        'processing',
        'analysis_completed',
        'validation_failed',
        'draft_creating',
        'draft_created',
        'notification_sending',
        'notification_sent',
        'awaiting_human_review',
        'failed',
        'manual_review_required'
    ) NOT NULL DEFAULT 'received',

    draft_id VARCHAR(255),
    draft_message_id VARCHAR(255),

    assigned_team VARCHAR(100),
    assigned_queue VARCHAR(100),

    sla_target_minutes INT UNSIGNED,
    sla_deadline DATETIME(3),

    knowledge_references JSON,

    validation_passed BOOLEAN,
    requires_human_review BOOLEAN NOT NULL DEFAULT TRUE,

    notification_required BOOLEAN,
    notification_sent BOOLEAN NOT NULL DEFAULT FALSE,

    attempt_count INT UNSIGNED NOT NULL DEFAULT 0,

    last_error TEXT,
    failure_stage VARCHAR(100),

    received_at DATETIME(3),
    processing_started_at DATETIME(3),
    completed_at DATETIME(3),

    created_at DATETIME(3) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(3),

    updated_at DATETIME(3) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),

    CONSTRAINT uq_email_id UNIQUE (email_id),

    INDEX idx_email_status (status),
    INDEX idx_email_priority (priority),
    INDEX idx_email_thread_id (thread_id),
    INDEX idx_email_created_at (created_at),
    INDEX idx_email_sla_deadline (sla_deadline)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_bin;


-- ==========================================
-- Table 2: Notification Logs
-- ==========================================

CREATE TABLE IF NOT EXISTS notification_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    processing_id BIGINT UNSIGNED NOT NULL,

    notification_type VARCHAR(50) NOT NULL,

    notification_level ENUM(
        'high',
        'urgent'
    ) NOT NULL,

    channel VARCHAR(50) NOT NULL
        DEFAULT 'internal_email',

    target_team VARCHAR(100),
    recipient VARCHAR(320),

    notification_subject VARCHAR(998),

    notification_message_id VARCHAR(255),
    notification_thread_id VARCHAR(255),

    status ENUM(
        'pending',
        'sending',
        'sent',
        'failed',
        'unknown'
    ) NOT NULL DEFAULT 'pending',

    attempt_count INT UNSIGNED NOT NULL DEFAULT 0,

    error_message TEXT,

    sent_at DATETIME(3),

    created_at DATETIME(3) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(3),

    updated_at DATETIME(3) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),

    CONSTRAINT fk_notification_email
        FOREIGN KEY (processing_id)
        REFERENCES email_processing(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_email_notification
        UNIQUE (processing_id, notification_type),

    INDEX idx_notification_status (status),
    INDEX idx_notification_created_at (created_at)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_bin;


-- ==========================================
-- Table 3: Audit Logs
-- ==========================================

CREATE TABLE IF NOT EXISTS audit_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    processing_id BIGINT UNSIGNED NOT NULL,

    event_type VARCHAR(100) NOT NULL,
    stage VARCHAR(100) NOT NULL,

    severity ENUM(
        'INFO',
        'WARNING',
        'ERROR'
    ) NOT NULL DEFAULT 'INFO',

    message TEXT NOT NULL,

    details JSON,

    execution_id VARCHAR(255),

    created_at DATETIME(3) NOT NULL
        DEFAULT CURRENT_TIMESTAMP(3),

    CONSTRAINT fk_audit_email
        FOREIGN KEY (processing_id)
        REFERENCES email_processing(id)
        ON DELETE RESTRICT,

    INDEX idx_audit_processing_id (processing_id),
    INDEX idx_audit_event_type (event_type),
    INDEX idx_audit_severity (severity),
    INDEX idx_audit_created_at (created_at)

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_bin;