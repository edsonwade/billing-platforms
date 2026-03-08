// MongoDB initialization - creates indexes for audit logs
db = db.getSiblingDB('saas_audit');

db.createCollection('audit_logs');
db.audit_logs.createIndex({ "user_id": 1 });
db.audit_logs.createIndex({ "organization_id": 1 });
db.audit_logs.createIndex({ "entity_type": 1, "entity_id": 1 });
db.audit_logs.createIndex({ "action": 1 });
db.audit_logs.createIndex({ "timestamp": -1 });
db.audit_logs.createIndex({ "timestamp": -1, "organization_id": 1 });

db.createCollection('activity_logs');
db.activity_logs.createIndex({ "user_id": 1, "created_at": -1 });
db.activity_logs.createIndex({ "organization_id": 1, "created_at": -1 });

db.createCollection('analytics_events');
db.analytics_events.createIndex({ "organization_id": 1, "event_type": 1, "created_at": -1 });
db.analytics_events.createIndex({ "created_at": 1 }, { expireAfterSeconds: 7776000 }); // 90 days TTL

print('MongoDB initialized successfully');