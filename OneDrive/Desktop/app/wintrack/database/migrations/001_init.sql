-- ============================================================================
-- WinTrack initial schema — migration 001
-- Covers the data foundations for guide commits:
--   06 users/auth, 08 profiles, 09 achievements, 13 evidence,
--   15 skills, 18-21 reports/highlights, 24 sharing, 26 settings.
--
-- PostgreSQL 14+ (gen_random_uuid() is built in).
-- The migration runner wraps this file in a transaction; do not add
-- BEGIN/COMMIT statements here.
-- ============================================================================

-- Reusable updated_at trigger ------------------------------------------------
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Users (authentication only; career context lives in profiles) --------------
CREATE TABLE users (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name          text NOT NULL,
  email         text NOT NULL,
  password_hash text NOT NULL,
  is_active     boolean NOT NULL DEFAULT true,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT users_email_format CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);
-- Case-insensitive unique email without requiring the citext extension.
CREATE UNIQUE INDEX uq_users_email_lower ON users (lower(email));

CREATE TRIGGER trg_users_updated
  BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Profiles (Commit 08) -------------------------------------------------------
CREATE TABLE profiles (
  user_id       uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  display_name  text,
  avatar_url    text,
  user_type     text NOT NULL DEFAULT 'student'
                  CHECK (user_type IN ('student', 'professional')),
  education     text,
  institution   text,
  role_title    text,
  organization  text,
  career_context text,
  bio           text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_profiles_updated
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Skills (Commit 15) ---------------------------------------------------------
CREATE TABLE skills (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name       text NOT NULL UNIQUE,
  is_builtin boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Achievements (Commits 09, 11-12, 16-17) ------------------------------------
CREATE TABLE achievements (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id        uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title           text NOT NULL,
  description     text,
  achievement_date date NOT NULL DEFAULT current_date,
  category        text NOT NULL DEFAULT 'Other'
                    CHECK (category IN (
                      'Academic', 'Technical', 'Professional', 'Projects',
                      'Certifications', 'Leadership', 'Awards',
                      'Extracurricular', 'Other'
                    )),
  organization    text,
  outcomes        text,
  metrics         jsonb NOT NULL DEFAULT '{}'::jsonb,
  status          text NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active', 'archived')),
  archived_at     timestamptz,
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT achievements_title_not_blank CHECK (length(btrim(title)) > 0)
);

CREATE INDEX idx_achievements_owner_date
  ON achievements (owner_id, achievement_date DESC);
CREATE INDEX idx_achievements_owner_category
  ON achievements (owner_id, category);
CREATE INDEX idx_achievements_owner_status
  ON achievements (owner_id, status);
CREATE INDEX idx_achievements_owner_org
  ON achievements (owner_id, organization);

CREATE TRIGGER trg_achievements_updated
  BEFORE UPDATE ON achievements
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Achievement <-> Skill many-to-many -----------------------------------------
CREATE TABLE achievement_skills (
  achievement_id uuid NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
  skill_id       uuid NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
  created_at     timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (achievement_id, skill_id)
);
CREATE INDEX idx_achievement_skills_skill
  ON achievement_skills (skill_id);

-- Evidence metadata (Commit 13-14, 23). Files live in secure storage;
-- PostgreSQL stores metadata and access references, never file blobs. --------
CREATE TABLE evidence (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  achievement_id   uuid NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
  owner_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  file_name        text NOT NULL,
  file_type        text NOT NULL,
  file_size_bytes  bigint NOT NULL CHECK (file_size_bytes >= 0),
  storage_key      text NOT NULL,
  status           text NOT NULL DEFAULT 'not_reviewed'
                     CHECK (status IN ('not_reviewed', 'reviewed', 'needs_attention')),
  reviewer_notes   text,
  uploaded_at      timestamptz NOT NULL DEFAULT now(),
  updated_at       timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_evidence_owner ON evidence (owner_id);
CREATE INDEX idx_evidence_achievement ON evidence (achievement_id);
CREATE INDEX idx_evidence_status ON evidence (status);

CREATE TRIGGER trg_evidence_updated
  BEFORE UPDATE ON evidence
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Reports (Commits 18-21) ----------------------------------------------------
CREATE TABLE reports (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  report_type  text NOT NULL
                 CHECK (report_type IN ('quarterly_appraisal', 'resume_highlights')),
  title        text NOT NULL,
  year         integer NOT NULL CHECK (year BETWEEN 2000 AND 2100),
  quarter      smallint CHECK (quarter BETWEEN 1 AND 4),
  period_start date,
  period_end   date,
  content      jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_reports_owner_period
  ON reports (owner_id, year DESC, quarter);

CREATE TRIGGER trg_reports_updated
  BEFORE UPDATE ON reports
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Which source achievements were included in a generated report --------------
CREATE TABLE report_achievements (
  report_id      uuid NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
  achievement_id uuid NOT NULL REFERENCES achievements(id) ON DELETE CASCADE,
  PRIMARY KEY (report_id, achievement_id)
);

-- Editable resume bullet highlights (Commit 20) ------------------------------
CREATE TABLE resume_highlights (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  report_id      uuid REFERENCES reports(id) ON DELETE CASCADE,
  owner_id       uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  achievement_id uuid REFERENCES achievements(id) ON DELETE SET NULL,
  content        text NOT NULL,
  sort_order     integer NOT NULL DEFAULT 0,
  selected       boolean NOT NULL DEFAULT true,
  created_at     timestamptz NOT NULL DEFAULT now(),
  updated_at     timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT highlight_not_blank CHECK (length(btrim(content)) > 0)
);

CREATE INDEX idx_highlights_owner
  ON resume_highlights (owner_id, sort_order);

CREATE TRIGGER trg_highlights_updated
  BEFORE UPDATE ON resume_highlights
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Per-user settings (Commit 26) ----------------------------------------------
CREATE TABLE user_settings (
  user_id       uuid PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  theme_mode    text NOT NULL DEFAULT 'system'
                  CHECK (theme_mode IN ('system', 'light', 'dark')),
  notifications jsonb NOT NULL DEFAULT
                  '{"quarterlyReminders": true, "evidenceReminders": true}'::jsonb,
  privacy       jsonb NOT NULL DEFAULT
                  '{"profilePublic": false, "shareAchievements": false}'::jsonb,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_user_settings_updated
  BEFORE UPDATE ON user_settings
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Opt-in sharing links (Commit 24) -------------------------------------------
CREATE TABLE sharing_links (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id       uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  achievement_id uuid REFERENCES achievements(id) ON DELETE CASCADE,
  token          text NOT NULL UNIQUE,
  scope          text NOT NULL DEFAULT 'summary'
                   CHECK (scope IN ('summary', 'full')),
  revoked        boolean NOT NULL DEFAULT false,
  expires_at     timestamptz,
  created_at     timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_sharing_owner ON sharing_links (owner_id);
