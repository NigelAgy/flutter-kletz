gy76-- migrations/001_init.sql
-- Initial schema for the app matches ERD
-- Requires PostGIS and pgcrypto
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS postgis;

-- -----------------------
-- table: "user"
-- -----------------------
CREATE TABLE IF NOT EXISTS "user" (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  username varchar(255) NOT NULL,
  email varchar(320),
  total_points integer NOT NULL DEFAULT 0
);

-- -----------------------
-- table: challenge
-- -----------------------
CREATE TABLE IF NOT EXISTS challenge (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title varchar(255) NOT NULL,
  description text,
  points integer NOT NULL DEFAULT 0,
  difficulty varchar(50),
  category varchar(100)
);

-- -----------------------
-- table: user_challenge
-- -----------------------
CREATE TABLE IF NOT EXISTS user_challenge (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  challenge_id uuid NOT NULL,
  challenge_points integer,
  completed boolean NOT NULL DEFAULT false,
  deadline timestamptz,
  type varchar(50) NOT NULL
);

ALTER TABLE user_challenge
  ADD CONSTRAINT fk_uc_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE;

ALTER TABLE user_challenge
  ADD CONSTRAINT fk_uc_challenge FOREIGN KEY (challenge_id) REFERENCES challenge(id) ON DELETE CASCADE;

-- -----------------------
-- table: history
-- -----------------------
CREATE TABLE IF NOT EXISTS history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  challenge_id uuid NOT NULL,
  type varchar(50),
  completed_at timestamptz,
  points integer
);

ALTER TABLE history
  ADD CONSTRAINT fk_history_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE;

ALTER TABLE history
  ADD CONSTRAINT fk_history_challenge FOREIGN KEY (challenge_id) REFERENCES challenge(id) ON DELETE SET NULL;

-- -----------------------
-- table: user_location
-- -----------------------
CREATE TABLE IF NOT EXISTS user_location (
  user_id uuid PRIMARY KEY,
  geom geography(Point,4326) NOT NULL,
  accuracy_m integer,
  source varchar(100),
  is_discoverable boolean NOT NULL DEFAULT true
);

ALTER TABLE user_location
  ADD CONSTRAINT fk_userloc_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE;

-- PostGIS spatial index for efficient geo queries
CREATE INDEX IF NOT EXISTS idx_user_location_geom ON user_location USING GIST (geom);

-- -----------------------
-- table: connection_request
-- -----------------------
CREATE TABLE IF NOT EXISTS connection_request (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  from_user_id uuid NOT NULL,
  to_user_id uuid NOT NULL,
  status varchar(50),
  created_at timestamptz,
  expires_at timestamptz
);

ALTER TABLE connection_request
  ADD CONSTRAINT fk_connreq_from FOREIGN KEY (from_user_id) REFERENCES "user"(id) ON DELETE CASCADE;

ALTER TABLE connection_request
  ADD CONSTRAINT fk_connreq_to FOREIGN KEY (to_user_id) REFERENCES "user"(id) ON DELETE CASCADE;

-- -----------------------
-- table: connection_session
-- -----------------------
CREATE TABLE IF NOT EXISTS connection_session (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_1_id uuid NOT NULL,
  user_2_id uuid NOT NULL,
  started_at timestamptz,
  ended_at timestamptz
);

ALTER TABLE connection_session
  ADD CONSTRAINT fk_connsess_user1 FOREIGN KEY (user_1_id) REFERENCES "user"(id) ON DELETE CASCADE;

ALTER TABLE connection_session
  ADD CONSTRAINT fk_connsess_user2 FOREIGN KEY (user_2_id) REFERENCES "user"(id) ON DELETE CASCADE;

-- -----------------------
-- table: connection_photos
-- -----------------------
CREATE TABLE IF NOT EXISTS connection_photos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  connection_session_id uuid,
  sender_user_id uuid,
  s3_object_key text NOT NULL,
  taken_at timestamptz
);

ALTER TABLE connection_photos
  ADD CONSTRAINT fk_photos_session FOREIGN KEY (connection_session_id) REFERENCES connection_session(id) ON DELETE CASCADE;

ALTER TABLE connection_photos
  ADD CONSTRAINT fk_photos_sender FOREIGN KEY (sender_user_id) REFERENCES "user"(id) ON DELETE SET NULL;

-- -----------------------
-- table: auth_session
-- -----------------------
CREATE TABLE IF NOT EXISTS auth_session (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  refresh_token text NOT NULL UNIQUE,
  user_agent text,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL
);

ALTER TABLE auth_session
  ADD CONSTRAINT fk_authsess_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_authsession_user ON auth_session(user_id);

-- -----------------------
-- Basic indexes for common lookups (non-intrusive)
-- -----------------------
CREATE INDEX IF NOT EXISTS idx_user_challenge_user ON user_challenge(user_id);
CREATE INDEX IF NOT EXISTS idx_user_challenge_challenge ON user_challenge(challenge_id);

CREATE INDEX IF NOT EXISTS idx_history_user ON history(user_id);

CREATE INDEX IF NOT EXISTS idx_connreq_to ON connection_request(to_user_id);
CREATE INDEX IF NOT EXISTS idx_connreq_from ON connection_request(from_user_id);

CREATE INDEX IF NOT EXISTS idx_connsess_user1 ON connection_session(user_1_id);
CREATE INDEX IF NOT EXISTS idx_connsess_user2 ON connection_session(user_2_id);

CREATE INDEX IF NOT EXISTS idx_photos_sender ON connection_photos(sender_user_id);

-- End of migration
