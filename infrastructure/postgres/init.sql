-- PostgreSQL initialization
-- Extensions are created in Flyway migrations, this handles any pre-migration setup

-- Increase max connections for connection pooling
ALTER SYSTEM SET max_connections = 200;
ALTER SYSTEM SET shared_buffers = '256MB';
ALTER SYSTEM SET work_mem = '16MB';
ALTER SYSTEM SET maintenance_work_mem = '128MB';

SELECT pg_reload_conf();