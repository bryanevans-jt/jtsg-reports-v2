-- Intake Forms report type: Drive folder key + submission history

-- Default Drive folder ID for .Intake Forms
UPDATE admin_config
SET drive_folders = drive_folders || '{"intake_forms": "1LDgqC9X3sT_q_9lU2uD4lMWNWv91XNFt"}'::jsonb
WHERE NOT (drive_folders ? 'intake_forms');

-- ============================================
-- INTAKE FORM SUBMISSIONS (history)
-- ============================================

CREATE TABLE IF NOT EXISTS intake_form_submissions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  date DATE NOT NULL,
  client_name TEXT NOT NULL,
  service TEXT NOT NULL,
  specialist_name TEXT NOT NULL,
  file_name TEXT NOT NULL,
  drive_file_id TEXT,
  user_email TEXT NOT NULL,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_intake_form_submissions_date ON intake_form_submissions(date);
CREATE INDEX IF NOT EXISTS idx_intake_form_submissions_client ON intake_form_submissions(client_name);
CREATE INDEX IF NOT EXISTS idx_intake_form_submissions_service ON intake_form_submissions(service);
CREATE INDEX IF NOT EXISTS idx_intake_form_submissions_submitted_at ON intake_form_submissions(submitted_at);

ALTER TABLE intake_form_submissions ENABLE ROW LEVEL SECURITY;

-- Org users can insert; admins can read (same pattern as vpr_submissions)
DROP POLICY IF EXISTS "Org users can insert intake forms" ON intake_form_submissions;
CREATE POLICY "Org users can insert intake forms"
  ON intake_form_submissions FOR INSERT
  WITH CHECK (is_report_org_user());

DROP POLICY IF EXISTS "Admins can read intake forms" ON intake_form_submissions;
CREATE POLICY "Admins can read intake forms"
  ON intake_form_submissions FOR SELECT
  USING (is_report_admin_user());

-- Allow intakeForms in report_jobs if used later (non-breaking widen of check)
ALTER TABLE report_jobs DROP CONSTRAINT IF EXISTS report_jobs_report_type_check;
ALTER TABLE report_jobs
  ADD CONSTRAINT report_jobs_report_type_check
  CHECK (report_type IN ('seMonthly', 'vpr', 'jtsgvmr', 'evf', 'jtsgtsvs', 'intakeForms'));
