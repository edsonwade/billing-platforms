-- ═══════════════════════════════════════════════════════════════════════════
-- V2__seed_data.sql - Initial seed data for the platform
-- ═══════════════════════════════════════════════════════════════════════════

-- Subscription Plans
INSERT INTO subscription_plans (id, name, slug, description, price_monthly_cents, price_yearly_cents, max_members,
                                max_projects, max_storage_gb, features, sort_order)
VALUES (uuid_generate_v4(), 'Free', 'free', 'Perfect for individuals and small teams getting started', 0, 0, 3, 2, 1,
        '["Up to 3 members", "2 projects", "1 GB storage", "Basic analytics", "Email support"]', 1),

       (uuid_generate_v4(), 'Starter', 'starter', 'Great for growing teams who need more power', 2900, 24900, 10, 10,
        10,
        '["Up to 10 members", "10 projects", "10 GB storage", "Advanced analytics", "Priority email support", "API access", "Custom integrations"]',
        2),

       (uuid_generate_v4(), 'Professional', 'professional', 'For teams that need advanced features and collaboration',
        7900, 69900, 50, 100, 100,
        '["Up to 50 members", "Unlimited projects", "100 GB storage", "Full analytics suite", "Priority support", "API access", "SSO", "Audit logs", "Custom roles"]',
        3),

       (uuid_generate_v4(), 'Enterprise', 'enterprise', 'Custom solution for large organizations', 29900, 299900, 999,
        9999, 1000,
        '["Unlimited members", "Unlimited projects", "1 TB storage", "Enterprise analytics", "24/7 dedicated support", "SLA guarantee", "Custom SSO", "Advanced audit logs", "Custom integrations", "Dedicated infrastructure"]',
        4);
-- Super Admin User (password: Admin@123456)
INSERT INTO organizations (id, slug, name, description, plan, status, billing_email, max_members, max_projects,
                           max_storage_gb)
VALUES ('00000000-0000-0000-0000-000000000001', 'platform-admin', 'Platform Administration',
        'Internal platform administration organization', 'ENTERPRISE', 'ACTIVE', 'admin@saas-billing.com', 999, 9999,
        1000);

INSERT INTO users (id, email, email_verified, password_hash, first_name, last_name, status)
VALUES ('00000000-0000-0000-0000-000000000001', 'admin@saas-billing.com', true,
        '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewYhqzMRO5V8v2Iy', 'Platform', 'Admin', 'ACTIVE');

INSERT INTO organization_members (organization_id, user_id, role, joined_at)
VALUES ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'SUPER_ADMIN', NOW());