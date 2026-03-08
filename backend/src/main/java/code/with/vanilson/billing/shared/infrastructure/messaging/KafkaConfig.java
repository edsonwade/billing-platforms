package code.with.vanilson.billing.shared.infrastructure.messaging;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.kafka.clients.admin.NewTopic;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.kafka.config.TopicBuilder;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.kafka.support.SendResult;
import org.springframework.stereotype.Service;

import java.util.concurrent.CompletableFuture;

/**
 * Kafka Topics - centralized topic definitions
 */
@Configuration
class KafkaTopicConfig {

    public static final String TOPIC_USER_EVENTS = "saas.user.events";
    public static final String TOPIC_BILLING_EVENTS = "saas.billing.events";
    public static final String TOPIC_PROJECT_EVENTS = "saas.project.events";
    public static final String TOPIC_TASK_EVENTS = "saas.task.events";
    public static final String TOPIC_NOTIFICATION_EVENTS = "saas.notification.events";
    public static final String TOPIC_AUDIT_EVENTS = "saas.audit.events";
    public static final String TOPIC_EMAIL_EVENTS = "saas.email.events";
    public static final String TOPIC_ANALYTICS_EVENTS = "saas.analytics.events";

    @Bean
    public NewTopic userEventsTopic() {
        return TopicBuilder.name(TOPIC_USER_EVENTS).partitions(3).replicas(1).build();
    }

    @Bean
    public NewTopic billingEventsTopic() {
        return TopicBuilder.name(TOPIC_BILLING_EVENTS).partitions(3).replicas(1).build();
    }

    @Bean
    public NewTopic projectEventsTopic() {
        return TopicBuilder.name(TOPIC_PROJECT_EVENTS).partitions(3).replicas(1).build();
    }

    @Bean
    public NewTopic taskEventsTopic() {
        return TopicBuilder.name(TOPIC_TASK_EVENTS).partitions(6).replicas(1).build();
    }

    @Bean
    public NewTopic notificationEventsTopic() {
        return TopicBuilder.name(TOPIC_NOTIFICATION_EVENTS).partitions(3).replicas(1).build();
    }

    @Bean
    public NewTopic auditEventsTopic() {
        return TopicBuilder.name(TOPIC_AUDIT_EVENTS).partitions(3).replicas(1).build();
    }

    @Bean
    public NewTopic emailEventsTopic() {
        return TopicBuilder.name(TOPIC_EMAIL_EVENTS).partitions(3).replicas(1).build();
    }

    @Bean
    public NewTopic analyticsEventsTopic() {
        return TopicBuilder.name(TOPIC_ANALYTICS_EVENTS).partitions(6).replicas(1).build();
    }
}

/**
 * Generic Kafka event publisher with error handling and logging.
 */
@Slf4j
@Service
@RequiredArgsConstructor
class KafkaEventPublisher {

    private final KafkaTemplate<String, Object> kafkaTemplate;

    public void publish(String topic, String partitionKey, Object event) {
        CompletableFuture<SendResult<String, Object>> future =
                kafkaTemplate.send(topic, partitionKey, event);

        future.whenComplete((result, ex) -> {
            if (ex != null) {
                log.error("Failed to publish event to topic [{}] with key [{}]: {}",
                        topic, partitionKey, ex.getMessage(), ex);
            } else {
                log.debug("Published event to topic [{}] partition [{}] offset [{}]",
                        topic,
                        result.getRecordMetadata().partition(),
                        result.getRecordMetadata().offset());
            }
        });
    }

    public void publishUserEvent(String userId, Object event) {
        publish(KafkaTopicConfig.TOPIC_USER_EVENTS, userId, event);
    }

    public void publishBillingEvent(String organizationId, Object event) {
        publish(KafkaTopicConfig.TOPIC_BILLING_EVENTS, organizationId, event);
    }

    public void publishProjectEvent(String projectId, Object event) {
        publish(KafkaTopicConfig.TOPIC_PROJECT_EVENTS, projectId, event);
    }

    public void publishTaskEvent(String taskId, Object event) {
        publish(KafkaTopicConfig.TOPIC_TASK_EVENTS, taskId, event);
    }

    public void publishNotificationEvent(String userId, Object event) {
        publish(KafkaTopicConfig.TOPIC_NOTIFICATION_EVENTS, userId, event);
    }

    public void publishAuditEvent(String aggregateId, Object event) {
        publish(KafkaTopicConfig.TOPIC_AUDIT_EVENTS, aggregateId, event);
    }

    public void publishEmailEvent(String recipientId, Object event) {
        publish(KafkaTopicConfig.TOPIC_EMAIL_EVENTS, recipientId, event);
    }
}
