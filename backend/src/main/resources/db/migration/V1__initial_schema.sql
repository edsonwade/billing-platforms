-- ═══════════════════════════════════════════════════════════════════════════
-- SaaS Billing Platform - Initial Schema
-- V1__initial_schema.sql
-- ═══════════════════════════════════════════════════════════════════════════

-- Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";
CREATE EXTENSION IF NOT EXISTS "btree_gin";

-- ─── ENUMS ──────────────────────────────────────────────────────────────────

CREATE TYPE user_status AS ENUM ('PENDING_VERIFICATION', 'ACTIVE', 'SUSPENDED', 'DELETED');
CREATE TYPE user_role AS ENUM ('SUPER_ADMIN', 'ORG_ADMIN', 'MEMBER');
CREATE TYPE org_plan AS ENUM ('FREE', 'STARTER', 'PROFESSIONAL', 'ENTERPRISE');
CREATE TYPE org_status AS ENUM ('ACTIVE', 'SUSPENDED', 'CANCELLED');
CREATE TYPE subscription_status AS ENUM ('TRIALING', 'ACTIVE', 'PAST_DUE', 'CANCELLED', 'UNPAID', 'INCOMPLETE');
CREATE TYPE payment_status AS ENUM ('PENDING', 'SUCCEEDED', 'FAILED', 'REFUNDED', 'CANCELLED');
CREATE TYPE invoice_status AS ENUM ('DRAFT', 'OPEN', 'PAID', 'VOID', 'UNCOLLECTIBLE');
CREATE TYPE notification_type AS ENUM ('SYSTEM', 'BILLING', 'TEAM', 'PROJECT', 'TASK', 'SECURITY');
CREATE TYPE notification_channel AS ENUM ('IN_APP', 'EMAIL', 'BOTH');
CREATE TYPE project_status AS ENUM ('PLANNING', 'ACTIVE', 'ON_HOLD', 'COMPLETED', 'ARCHIVED');
CREATE TYPE task_status AS ENUM ('BACKLOG', 'TODO', 'IN_PROGRESS', 'IN_REVIEW', 'DONE', 'CANCELLED');
CREATE TYPE task_priority AS ENUM ('CRITICAL', 'HIGH', 'MEDIUM', 'LOW');

-- ─── ORGANIZATIONS ──────────────────────────────────────────────────────────

CREATE TABLE organizations (
                               id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                               slug                VARCHAR(100) UNIQUE NOT NULL,
                               name                VARCHAR(255) NOT NULL,
                               description         TEXT,
                               plan                org_plan NOT NULL DEFAULT 'FREE',
                               status              org_status NOT NULL DEFAULT 'ACTIVE',
                               stripe_customer_id  VARCHAR(255),
                               logo_url            VARCHAR(500),
                               website             VARCHAR(255),
                               billing_email       VARCHAR(255),
                               max_members         INTEGER NOT NULL DEFAULT 5,
                               max_projects        INTEGER NOT NULL DEFAULT 3,
                               max_storage_gb      INTEGER NOT NULL DEFAULT 1,
                               settings            JSONB NOT NULL DEFAULT '{}',
                               metadata            JSONB NOT NULL DEFAULT '{}',
                               version             BIGINT NOT NULL DEFAULT 0,
                               created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                               updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                               deleted_at          TIMESTAMPTZ
);

CREATE INDEX idx_organizations_slug ON organizations(slug);
CREATE INDEX idx_organizations_stripe ON organizations(stripe_customer_id) WHERE stripe_customer_id IS NOT NULL;
CREATE INDEX idx_organizations_plan ON organizations(plan);
CREATE INDEX idx_organizations_status ON organizations(status) WHERE deleted_at IS NULL;

-- ─── USERS ──────────────────────────────────────────────────────────────────

