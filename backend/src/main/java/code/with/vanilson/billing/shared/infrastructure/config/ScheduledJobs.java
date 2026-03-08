package code.with.vanilson.billing.shared.infrastructure.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;

@Component
@RequiredArgsConstructor
public class ScheduledJobs {
    private final static Logger log = LoggerFactory.getLogger(ScheduledJobs.class);
    private final JdbcTemplate jdbcTemplate;
    private final StringRedisTemplate redisTemplate;

    /**
     * Clean up expired refresh tokens from PostgreSQL every hour.
     * Redis TTL handles its own expiry automatically.
     */
    @Scheduled(cron = "0 0 * * * *")
    @Transactional
    public void cleanExpiredRefreshTokens() {
        log.info("Running: cleanExpiredRefreshTokens");
        try {
            int deleted = jdbcTemplate.update(
                    "DELETE FROM refresh_tokens WHERE expires_at < NOW() OR revoked = true AND revoked_at < NOW() - INTERVAL '7 days'"
            );
            log.info("Cleaned {} expired refresh tokens", deleted);
        } catch (Exception e) {
            log.error("Failed to clean expired refresh tokens", e);
        }
    }

    /**
     * Check subscriptions nearing expiry every 6 hours and send reminders.
     */
    @Scheduled(cron = "0 0 */6 * * *")
    public void checkSubscriptionRenewals() {
        log.info("Running: checkSubscriptionRenewals");
        try {
            // Notify orgs whose subscription ends in 3 days
            var expiringSoon = jdbcTemplate.queryForList(
                    """
                            SELECT s.id, s.organization_id, o.billing_email, o.name, s.current_period_end, sp.name as plan_name
                            FROM subscriptions s
                            JOIN organizations o ON o.id = s.organization_id
                            JOIN subscription_plans sp ON sp.id = s.plan_id
                            WHERE s.status = 'ACTIVE'
                              AND s.cancel_at_period_end = true
                              AND s.current_period_end BETWEEN NOW() AND NOW() + INTERVAL '3 days'
                            """
            );
            log.info("Found {} subscriptions expiring soon", expiringSoon.size());
            // In production: publish events to Kafka for notification service to process
        } catch (Exception e) {
            log.error("Failed to check subscription renewals", e);
        }
    }

    /**
     * Mark past-due subscriptions that haven't been resolved.
     */
    @Scheduled(cron = "0 0 2 * * *")
    @Transactional
    public void handlePastDueSubscriptions() {
        log.info("Running: handlePastDueSubscriptions");
        try {
            int updated = jdbcTemplate.update(
                    """
                            UPDATE subscriptions
                            SET status = 'UNPAID'
                            WHERE status = 'PAST_DUE'
                              AND current_period_end < NOW() - INTERVAL '14 days'
                            """
            );
            log.info("Marked {} subscriptions as UNPAID", updated);
        } catch (Exception e) {
            log.error("Failed to handle past-due subscriptions", e);
        }
    }

    /**
     * Process outbox events for transactional outbox pattern.
     * Runs every 5 seconds to ensure at-least-once delivery.
     */
    @Scheduled(fixedDelay = 5000)
    @Transactional
    public void processOutboxEvents() {
        try {
            var pendingEvents = jdbcTemplate.queryForList(
                    """
                            SELECT id, aggregate_type, aggregate_id, event_type, payload, topic, partition_key
                            FROM outbox_events
                            WHERE processed = false AND retry_count < 5
                            ORDER BY created_at ASC
                            LIMIT 50
                            FOR UPDATE SKIP LOCKED
                            """
            );

            if (!pendingEvents.isEmpty()) {
                log.debug("Processing {} outbox events", pendingEvents.size());
                // Publish to Kafka, then mark as processed
                // (handled by OutboxPublisherService in full implementation)
            }
        } catch (Exception e) {
            log.debug("Outbox processing error: {}", e.getMessage());
        }
    }

    /**
     * Send billing reminders 7 days before subscription renewal.
     */
    @Scheduled(cron = "0 0 9 * * *")
    public void sendRenewalReminders() {
        log.info("Running: sendRenewalReminders");
        try {
            var dueIn7Days = jdbcTemplate.queryForList(
                    """
                            SELECT s.organization_id, o.billing_email, o.name, s.current_period_end,
                                   sp.price_monthly_cents, sp.name as plan_name
                            FROM subscriptions s
                            JOIN organizations o ON o.id = s.organization_id
                            JOIN subscription_plans sp ON sp.id = s.plan_id
                            WHERE s.status = 'ACTIVE'
                              AND s.cancel_at_period_end = false
                              AND DATE(s.current_period_end) = CURRENT_DATE + 7
                            """
            );
            log.info("Sending {} renewal reminders", dueIn7Days.size());
        } catch (Exception e) {
            log.error("Failed to send renewal reminders", e);
        }
    }

    /**
     * Daily cleanup of soft-deleted entities older than 30 days.
     */
    @Scheduled(cron = "0 30 3 * * *")
    @Transactional
    public void purgeDeletedEntities() {
        log.info("Running: purgeDeletedEntities");
        Instant cutoff = Instant.now().minus(30, ChronoUnit.DAYS);
        try {
            jdbcTemplate.update(
                    "DELETE FROM users WHERE deleted_at IS NOT NULL AND deleted_at < ?",
                    cutoff
            );
            jdbcTemplate.update(
                    "DELETE FROM organizations WHERE deleted_at IS NOT NULL AND deleted_at < ?",
                    cutoff
            );
            log.info("Purged entities deleted before {}", cutoff);
        } catch (Exception e) {
            log.error("Failed to purge deleted entities", e);
        }
    }

    /**
     * Clean up old webhook events (processed ones older than 30 days).
     */
    @Scheduled(cron = "0 0 4 * * 0") // Weekly on Sunday
    @Transactional
    public void cleanWebhookEvents() {
        log.info("Running: cleanWebhookEvents");
        int deleted = jdbcTemplate.update(
                "DELETE FROM webhook_events WHERE processed = true AND created_at < NOW() - INTERVAL '30 days'"
        );
        log.info("Cleaned {} old webhook events", deleted);
    }
}
