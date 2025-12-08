-- CreateEnum
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE TYPE "connection_status" AS ENUM ('pending', 'accepted', 'done', 'cancelled');

-- CreateTable
CREATE TABLE "auth_session" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "refresh_token" TEXT NOT NULL,
    "user_agent" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "auth_session_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "challenge" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "title" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "points" INTEGER NOT NULL DEFAULT 0,
    "difficulty" VARCHAR(50),
    "category" VARCHAR(100),

    CONSTRAINT "challenge_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_challenge" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "challenge_id" UUID NOT NULL,
    "overwritten_points" INTEGER,
    "completed" BOOLEAN NOT NULL DEFAULT false,
    "deadline" TIMESTAMPTZ(6),
    "type" VARCHAR(50) NOT NULL,
    "challenge_title" VARCHAR(255) NOT NULL DEFAULT '',

    CONSTRAINT "user_challenge_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "history" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "challenge_id" UUID NOT NULL,
    "type" VARCHAR(50),
    "completed_at" TIMESTAMPTZ(6),
    "points" INTEGER,
    "rating" INTEGER,

    CONSTRAINT "history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_location" (
    "user_id" UUID NOT NULL,
    "geom" geography NOT NULL,
    "accuracy_m" INTEGER,
    "source" VARCHAR(100),
    "is_discoverable" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "user_location_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "connection_session" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_from_id" UUID NOT NULL,
    "user_to_id" UUID NOT NULL,
    "started_at" TIMESTAMPTZ(6),
    "ended_at" TIMESTAMPTZ(6),
    "status" VARCHAR(50),
    "challenge_id" UUID,
    "user_from_status" "connection_status",
    "user_to_status" "connection_status",
    "user_1_picture_id" UUID,
    "user_2_picture_id" UUID,
    "exp_at" TIMESTAMPTZ(6),

    CONSTRAINT "connection_session_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "connection_photos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "connection_session_id" UUID,
    "sender_user_id" UUID,
    "s3_object_key" TEXT NOT NULL,
    "taken_at" TIMESTAMPTZ(6),

    CONSTRAINT "connection_photos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "username" VARCHAR(255) NOT NULL,
    "email" VARCHAR(320),
    "total_points" INTEGER NOT NULL DEFAULT 0,
    "verified" BOOLEAN,
    "push_message_token" VARCHAR(255),
    "object_link_profile" TEXT,
    "streak" INTEGER,
    "updated_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6),
    "birthdate" DATE,

    CONSTRAINT "user_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "verification_code" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "code_hash" TEXT NOT NULL,
    "user_agent" TEXT,
    "expires_at" TIMESTAMPTZ(6),
    "used" BOOLEAN,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "verification_code_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "daily_challenge_state" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "challenge_id" UUID NOT NULL,
    "overwritten_points" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "daily_challenge_state_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "auth_session_refresh_token_key" ON "auth_session"("refresh_token");

-- CreateIndex
CREATE INDEX "idx_authsession_user" ON "auth_session"("user_id");

-- CreateIndex
CREATE INDEX "idx_user_challenge_challenge" ON "user_challenge"("challenge_id");

-- CreateIndex
CREATE INDEX "idx_user_challenge_title" ON "user_challenge"("challenge_title");

-- CreateIndex
CREATE INDEX "idx_user_challenge_user" ON "user_challenge"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "uc_user_challenge_unique" ON "user_challenge"("user_id", "challenge_id", "type");

-- CreateIndex
CREATE INDEX "idx_history_user" ON "history"("user_id");

-- CreateIndex
CREATE INDEX "idx_user_location_geom" ON "user_location" USING GIST ("geom");

-- CreateIndex
CREATE INDEX "idx_connsess_user1" ON "connection_session"("user_from_id");

-- CreateIndex
CREATE INDEX "idx_connsess_user2" ON "connection_session"("user_to_id");

-- CreateIndex
CREATE INDEX "idx_photos_sender" ON "connection_photos"("sender_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "user_email_unique" ON "user"("email");

-- AddForeignKey
ALTER TABLE "auth_session" ADD CONSTRAINT "fk_authsess_user" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "user_challenge" ADD CONSTRAINT "fk_uc_challenge" FOREIGN KEY ("challenge_id") REFERENCES "challenge"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "user_challenge" ADD CONSTRAINT "fk_uc_user" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "history" ADD CONSTRAINT "fk_history_challenge" FOREIGN KEY ("challenge_id") REFERENCES "challenge"("id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "history" ADD CONSTRAINT "fk_history_user" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "user_location" ADD CONSTRAINT "fk_userloc_user" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "connection_session" ADD CONSTRAINT "fk_connsess_user1" FOREIGN KEY ("user_from_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "connection_session" ADD CONSTRAINT "fk_connsess_user2" FOREIGN KEY ("user_to_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "connection_photos" ADD CONSTRAINT "fk_photos_sender" FOREIGN KEY ("sender_user_id") REFERENCES "user"("id") ON DELETE SET NULL ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "connection_photos" ADD CONSTRAINT "fk_photos_session" FOREIGN KEY ("connection_session_id") REFERENCES "connection_session"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "verification_code" ADD CONSTRAINT "fk_verifcode_user" FOREIGN KEY ("user_id") REFERENCES "user"("id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "daily_challenge_state" ADD CONSTRAINT "fk_dcs_challenge" FOREIGN KEY ("challenge_id") REFERENCES "challenge"("id") ON DELETE CASCADE ON UPDATE NO ACTION;