CREATE TABLE users (
                       id                          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                       email                       VARCHAR(255) UNIQUE NOT NULL,
                       email_verified              BOOLEAN NOT NULL DEFAULT FALSE,
                       email_verification_token    VARCHAR(255),
                       email_verification_expires  TIMESTAMPTZ,
                       password_hash               VARCHAR(255) NOT NULL,
                       first_name                  VARCHAR(100) NOT NULL,
                       last_name                   VARCHAR(100) NOT NULL,
                       avatar_url                  VARCHAR(500),
                       phone                       VARCHAR(30),
                       status                      user_status NOT NULL DEFAULT 'PENDING_VERIFICATION',
                       last_login_at               TIMESTAMPTZ,
                       last_login_ip               VARCHAR(45),
                       failed_login_attempts       INTEGER NOT NULL DEFAULT 0,
                       locked_until                TIMESTAMPTZ,
                       password_reset_token        VARCHAR(255),
                       password_reset_expires      TIMESTAMPTZ,
                       two_factor_enabled          BOOLEAN NOT NULL DEFAULT FALSE,
                       two_factor_secret           VARCHAR(255),
                       preferences                 JSONB NOT NULL DEFAULT '{}',
                       version                     BIGINT NOT NULL DEFAULT 0,
                       created_at                  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                       updated_at                  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                       deleted_at                  TIMESTAMPTZ
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_users_email_verification ON users(email_verification_token) WHERE email_verification_token IS NOT NULL;
CREATE INDEX idx_users_password_reset ON users(password_reset_token) WHERE password_reset_token IS NOT NULL;

-- ─── ORGANIZATION MEMBERS ───────────────────────────────────────────────────

CREATE TABLE organization_members (
                                      id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                                      organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
                                      user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                                      role            user_role NOT NULL DEFAULT 'MEMBER',
                                      invited_by      UUID REFERENCES users(id),
                                      invited_at      TIMESTAMPTZ,
                                      joined_at       TIMESTAMPTZ,
                                      permissions     JSONB NOT NULL DEFAULT '[]',
                                      is_active       BOOLEAN NOT NULL DEFAULT TRUE,
                                      created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                      updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                      UNIQUE(organization_id, user_id)
);

CREATE INDEX idx_org_members_org ON organization_members(organization_id);
CREATE INDEX idx_org_members_user ON organization_members(user_id);
CREATE INDEX idx_org_members_role ON organization_members(role);

-- ─── TEAMS ──────────────────────────────────────────────────────────────────

CREATE TABLE teams (
                       id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                       organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
                       name            VARCHAR(255) NOT NULL,
                       description     TEXT,
                       color           VARCHAR(7),
                       icon            VARCHAR(50),
                       is_default      BOOLEAN NOT NULL DEFAULT FALSE,
                       settings        JSONB NOT NULL DEFAULT '{}',
                       version         BIGINT NOT NULL DEFAULT 0,
                       created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                       updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                       UNIQUE(organization_id, name)
);

CREATE INDEX idx_teams_org ON teams(organization_id);

CREATE TABLE team_members (
                              id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                              team_id     UUID NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
                              user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                              role        VARCHAR(50) NOT NULL DEFAULT 'MEMBER',
                              created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                              UNIQUE(team_id, user_id)
);

CREATE INDEX idx_team_members_team ON team_members(team_id);
CREATE INDEX idx_team_members_user ON team_members(user_id);

-- ─── SUBSCRIPTION PLANS ─────────────────────────────────────────────────────

CREATE TABLE subscription_plans (
                                    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                                    name                VARCHAR(100) NOT NULL,
                                    slug                VARCHAR(100) UNIQUE NOT NULL,
                                    description         TEXT,
                                    price_monthly_cents INTEGER NOT NULL,
                                    price_yearly_cents  INTEGER NOT NULL,
                                    stripe_price_id_monthly  VARCHAR(255),
                                    stripe_price_id_yearly   VARCHAR(255),
                                    stripe_product_id   VARCHAR(255),
                                    max_members         INTEGER NOT NULL DEFAULT 5,
                                    max_projects        INTEGER NOT NULL DEFAULT 3,
                                    max_storage_gb      INTEGER NOT NULL DEFAULT 1,
                                    features            JSONB NOT NULL DEFAULT '[]',
                                    is_active           BOOLEAN NOT NULL DEFAULT TRUE,
                                    is_public           BOOLEAN NOT NULL DEFAULT TRUE,
                                    sort_order          INTEGER NOT NULL DEFAULT 0,
                                    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                                    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_plans_slug ON subscription_plans(slug);
CREATE INDEX idx_plans_active ON subscription_plans(is_active);

-- ─── SUBSCRIPTIONS ──────────────────────────────────────────────────────────

CREATE TABLE subscriptions (
                               id                      UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                               organization_id         UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
                               plan_id                 UUID NOT NULL REFERENCES subscription_plans(id),
                               status                  subscription_status NOT NULL DEFAULT 'TRIALING',
                               stripe_subscription_id  VARCHAR(255) UNIQUE,
                               stripe_price_id         VARCHAR(255),
                               billing_cycle           VARCHAR(20) NOT NULL DEFAULT 'MONTHLY',
                               trial_start             TIMESTAMPTZ,
                               trial_end               TIMESTAMPTZ,
                               current_period_start    TIMESTAMPTZ,
                               current_period_end      TIMESTAMPTZ,
                               cancel_at               TIMESTAMPTZ,
                               cancelled_at            TIMESTAMPTZ,
                               cancel_at_period_end    BOOLEAN NOT NULL DEFAULT FALSE,
                               quantity                INTEGER NOT NULL DEFAULT 1,
                               metadata                JSONB NOT NULL DEFAULT '{}',
                               version                 BIGINT NOT NULL DEFAULT 0,
                               created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                               updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_subscriptions_org ON subscriptions(organization_id);
CREATE INDEX idx_subscriptions_stripe ON subscriptions(stripe_subscription_id) WHERE stripe_subscription_id IS NOT NULL;
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_subscriptions_period_end ON subscriptions(current_period_end) WHERE status = 'ACTIVE';

-- ─── PAYMENTS ───────────────────────────────────────────────────────────────

CREATE TABLE payments (
                          id                      UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                          organization_id         UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
                          subscription_id         UUID REFERENCES subscriptions(id),
                          stripe_payment_intent_id VARCHAR(255) UNIQUE,
                          stripe_charge_id        VARCHAR(255),
                          amount_cents            INTEGER NOT NULL,
                          currency                VARCHAR(3) NOT NULL DEFAULT 'usd',
                          status                  payment_status NOT NULL DEFAULT 'PENDING',
                          description             TEXT,
                          metadata                JSONB NOT NULL DEFAULT '{}',
                          failure_code            VARCHAR(100),
                          failure_message         TEXT,
                          refunded_at             TIMESTAMPTZ,
                          refund_amount_cents     INTEGER,
                          created_at              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                          updated_at              TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_payments_org ON payments(organization_id);
CREATE INDEX idx_payments_subscription ON payments(subscription_id);
CREATE INDEX idx_payments_stripe_pi ON payments(stripe_payment_intent_id) WHERE stripe_payment_intent_id IS NOT NULL;
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_payments_created ON payments(created_at DESC);

-- ─── INVOICES ───────────────────────────────────────────────────────────────

CREATE TABLE invoices (
                          id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                          organization_id     UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
                          subscription_id     UUID REFERENCES subscriptions(id),
                          payment_id          UUID REFERENCES payments(id),
                          stripe_invoice_id   VARCHAR(255) UNIQUE,
                          invoice_number      VARCHAR(50) UNIQUE NOT NULL,
                          status              invoice_status NOT NULL DEFAULT 'DRAFT',
                          amount_due_cents    INTEGER NOT NULL,
                          amount_paid_cents   INTEGER NOT NULL DEFAULT 0,
                          currency            VARCHAR(3) NOT NULL DEFAULT 'usd',
                          due_date            DATE,
                          paid_at             TIMESTAMPTZ,
                          period_start        TIMESTAMPTZ,
                          period_end          TIMESTAMPTZ,
                          pdf_url             VARCHAR(500),
                          line_items          JSONB NOT NULL DEFAULT '[]',
                          metadata            JSONB NOT NULL DEFAULT '{}',
                          created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                          updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_invoices_org ON invoices(organization_id);
CREATE INDEX idx_invoices_status ON invoices(status);
CREATE INDEX idx_invoices_stripe ON invoices(stripe_invoice_id) WHERE stripe_invoice_id IS NOT NULL;
CREATE INDEX idx_invoices_number ON invoices(invoice_number);

-- ─── PROJECTS ───────────────────────────────────────────────────────────────

CREATE TABLE projects (
                          id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                          organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
                          team_id         UUID REFERENCES teams(id) ON DELETE SET NULL,
                          name            VARCHAR(255) NOT NULL,
                          description     TEXT,
                          status          project_status NOT NULL DEFAULT 'PLANNING',
                          color           VARCHAR(7),
                          icon            VARCHAR(50),
                          start_date      DATE,
                          end_date        DATE,
                          is_public       BOOLEAN NOT NULL DEFAULT FALSE,
                          settings        JSONB NOT NULL DEFAULT '{}',
                          version         BIGINT NOT NULL DEFAULT 0,
                          created_by      UUID NOT NULL REFERENCES users(id),
                          created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                          updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                          deleted_at      TIMESTAMPTZ
);

CREATE INDEX idx_projects_org ON projects(organization_id);
CREATE INDEX idx_projects_team ON projects(team_id);
CREATE INDEX idx_projects_status ON projects(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_projects_created_by ON projects(created_by);

-- ─── TASKS ──────────────────────────────────────────────────────────────────

CREATE TABLE tasks (
                       id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                       project_id      UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
                       parent_task_id  UUID REFERENCES tasks(id) ON DELETE CASCADE,
                       title           VARCHAR(500) NOT NULL,
                       description     TEXT,
                       status          task_status NOT NULL DEFAULT 'BACKLOG',
                       priority        task_priority NOT NULL DEFAULT 'MEDIUM',
                       assignee_id     UUID REFERENCES users(id) ON DELETE SET NULL,
                       reporter_id     UUID NOT NULL REFERENCES users(id),
                       due_date        TIMESTAMPTZ,
                       estimated_hours DECIMAL(8,2),
                       actual_hours    DECIMAL(8,2),
                       tags            JSONB NOT NULL DEFAULT '[]',
                       attachments     JSONB NOT NULL DEFAULT '[]',
                       completed_at    TIMESTAMPTZ,
                       version         BIGINT NOT NULL DEFAULT 0,
                       created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                       updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                       deleted_at      TIMESTAMPTZ
);

CREATE INDEX idx_tasks_project ON tasks(project_id);
CREATE INDEX idx_tasks_assignee ON tasks(assignee_id) WHERE assignee_id IS NOT NULL;
CREATE INDEX idx_tasks_status ON tasks(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_tasks_priority ON tasks(priority);
CREATE INDEX idx_tasks_due_date ON tasks(due_date) WHERE due_date IS NOT NULL;
CREATE INDEX idx_tasks_parent ON tasks(parent_task_id) WHERE parent_task_id IS NOT NULL;

-- ─── COMMENTS ───────────────────────────────────────────────────────────────

CREATE TABLE comments (
                          id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                          task_id         UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
                          author_id       UUID NOT NULL REFERENCES users(id),
                          parent_id       UUID REFERENCES comments(id) ON DELETE CASCADE,
                          content         TEXT NOT NULL,
                          is_edited       BOOLEAN NOT NULL DEFAULT FALSE,
                          edited_at       TIMESTAMPTZ,
                          attachments     JSONB NOT NULL DEFAULT '[]',
                          reactions       JSONB NOT NULL DEFAULT '{}',
                          version         BIGINT NOT NULL DEFAULT 0,
                          created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                          updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                          deleted_at      TIMESTAMPTZ
);

CREATE INDEX idx_comments_task ON comments(task_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_comments_author ON comments(author_id);
CREATE INDEX idx_comments_parent ON comments(parent_id) WHERE parent_id IS NOT NULL;

-- ─── NOTIFICATIONS ──────────────────────────────────────────────────────────

CREATE TABLE notifications (
                               id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                               user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                               organization_id UUID REFERENCES organizations(id) ON DELETE CASCADE,
                               type            notification_type NOT NULL,
                               channel         notification_channel NOT NULL DEFAULT 'BOTH',
                               title           VARCHAR(255) NOT NULL,
                               body            TEXT NOT NULL,
                               action_url      VARCHAR(500),
                               is_read         BOOLEAN NOT NULL DEFAULT FALSE,
                               read_at         TIMESTAMPTZ,
                               metadata        JSONB NOT NULL DEFAULT '{}',
                               created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON notifications(user_id, is_read, created_at DESC);
CREATE INDEX idx_notifications_org ON notifications(organization_id) WHERE organization_id IS NOT NULL;
CREATE INDEX idx_notifications_type ON notifications(type);

-- ─── WEBHOOK EVENTS ─────────────────────────────────────────────────────────

CREATE TABLE webhook_events (
                                id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                                provider        VARCHAR(50) NOT NULL,
                                event_id        VARCHAR(255) UNIQUE NOT NULL,
                                event_type      VARCHAR(100) NOT NULL,
                                payload         JSONB NOT NULL,
                                processed       BOOLEAN NOT NULL DEFAULT FALSE,
                                processed_at    TIMESTAMPTZ,
                                error_message   TEXT,
                                retry_count     INTEGER NOT NULL DEFAULT 0,
                                created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_webhook_event_id ON webhook_events(event_id);
CREATE INDEX idx_webhook_processed ON webhook_events(processed, created_at);

-- ─── REFRESH TOKENS ─────────────────────────────────────────────────────────

CREATE TABLE refresh_tokens (
                                id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                                user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                                token_hash  VARCHAR(255) UNIQUE NOT NULL,
                                expires_at  TIMESTAMPTZ NOT NULL,
                                revoked     BOOLEAN NOT NULL DEFAULT FALSE,
                                revoked_at  TIMESTAMPTZ,
                                device_info VARCHAR(500),
                                ip_address  VARCHAR(45),
                                created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_refresh_tokens_user ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_hash ON refresh_tokens(token_hash) WHERE NOT revoked;
CREATE INDEX idx_refresh_tokens_expires ON refresh_tokens(expires_at) WHERE NOT revoked;

-- ─── OUTBOX (Transactional Outbox Pattern) ───────────────────────────────────

CREATE TABLE outbox_events (
                               id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
                               aggregate_type  VARCHAR(100) NOT NULL,
                               aggregate_id    VARCHAR(255) NOT NULL,
                               event_type      VARCHAR(100) NOT NULL,
                               payload         JSONB NOT NULL,
                               topic           VARCHAR(255) NOT NULL,
                               partition_key   VARCHAR(255),
                               processed       BOOLEAN NOT NULL DEFAULT FALSE,
                               processed_at    TIMESTAMPTZ,
                               error           TEXT,
                               retry_count     INTEGER NOT NULL DEFAULT 0,
                               created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_outbox_unprocessed ON outbox_events(created_at) WHERE NOT processed;
CREATE INDEX idx_outbox_aggregate ON outbox_events(aggregate_type, aggregate_id);

-- ─── FUNCTIONS ──────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION update_updated_at_column()
    RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at triggers
DO $$
DECLARE
    t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'organizations','users','organization_members','teams',
        'subscription_plans','subscriptions','payments','invoices',
        'projects','tasks','comments'
    ]
    LOOP
        EXECUTE format('
            CREATE TRIGGER trg_%s_updated_at
            BEFORE UPDATE ON %s
            FOR EACH ROW EXECUTE FUNCTION update_updated_at_column()
        ', t, t);
    END LOOP;
END;
$$;