CREATE TABLE agent_runs (
    tenant_id STRING NOT NULL,
    run_id UUID NOT NULL,
    state STRING NOT NULL DEFAULT 'queued' CHECK (state IN ('queued','running','waiting','succeeded','failed','cancelled')),
    version INT8 NOT NULL DEFAULT 0 CHECK (version >= 0),
    last_transition UUID,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (tenant_id,run_id)
);

-- Returns a row only for a new legal transition with the expected version.
-- On ambiguous commit, read current state and compare last_transition;
-- a later transition may already have superseded it.
PREPARE advance_agent_run (STRING, UUID, INT8, STRING, UUID) AS
UPDATE agent_runs SET state=$4, version=version+1, last_transition=$5,
    changed_at=statement_timestamp()
WHERE tenant_id=$1 AND run_id=$2 AND version=$3 AND $5 IS NOT NULL
    AND version < 9223372036854775807
    AND last_transition IS DISTINCT FROM $5
    AND (
        (state='queued' AND $4 IN ('running','cancelled')) OR
        (state='running' AND $4 IN ('waiting','succeeded','failed','cancelled')) OR
        (state='waiting' AND $4 IN ('running','failed','cancelled'))
    )
RETURNING state,version,last_transition,changed_at;
