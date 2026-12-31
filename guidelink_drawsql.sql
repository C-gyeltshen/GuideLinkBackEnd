-- GuideLink, simplified PostgreSQL DDL for importing into DrawSQL.
-- Diagram only: do NOT run this as the real database (it adds cross-module
-- foreign keys and drops checks and overlap constraints).

CREATE TABLE "roles" (
    "code" text NOT NULL PRIMARY KEY
);

CREATE TABLE "users" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "role" text NOT NULL,
    "agency_id" uuid,
    "full_name" text NOT NULL,
    "email" varchar(255) NOT NULL UNIQUE,
    "phone" text UNIQUE,
    "password_hash" text NOT NULL,
    "email_verified_at" timestamp with time zone,
    "phone_verified_at" timestamp with time zone,
    "failed_login_count" integer NOT NULL DEFAULT 0,
    "locked_until" timestamp with time zone,
    "disabled_at" timestamp with time zone,
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "sessions" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "user_id" uuid NOT NULL,
    "token_hash" text NOT NULL UNIQUE,
    "expires_at" timestamp with time zone NOT NULL,
    "revoked_at" timestamp with time zone,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "otp_codes" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "user_id" uuid NOT NULL,
    "channel" text NOT NULL,
    "code_hash" text NOT NULL,
    "attempts" integer NOT NULL DEFAULT 0,
    "expires_at" timestamp with time zone NOT NULL,
    "used_at" timestamp with time zone,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "password_resets" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "user_id" uuid NOT NULL,
    "token_hash" text NOT NULL UNIQUE,
    "expires_at" timestamp with time zone NOT NULL,
    "used_at" timestamp with time zone
);

CREATE TABLE "staff_invites" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "agency_id" uuid NOT NULL,
    "email" varchar(255) NOT NULL,
    "token_hash" text NOT NULL UNIQUE,
    "invited_by" uuid NOT NULL,
    "expires_at" timestamp with time zone NOT NULL,
    "accepted_at" timestamp with time zone
);

CREATE TABLE "verification_cases" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "subject_type" text NOT NULL,
    "subject_id" uuid NOT NULL,
    "applicant_user_id" uuid NOT NULL,
    "status" text NOT NULL DEFAULT 'pending',
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "closed_at" timestamp with time zone
);

