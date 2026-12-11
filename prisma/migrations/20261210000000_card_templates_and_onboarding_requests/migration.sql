-- These two tables were added to the schema without a migration, so databases
-- built with `prisma migrate deploy` do not have them. Safe to run where they exist.

DO $$ BEGIN
  CREATE TYPE "OnboardingRequestIntent" AS ENUM ('GET_STARTED', 'REQUEST_DEMO', 'ENROLL_NOW');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE "OnboardingRequestStatus" AS ENUM ('NEW', 'CONTACTED', 'CLOSED');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS "card_templates" (
    "id" TEXT NOT NULL,
    "tenantId" TEXT,
    "name" TEXT NOT NULL,
    "cardType" "CardType" NOT NULL DEFAULT 'STUDENT',
    "widthMm" DOUBLE PRECISION NOT NULL DEFAULT 85.6,
    "heightMm" DOUBLE PRECISION NOT NULL DEFAULT 54,
    "design" JSONB NOT NULL,
    "isDefault" BOOLEAN NOT NULL DEFAULT false,
    "createdBy" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "card_templates_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "card_templates_tenantId_idx" ON "card_templates"("tenantId");

CREATE INDEX IF NOT EXISTS "card_templates_cardType_idx" ON "card_templates"("cardType");

DO $$ BEGIN
  ALTER TABLE "card_templates" ADD CONSTRAINT "card_templates_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "tenants"("id") ON DELETE CASCADE ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS "onboarding_requests" (
    "id" TEXT NOT NULL,
    "intent" "OnboardingRequestIntent" NOT NULL DEFAULT 'GET_STARTED',
    "fullName" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    "organization" TEXT NOT NULL,
    "role" TEXT NOT NULL,
    "schoolSize" TEXT NOT NULL,
    "preferredDate" TIMESTAMP(3),
    "preferredTime" TEXT,
    "goals" TEXT NOT NULL,
    "status" "OnboardingRequestStatus" NOT NULL DEFAULT 'NEW',
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "reviewedAt" TIMESTAMP(3),
    "reviewedById" TEXT,

    CONSTRAINT "onboarding_requests_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "onboarding_requests_status_idx" ON "onboarding_requests"("status");

CREATE INDEX IF NOT EXISTS "onboarding_requests_createdAt_idx" ON "onboarding_requests"("createdAt");

DO $$ BEGIN
  ALTER TABLE "onboarding_requests" ADD CONSTRAINT "onboarding_requests_reviewedById_fkey" FOREIGN KEY ("reviewedById") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
