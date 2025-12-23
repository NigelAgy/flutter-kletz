--
-- PostgreSQL database dump
--

\restrict 1fLEs6cRXl2lc0eAStLjgKk1WsAVZSl3VlpEoPSH2OXpN6T1RlfY3Jd6Q4dMgFU

-- Dumped from database version 16.11 (Ubuntu 16.11-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.11 (Ubuntu 16.11-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.verification_code DROP CONSTRAINT IF EXISTS fk_verifcode_user;
ALTER TABLE IF EXISTS ONLY public.user_location DROP CONSTRAINT IF EXISTS fk_userloc_user;
ALTER TABLE IF EXISTS ONLY public.user_challenge DROP CONSTRAINT IF EXISTS fk_uc_user;
ALTER TABLE IF EXISTS ONLY public.user_challenge DROP CONSTRAINT IF EXISTS fk_uc_challenge;
ALTER TABLE IF EXISTS ONLY public.connection_photos DROP CONSTRAINT IF EXISTS fk_photos_session;
ALTER TABLE IF EXISTS ONLY public.connection_photos DROP CONSTRAINT IF EXISTS fk_photos_sender;
ALTER TABLE IF EXISTS ONLY public.history DROP CONSTRAINT IF EXISTS fk_history_user;
ALTER TABLE IF EXISTS ONLY public.history DROP CONSTRAINT IF EXISTS fk_history_challenge;
ALTER TABLE IF EXISTS ONLY public.daily_challenge_state DROP CONSTRAINT IF EXISTS fk_dcs_challenge;
ALTER TABLE IF EXISTS ONLY public.connection_session DROP CONSTRAINT IF EXISTS fk_connsess_user2;
ALTER TABLE IF EXISTS ONLY public.connection_session DROP CONSTRAINT IF EXISTS fk_connsess_user1;
ALTER TABLE IF EXISTS ONLY public.auth_session DROP CONSTRAINT IF EXISTS fk_authsess_user;
DROP INDEX IF EXISTS public.idx_user_location_geom;
DROP INDEX IF EXISTS public.idx_user_challenge_user;
DROP INDEX IF EXISTS public.idx_user_challenge_title;
DROP INDEX IF EXISTS public.idx_user_challenge_challenge;
DROP INDEX IF EXISTS public.idx_photos_sender;
DROP INDEX IF EXISTS public.idx_history_user;
DROP INDEX IF EXISTS public.idx_connsess_user2;
DROP INDEX IF EXISTS public.idx_connsess_user1;
DROP INDEX IF EXISTS public.idx_authsession_user;
ALTER TABLE IF EXISTS ONLY public.verification_code DROP CONSTRAINT IF EXISTS verification_code_pkey;
ALTER TABLE IF EXISTS ONLY public."user" DROP CONSTRAINT IF EXISTS user_pkey;
ALTER TABLE IF EXISTS ONLY public.user_location DROP CONSTRAINT IF EXISTS user_location_pkey;
ALTER TABLE IF EXISTS ONLY public."user" DROP CONSTRAINT IF EXISTS user_email_unique;
ALTER TABLE IF EXISTS ONLY public.user_challenge DROP CONSTRAINT IF EXISTS user_challenge_pkey;
ALTER TABLE IF EXISTS ONLY public.user_challenge DROP CONSTRAINT IF EXISTS uc_user_challenge_unique;
ALTER TABLE IF EXISTS ONLY public.history DROP CONSTRAINT IF EXISTS history_pkey;
ALTER TABLE IF EXISTS ONLY public.daily_challenge_state DROP CONSTRAINT IF EXISTS daily_challenge_state_pkey;
ALTER TABLE IF EXISTS ONLY public.connection_session DROP CONSTRAINT IF EXISTS connection_session_pkey;
ALTER TABLE IF EXISTS ONLY public.connection_photos DROP CONSTRAINT IF EXISTS connection_photos_pkey;
ALTER TABLE IF EXISTS ONLY public.challenge DROP CONSTRAINT IF EXISTS challenge_pkey;
ALTER TABLE IF EXISTS ONLY public.auth_session DROP CONSTRAINT IF EXISTS auth_session_refresh_token_key;
ALTER TABLE IF EXISTS ONLY public.auth_session DROP CONSTRAINT IF EXISTS auth_session_pkey;
DROP TABLE IF EXISTS public.verification_code;
DROP TABLE IF EXISTS public.user_location;
DROP TABLE IF EXISTS public.user_challenge;
DROP TABLE IF EXISTS public."user";
DROP TABLE IF EXISTS public.history;
DROP TABLE IF EXISTS public.daily_challenge_state;
DROP TABLE IF EXISTS public.connection_session;
DROP TABLE IF EXISTS public.connection_photos;
DROP TABLE IF EXISTS public.challenge;
DROP TABLE IF EXISTS public.auth_session;
DROP TYPE IF EXISTS public.connection_status;
DROP SCHEMA IF EXISTS public;
--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public;


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS 'standard public schema';


--
-- Name: connection_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.connection_status AS ENUM (
    'pending',
    'accepted',
    'done',
    'cancelled'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: auth_session; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_session (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    refresh_token text NOT NULL,
    user_agent text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL
);


--
-- Name: challenge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.challenge (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    title character varying(255) NOT NULL,
    description text,
    points integer DEFAULT 0 NOT NULL,
    difficulty character varying(50),
    category character varying(100)
);


--
-- Name: connection_photos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.connection_photos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    connection_session_id uuid,
    sender_user_id uuid,
    s3_object_key text NOT NULL,
    taken_at timestamp with time zone
);


--
-- Name: connection_session; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.connection_session (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_from_id uuid NOT NULL,
    user_to_id uuid NOT NULL,
    started_at timestamp with time zone,
    ended_at timestamp with time zone,
    status character varying(50),
    challenge_id uuid,
    user_from_status public.connection_status,
    user_to_status public.connection_status,
    user_1_picture_id uuid,
    user_2_picture_id uuid,
    exp_at timestamp with time zone
);


--
-- Name: daily_challenge_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.daily_challenge_state (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    challenge_id uuid NOT NULL,
    overwritten_points integer DEFAULT 0 NOT NULL
);


--
-- Name: history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    challenge_id uuid NOT NULL,
    type character varying(50),
    completed_at timestamp with time zone,
    points integer,
    rating integer
);


--
-- Name: user; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."user" (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    username character varying(255) NOT NULL,
    email character varying(320),
    total_points integer DEFAULT 0 NOT NULL,
    verified boolean,
    push_message_token character varying(255),
    object_link_profile text,
    streak integer,
    updated_at timestamp with time zone,
    created_at timestamp with time zone,
    birthdate date
);


--
-- Name: user_challenge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_challenge (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    challenge_id uuid NOT NULL,
    overwritten_points integer,
    completed boolean DEFAULT false NOT NULL,
    deadline timestamp with time zone,
    type character varying(50) NOT NULL,
    challenge_title character varying(255) DEFAULT ''::character varying NOT NULL
);


--
-- Name: user_location; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_location (
    user_id uuid NOT NULL,
    geom public.geography(Point,4326) NOT NULL,
    accuracy_m integer,
    source character varying(100),
    is_discoverable boolean DEFAULT true NOT NULL
);


--
-- Name: verification_code; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.verification_code (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    code_hash text NOT NULL,
    user_agent text,
    expires_at timestamp with time zone,
    used boolean,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: auth_session auth_session_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_session
    ADD CONSTRAINT auth_session_pkey PRIMARY KEY (id);


--
-- Name: auth_session auth_session_refresh_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_session
    ADD CONSTRAINT auth_session_refresh_token_key UNIQUE (refresh_token);


--
-- Name: challenge challenge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.challenge
    ADD CONSTRAINT challenge_pkey PRIMARY KEY (id);


--
-- Name: connection_photos connection_photos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_photos
    ADD CONSTRAINT connection_photos_pkey PRIMARY KEY (id);


--
-- Name: connection_session connection_session_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_session
    ADD CONSTRAINT connection_session_pkey PRIMARY KEY (id);


--
-- Name: daily_challenge_state daily_challenge_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_challenge_state
    ADD CONSTRAINT daily_challenge_state_pkey PRIMARY KEY (id);


--
-- Name: history history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.history
    ADD CONSTRAINT history_pkey PRIMARY KEY (id);


--
-- Name: user_challenge uc_user_challenge_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_challenge
    ADD CONSTRAINT uc_user_challenge_unique UNIQUE (user_id, challenge_id, type);


--
-- Name: user_challenge user_challenge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_challenge
    ADD CONSTRAINT user_challenge_pkey PRIMARY KEY (id);


--
-- Name: user user_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."user"
    ADD CONSTRAINT user_email_unique UNIQUE (email);


--
-- Name: user_location user_location_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_location
    ADD CONSTRAINT user_location_pkey PRIMARY KEY (user_id);


--
-- Name: user user_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."user"
    ADD CONSTRAINT user_pkey PRIMARY KEY (id);


--
-- Name: verification_code verification_code_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_code
    ADD CONSTRAINT verification_code_pkey PRIMARY KEY (id);


--
-- Name: idx_authsession_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_authsession_user ON public.auth_session USING btree (user_id);


--
-- Name: idx_connsess_user1; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_connsess_user1 ON public.connection_session USING btree (user_from_id);


--
-- Name: idx_connsess_user2; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_connsess_user2 ON public.connection_session USING btree (user_to_id);


--
-- Name: idx_history_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_history_user ON public.history USING btree (user_id);


--
-- Name: idx_photos_sender; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_photos_sender ON public.connection_photos USING btree (sender_user_id);


--
-- Name: idx_user_challenge_challenge; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_challenge_challenge ON public.user_challenge USING btree (challenge_id);


--
-- Name: idx_user_challenge_title; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_challenge_title ON public.user_challenge USING btree (challenge_title);


--
-- Name: idx_user_challenge_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_challenge_user ON public.user_challenge USING btree (user_id);


--
-- Name: idx_user_location_geom; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_location_geom ON public.user_location USING gist (geom);


--
-- Name: auth_session fk_authsess_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_session
    ADD CONSTRAINT fk_authsess_user FOREIGN KEY (user_id) REFERENCES public."user"(id) ON DELETE CASCADE;


--
-- Name: connection_session fk_connsess_user1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_session
    ADD CONSTRAINT fk_connsess_user1 FOREIGN KEY (user_from_id) REFERENCES public."user"(id) ON DELETE CASCADE;


--
-- Name: connection_session fk_connsess_user2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_session
    ADD CONSTRAINT fk_connsess_user2 FOREIGN KEY (user_to_id) REFERENCES public."user"(id) ON DELETE CASCADE;


--
-- Name: daily_challenge_state fk_dcs_challenge; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.daily_challenge_state
    ADD CONSTRAINT fk_dcs_challenge FOREIGN KEY (challenge_id) REFERENCES public.challenge(id) ON DELETE CASCADE;


--
-- Name: history fk_history_challenge; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.history
    ADD CONSTRAINT fk_history_challenge FOREIGN KEY (challenge_id) REFERENCES public.challenge(id) ON DELETE SET NULL;


--
-- Name: history fk_history_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.history
    ADD CONSTRAINT fk_history_user FOREIGN KEY (user_id) REFERENCES public."user"(id) ON DELETE CASCADE;


--
-- Name: connection_photos fk_photos_sender; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_photos
    ADD CONSTRAINT fk_photos_sender FOREIGN KEY (sender_user_id) REFERENCES public."user"(id) ON DELETE SET NULL;


--
-- Name: connection_photos fk_photos_session; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.connection_photos
    ADD CONSTRAINT fk_photos_session FOREIGN KEY (connection_session_id) REFERENCES public.connection_session(id) ON DELETE CASCADE;


--
-- Name: user_challenge fk_uc_challenge; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_challenge
    ADD CONSTRAINT fk_uc_challenge FOREIGN KEY (challenge_id) REFERENCES public.challenge(id) ON DELETE CASCADE;


--
-- Name: user_challenge fk_uc_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_challenge
    ADD CONSTRAINT fk_uc_user FOREIGN KEY (user_id) REFERENCES public."user"(id) ON DELETE CASCADE;


--
-- Name: user_location fk_userloc_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_location
    ADD CONSTRAINT fk_userloc_user FOREIGN KEY (user_id) REFERENCES public."user"(id) ON DELETE CASCADE;


--
-- Name: verification_code fk_verifcode_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.verification_code
    ADD CONSTRAINT fk_verifcode_user FOREIGN KEY (user_id) REFERENCES public."user"(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 1fLEs6cRXl2lc0eAStLjgKk1WsAVZSl3VlpEoPSH2OXpN6T1RlfY3Jd6Q4dMgFU