CREATE TABLE "evidence" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "case_id" uuid NOT NULL,
    "admin_user_id" uuid NOT NULL,
    "outcome" text NOT NULL,
    "matched_licence_no" text,
    "note" text NOT NULL,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "licence_documents" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "case_id" uuid NOT NULL,
    "object_path" text NOT NULL UNIQUE,
    "uploaded_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "agencies" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "name" text NOT NULL,
    "dot_licence_no" text NOT NULL UNIQUE,
    "contact_person" text NOT NULL,
    "contact_email" varchar(255) NOT NULL,
    "contact_phone" text,
    "status" text NOT NULL DEFAULT 'pending',
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "subdomains" (
    "slug" varchar(255) NOT NULL PRIMARY KEY,
    "agency_id" uuid NOT NULL UNIQUE,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "site_settings" (
    "agency_id" uuid NOT NULL PRIMARY KEY,
    "logo_path" text,
    "cover_path" text,
    "about" text,
    "public_email" varchar(255),
    "public_phone" text,
    "theme_colour" text,
    "layout" smallint NOT NULL DEFAULT 1,
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "guide_profiles" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "user_id" uuid NOT NULL UNIQUE,
    "display_name" text NOT NULL,
    "licence_no" text NOT NULL UNIQUE,
    "licence_type" text NOT NULL,
    "licence_expiry" date NOT NULL,
    "status" text NOT NULL DEFAULT 'pending',
    "group_limit" integer,
    "daily_rate_nu" numeric(10,2),
    "experience_years" integer,
    "bio" text,
    "photo_path" text,
    "short_notice" boolean NOT NULL DEFAULT false,
    "rating_avg" numeric(3,2),
    "rating_count" integer NOT NULL DEFAULT 0,
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "languages" (
    "guide_id" uuid NOT NULL,
    "language" text NOT NULL,
    PRIMARY KEY ("guide_id", "language")
);

CREATE TABLE "regions" (
    "guide_id" uuid NOT NULL,
    "region" text NOT NULL,
    PRIMARY KEY ("guide_id", "region")
);

CREATE TABLE "specialisations" (
    "guide_id" uuid NOT NULL,
    "specialisation" text NOT NULL,
    PRIMARY KEY ("guide_id", "specialisation")
);

CREATE TABLE "favourites" (
    "agency_id" uuid NOT NULL,
    "guide_id" uuid NOT NULL,
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    PRIMARY KEY ("agency_id", "guide_id")
);

CREATE TABLE "blocks" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "guide_id" uuid NOT NULL,
    "start_date" date NOT NULL,
    "end_date" date NOT NULL,
    "source" text NOT NULL,
    "booking_id" uuid UNIQUE,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "tours" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "agency_id" uuid NOT NULL,
    "title" text NOT NULL,
    "tour_type" text NOT NULL,
    "start_date" date NOT NULL,
    "end_date" date NOT NULL,
    "group_size" integer NOT NULL,
    "status" text NOT NULL DEFAULT 'draft',
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "tour_regions" (
    "tour_id" uuid NOT NULL,
    "region" text NOT NULL,
    PRIMARY KEY ("tour_id", "region")
);

CREATE TABLE "tourists" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "tour_id" uuid NOT NULL,
    "full_name" text NOT NULL,
    "nationality" text NOT NULL,
    "email" varchar(255),
    "photo_consent" boolean NOT NULL DEFAULT false,
    "consent_given_at" timestamp with time zone
);

CREATE TABLE "bookings" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "tour_id" uuid NOT NULL,
    "agency_id" uuid NOT NULL,
    "guide_id" uuid NOT NULL,
    "start_date" date NOT NULL,
    "end_date" date NOT NULL,
    "tour_type" text NOT NULL,
    "assigned_group_size" integer NOT NULL,
    "status" text NOT NULL DEFAULT 'requested',
    "expires_at" timestamp with time zone NOT NULL,
    "decline_reason" text,
    "declined_by_system" boolean NOT NULL DEFAULT false,
    "cancel_reason" text,
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "reservations" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "tour_id" uuid NOT NULL,
    "agency_id" uuid NOT NULL,
    "guide_id" uuid NOT NULL,
    "start_date" date NOT NULL,
    "end_date" date NOT NULL,
    "assigned_group_size" integer NOT NULL,
    "status" text NOT NULL DEFAULT 'waiting',
    "promoted_booking_id" uuid UNIQUE,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "booking_events" (
    "id" bigserial NOT NULL PRIMARY KEY,
    "booking_id" uuid NOT NULL,
    "from_status" text,
    "to_status" text NOT NULL,
    "actor_user_id" uuid,
    "note" text,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "telegram_links" (
    "user_id" uuid NOT NULL PRIMARY KEY,
    "chat_id" bigint UNIQUE,
    "link_token_hash" text UNIQUE,
    "token_expires_at" timestamp with time zone,
    "linked_at" timestamp with time zone
);

CREATE TABLE "preferences" (
    "user_id" uuid NOT NULL,
    "event_type" text NOT NULL,
    "channel" text NOT NULL,
    "enabled" boolean NOT NULL DEFAULT true,
    PRIMARY KEY ("user_id", "event_type", "channel")
);

CREATE TABLE "notifications" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "user_id" uuid NOT NULL,
    "event_id" uuid NOT NULL,
    "event_type" text NOT NULL,
    "title" text NOT NULL,
    "body" text NOT NULL,
    "read_at" timestamp with time zone,
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    UNIQUE ("user_id", "event_id")
);

CREATE TABLE "deliveries" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "notification_id" uuid NOT NULL,
    "channel" text NOT NULL,
    "attempt" integer NOT NULL,
    "status" text NOT NULL,
    "error" text,
    "attempted_at" timestamp with time zone NOT NULL DEFAULT now(),
    UNIQUE ("notification_id", "channel", "attempt")
);

