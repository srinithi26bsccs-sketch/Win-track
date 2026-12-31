-- ============================================================================
-- WinTrack seed data — migration 002
-- Built-in skill library examples from guide Commit 15.
-- Idempotent: safe to run more than once.
-- ============================================================================

INSERT INTO skills (name, is_builtin) VALUES
  ('Programming',        true),
  ('Communication',      true),
  ('Leadership',         true),
  ('Teamwork',           true),
  ('Research',           true),
  ('Problem Solving',    true),
  ('Data Analysis',      true),
  ('Project Management', true),
  ('Public Speaking',    true),
  ('Critical Thinking',  true),
  ('Creativity',         true),
  ('Time Management',    true)
ON CONFLICT (name) DO NOTHING;
