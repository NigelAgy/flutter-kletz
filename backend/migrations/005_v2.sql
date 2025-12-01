DROP TYPE IF EXISTS connection_status;
CREATE TYPE connection_status AS ENUM ('pending', 'accepted', 'done', 'cancelled');

DROP TABLE IF EXISTS connection_request;

ALTER TABLE connection_session RENAME COLUMN user_1_id TO user_from_id;
ALTER TABLE connection_session RENAME COLUMN user_2_id TO user_to_id;
ALTER TABLE user_challenge RENAME COLUMN challenge_points TO overwritten_points;

ALTER TABLE connection_session 
    ADD COLUMN status varchar(50),
    ADD COLUMN challenge_id uuid,
    ADD COLUMN user_from_status connection_status,
    ADD COLUMN user_to_status connection_status,
    ADD COLUMN user_1_picture_id uuid,
    ADD COLUMN user_2_picture_id uuid,
    ADD COLUMN exp_at timestamptz;

ALTER TABLE history
    ADD COLUMN rating integer;

ALTER TABLE "user"
    ADD COLUMN age integer,
    ADD COLUMN verified boolean,
    ADD COLUMN push_message_token varchar(255),
    ADD COLUMN object_link_profile text,
    ADD COLUMN streak integer,
    ADD COLUMN updated_at timestamptz,
    ADD COLUMN created_at timestamptz;

CREATE TABLE IF NOT EXISTS verification_code (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  code_hash text NOT NULL,
  user_agent text,
  expires_at timestamptz,
  used boolean
);

ALTER TABLE verification_code
  ADD CONSTRAINT fk_verifcode_user FOREIGN KEY (user_id) REFERENCES "user"(id) ON DELETE CASCADE;
