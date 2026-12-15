ALTER TABLE notification_logs
ADD COLUMN claim_token VARCHAR(255) NULL
AFTER attempt_count;