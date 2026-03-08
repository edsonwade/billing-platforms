package code.with.vanilson.billing.shared.infrastructure.messaging;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.util.UUID;

/**
 * Base domain event. All Kafka events extend this class.
 * Events are immutable records of things that happened.
 */
@Getter
@NoArgsConstructor
@AllArgsConstructor
abstract class DomainEvent {
    private String eventId = UUID.randomUUID().toString();
    private String eventType;
    private Instant occurredAt = Instant.now();
    private String correlationId;
    private String source = "saas-billing-platform";
}

// ═══════════════════════════════════════════════════════════════════
// AUTH EVENTS
// ═══════════════════════════════════════════════════════════════════

@Getter
@NoArgsConstructor
class UserRegisteredEvent extends DomainEvent {
    private UUID userId;
    private String email;
    private String firstName;
    private String verificationToken;

    @Builder
    public UserRegisteredEvent(UUID userId, String email, String firstName, String verificationToken) {
        super(UUID.randomUUID().toString(), "UserRegistered", Instant.now(), null, "saas-billing-platform");
        this.userId = userId;
        this.email = email;
        this.firstName = firstName;
        this.verificationToken = verificationToken;
    }
}

@Getter
@NoArgsConstructor
class UserLoggedInEvent extends DomainEvent {
    private UUID userId;
    private String email;
    private String ipAddress;

    @Builder
    public UserLoggedInEvent(UUID userId, String email, String ipAddress) {
        super(UUID.randomUUID().toString(), "UserLoggedIn", Instant.now(), null, "saas-billing-platform");
        this.userId = userId;
        this.email = email;
        this.ipAddress = ipAddress;
    }
}

// ═══════════════════════════════════════════════════════════════════
// BILLING EVENTS
// ═══════════════════════════════════════════════════════════════════

@Getter
@NoArgsConstructor
class PaymentSucceededEvent extends DomainEvent {
    private UUID paymentId;
    private UUID organizationId;
    private String organizationName;
    private String billingEmail;
    private int amountCents;
    private String currency;
    private String invoiceNumber;

    @Builder
    public PaymentSucceededEvent(UUID paymentId, UUID organizationId, String organizationName,
                                 String billingEmail, int amountCents, String currency, String invoiceNumber) {
        super(UUID.randomUUID().toString(), "PaymentSucceeded", Instant.now(), null, "saas-billing-platform");
        this.paymentId = paymentId;
        this.organizationId = organizationId;
        this.organizationName = organizationName;
        this.billingEmail = billingEmail;
        this.amountCents = amountCents;
        this.currency = currency;
        this.invoiceNumber = invoiceNumber;
    }
}

@Getter
@NoArgsConstructor
class PaymentFailedEvent extends DomainEvent {
    private UUID paymentId;
    private UUID organizationId;
    private String billingEmail;
    private String failureReason;
    private int amountCents;

    @Builder
    public PaymentFailedEvent(UUID paymentId, UUID organizationId, String billingEmail,
                              String failureReason, int amountCents) {
        super(UUID.randomUUID().toString(), "PaymentFailed", Instant.now(), null, "saas-billing-platform");
        this.paymentId = paymentId;
        this.organizationId = organizationId;
        this.billingEmail = billingEmail;
        this.failureReason = failureReason;
        this.amountCents = amountCents;
    }
}

@Getter
@NoArgsConstructor
class SubscriptionCreatedEvent extends DomainEvent {
    private UUID subscriptionId;
    private UUID organizationId;
    private String planName;
    private String billingCycle;

    @Builder
    public SubscriptionCreatedEvent(UUID subscriptionId, UUID organizationId, String planName, String billingCycle) {
        super(UUID.randomUUID().toString(), "SubscriptionCreated", Instant.now(), null, "saas-billing-platform");
        this.subscriptionId = subscriptionId;
        this.organizationId = organizationId;
        this.planName = planName;
        this.billingCycle = billingCycle;
    }
}

// ═══════════════════════════════════════════════════════════════════
// PROJECT/TASK EVENTS
// ═══════════════════════════════════════════════════════════════════

@Getter
@NoArgsConstructor
class ProjectCreatedEvent extends DomainEvent {
    private UUID projectId;
    private UUID organizationId;
    private UUID createdBy;
    private String projectName;

    @Builder
    public ProjectCreatedEvent(UUID projectId, UUID organizationId, UUID createdBy, String projectName) {
        super(UUID.randomUUID().toString(), "ProjectCreated", Instant.now(), null, "saas-billing-platform");
        this.projectId = projectId;
        this.organizationId = organizationId;
        this.createdBy = createdBy;
        this.projectName = projectName;
    }
}

@Getter
@NoArgsConstructor
class TaskCreatedEvent extends DomainEvent {
    private UUID taskId;
    private UUID projectId;
    private UUID organizationId;
    private UUID createdBy;
    private UUID assigneeId;
    private String taskTitle;

    @Builder
    public TaskCreatedEvent(UUID taskId, UUID projectId, UUID organizationId,
                            UUID createdBy, UUID assigneeId, String taskTitle) {
        super(UUID.randomUUID().toString(), "TaskCreated", Instant.now(), null, "saas-billing-platform");
        this.taskId = taskId;
        this.projectId = projectId;
        this.organizationId = organizationId;
        this.createdBy = createdBy;
        this.assigneeId = assigneeId;
        this.taskTitle = taskTitle;
    }
}

@Getter
@NoArgsConstructor
class TaskCompletedEvent extends DomainEvent {
    private UUID taskId;
    private UUID projectId;
    private UUID organizationId;
    private UUID completedBy;
    private String taskTitle;

    @Builder
    public TaskCompletedEvent(UUID taskId, UUID projectId, UUID organizationId,
                              UUID completedBy, String taskTitle) {
        super(UUID.randomUUID().toString(), "TaskCompleted", Instant.now(), null, "saas-billing-platform");
        this.taskId = taskId;
        this.projectId = projectId;
        this.organizationId = organizationId;
        this.completedBy = completedBy;
        this.taskTitle = taskTitle;
    }
}

// ═══════════════════════════════════════════════════════════════════
// NOTIFICATION EVENTS
// ═══════════════════════════════════════════════════════════════════

@Getter
@NoArgsConstructor
class NotificationCreatedEvent extends DomainEvent {
    private UUID notificationId;
    private UUID userId;
    private String email;
    private String type;
    private String channel;
    private String title;
    private String body;

    @Builder
    public NotificationCreatedEvent(UUID notificationId, UUID userId, String email,
                                    String type, String channel, String title, String body) {
        super(UUID.randomUUID().toString(), "NotificationCreated", Instant.now(), null, "saas-billing-platform");
        this.notificationId = notificationId;
        this.userId = userId;
        this.email = email;
        this.type = type;
        this.channel = channel;
        this.title = title;
        this.body = body;
    }
}
