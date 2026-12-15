ALTER TABLE email_processing
ADD COLUMN claim_token VARCHAR(255) NULL
AFTER attempt_count;