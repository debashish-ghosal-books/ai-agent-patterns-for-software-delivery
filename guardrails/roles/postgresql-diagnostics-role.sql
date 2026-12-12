-- Read-only diagnostics role for an agent that queries one PostgreSQL database.
-- Guardrail layer 1. Privileges are the boundary: the role can read the
-- listed schema and nothing else. The settings below add time and session
-- limits; a session could override default_transaction_read_only itself,
-- so it backs up the grants and does not replace them.
CREATE ROLE agent_diag LOGIN CONNECTION LIMIT 2;

-- PUBLIC holds TEMPORARY on the database and EXECUTE on functions and
-- procedures by default, and every role inherits them. Revoke them from
-- PUBLIC and grant them back to the application role (app_user here).
REVOKE TEMPORARY ON DATABASE orders FROM PUBLIC;
GRANT TEMPORARY ON DATABASE orders TO app_user;
REVOKE EXECUTE ON ALL ROUTINES IN SCHEMA app FROM PUBLIC;
GRANT EXECUTE ON ALL ROUTINES IN SCHEMA app TO app_user;

-- The default EXECUTE for PUBLIC is global, so it is revoked without
-- IN SCHEMA: a per-schema REVOKE can't remove a global default.
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner
  REVOKE EXECUTE ON ROUTINES FROM PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app
  GRANT EXECUTE ON ROUTINES TO app_user;

GRANT CONNECT ON DATABASE orders TO agent_diag;
GRANT USAGE ON SCHEMA app TO agent_diag;
GRANT SELECT ON ALL TABLES IN SCHEMA app TO agent_diag;

-- Tables that app_owner creates later are readable too.
ALTER DEFAULT PRIVILEGES FOR ROLE app_owner IN SCHEMA app
  GRANT SELECT ON TABLES TO agent_diag;

ALTER ROLE agent_diag SET statement_timeout = '5s';
ALTER ROLE agent_diag SET idle_in_transaction_session_timeout = '30s';
ALTER ROLE agent_diag SET default_transaction_read_only = on;