CREATE TABLE "posts" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "agency_id" uuid NOT NULL,
    "tour_id" uuid NOT NULL UNIQUE,
    "title" text NOT NULL,
    "body" text NOT NULL,
    "status" text NOT NULL DEFAULT 'draft',
    "consent_confirmed_at" timestamp with time zone,
    "published_at" timestamp with time zone,
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "post_images" (
    "post_id" uuid NOT NULL,
    "position" smallint NOT NULL,
    "object_path" text NOT NULL UNIQUE,
    PRIMARY KEY ("post_id", "position")
);

CREATE TABLE "post_guide_tags" (
    "post_id" uuid NOT NULL,
    "guide_id" uuid NOT NULL,
    "booking_id" uuid NOT NULL,
    "removal_requested_at" timestamp with time zone,
    "removed_at" timestamp with time zone,
    PRIMARY KEY ("post_id", "guide_id")
);

CREATE TABLE "review_invites" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "agency_id" uuid NOT NULL,
    "tour_id" uuid NOT NULL,
    "tourist_id" uuid NOT NULL UNIQUE,
    "token_hash" text NOT NULL UNIQUE,
    "sent_at" timestamp with time zone,
    "reminder_sent_at" timestamp with time zone,
    "expires_at" timestamp with time zone NOT NULL,
    "used_at" timestamp with time zone
);

CREATE TABLE "tour_reviews" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "invite_id" uuid NOT NULL UNIQUE,
    "agency_id" uuid NOT NULL,
    "tour_month" date NOT NULL,
    "stars" smallint NOT NULL,
    "comment" text,
    "hidden_at" timestamp with time zone,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "guide_ratings" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "guide_id" uuid NOT NULL,
    "booking_id" uuid NOT NULL,
    "source" text NOT NULL,
    "invite_id" uuid,
    "stars" smallint NOT NULL,
    "comment" text,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "replies" (
    "review_id" uuid NOT NULL PRIMARY KEY,
    "author_id" uuid NOT NULL,
    "body" text NOT NULL,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "settings" (
    "key" text NOT NULL PRIMARY KEY,
    "value" jsonb NOT NULL,
    "updated_by" uuid,
    "updated_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "audit_log" (
    "id" bigserial NOT NULL PRIMARY KEY,
    "actor_user_id" uuid NOT NULL,
    "action" text NOT NULL,
    "target_type" text NOT NULL,
    "target_id" text NOT NULL,
    "details" jsonb,
    "created_at" timestamp with time zone NOT NULL DEFAULT now()
);

CREATE TABLE "reports" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "target_type" text NOT NULL,
    "target_id" uuid NOT NULL,
    "reporter_user_id" uuid,
    "reason" text NOT NULL,
    "status" text NOT NULL DEFAULT 'open',
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "resolved_at" timestamp with time zone
);

CREATE TABLE "search_demand" (
    "id" bigserial NOT NULL PRIMARY KEY,
    "searched_at" timestamp with time zone NOT NULL DEFAULT now(),
    "tour_month" date,
    "region" text,
    "language" text,
    "tour_type" text,
    "results" integer
);

CREATE TABLE "outbox" (
    "id" uuid NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "event_type" text NOT NULL,
    "aggregate_id" uuid NOT NULL,
    "payload" jsonb NOT NULL,
    "created_at" timestamp with time zone NOT NULL DEFAULT now(),
    "next_attempt_at" timestamp with time zone NOT NULL DEFAULT now(),
    "attempts" integer NOT NULL DEFAULT 0,
    "last_error" text,
    "processed_at" timestamp with time zone
);

CREATE TABLE "processed_events" (
    "event_id" uuid NOT NULL,
    "handler" text NOT NULL,
    "processed_at" timestamp with time zone NOT NULL DEFAULT now(),
    PRIMARY KEY ("event_id", "handler")
);

ALTER TABLE "processed_events" ADD FOREIGN KEY ("event_id") REFERENCES "outbox" ("id");
ALTER TABLE "users" ADD FOREIGN KEY ("role") REFERENCES "roles" ("code");
ALTER TABLE "sessions" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
ALTER TABLE "otp_codes" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
ALTER TABLE "password_resets" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
ALTER TABLE "staff_invites" ADD FOREIGN KEY ("invited_by") REFERENCES "users" ("id");
ALTER TABLE "evidence" ADD FOREIGN KEY ("case_id") REFERENCES "verification_cases" ("id");
ALTER TABLE "licence_documents" ADD FOREIGN KEY ("case_id") REFERENCES "verification_cases" ("id");
ALTER TABLE "subdomains" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "site_settings" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "languages" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "regions" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "specialisations" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "favourites" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "tour_regions" ADD FOREIGN KEY ("tour_id") REFERENCES "tours" ("id");
ALTER TABLE "tourists" ADD FOREIGN KEY ("tour_id") REFERENCES "tours" ("id");
ALTER TABLE "reservations" ADD FOREIGN KEY ("promoted_booking_id") REFERENCES "bookings" ("id");
ALTER TABLE "booking_events" ADD FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id");
ALTER TABLE "deliveries" ADD FOREIGN KEY ("notification_id") REFERENCES "notifications" ("id");
ALTER TABLE "post_images" ADD FOREIGN KEY ("post_id") REFERENCES "posts" ("id");
ALTER TABLE "post_guide_tags" ADD FOREIGN KEY ("post_id") REFERENCES "posts" ("id");
ALTER TABLE "tour_reviews" ADD FOREIGN KEY ("invite_id") REFERENCES "review_invites" ("id");
ALTER TABLE "guide_ratings" ADD FOREIGN KEY ("invite_id") REFERENCES "review_invites" ("id");
ALTER TABLE "replies" ADD FOREIGN KEY ("review_id") REFERENCES "tour_reviews" ("id");
ALTER TABLE "users" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "staff_invites" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "verification_cases" ADD FOREIGN KEY ("applicant_user_id") REFERENCES "users" ("id");
ALTER TABLE "guide_profiles" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
ALTER TABLE "favourites" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "blocks" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "blocks" ADD FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id");
ALTER TABLE "tours" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "bookings" ADD FOREIGN KEY ("tour_id") REFERENCES "tours" ("id");
ALTER TABLE "bookings" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "bookings" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "reservations" ADD FOREIGN KEY ("tour_id") REFERENCES "tours" ("id");
ALTER TABLE "reservations" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "reservations" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "telegram_links" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
ALTER TABLE "preferences" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
ALTER TABLE "notifications" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id");
ALTER TABLE "notifications" ADD FOREIGN KEY ("event_id") REFERENCES "outbox" ("id");
ALTER TABLE "posts" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "posts" ADD FOREIGN KEY ("tour_id") REFERENCES "tours" ("id");
ALTER TABLE "post_guide_tags" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "post_guide_tags" ADD FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id");
ALTER TABLE "review_invites" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "review_invites" ADD FOREIGN KEY ("tour_id") REFERENCES "tours" ("id");
ALTER TABLE "review_invites" ADD FOREIGN KEY ("tourist_id") REFERENCES "tourists" ("id");
ALTER TABLE "tour_reviews" ADD FOREIGN KEY ("agency_id") REFERENCES "agencies" ("id");
ALTER TABLE "guide_ratings" ADD FOREIGN KEY ("guide_id") REFERENCES "guide_profiles" ("id");
ALTER TABLE "guide_ratings" ADD FOREIGN KEY ("booking_id") REFERENCES "bookings" ("id");
