CREATE TABLE agent_state_assertions (ok BOOL NOT NULL CHECK(ok));
INSERT INTO agent_runs(tenant_id,run_id) VALUES
('a','00000000-0000-0000-0000-000000000001'),('b','00000000-0000-0000-0000-000000000001');
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',0,'succeeded','10000000-0000-0000-0000-000000000001');
INSERT INTO agent_state_assertions SELECT count(*)=2 FROM agent_runs WHERE state='queued' AND version=0;
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',0,'running','10000000-0000-0000-0000-000000000001');
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',0,'failed','20000000-0000-0000-0000-000000000001');
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',1,'waiting','10000000-0000-0000-0000-000000000001');
INSERT INTO agent_state_assertions SELECT count(*)=1 FROM agent_runs WHERE tenant_id='a' AND state='running' AND version=1;
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',1,'waiting','30000000-0000-0000-0000-000000000001');
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',2,'running','40000000-0000-0000-0000-000000000001');
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',3,'succeeded','50000000-0000-0000-0000-000000000001');
EXECUTE advance_agent_run('a','00000000-0000-0000-0000-000000000001',4,'running','60000000-0000-0000-0000-000000000001');
INSERT INTO agent_state_assertions SELECT count(*)=1 FROM agent_runs WHERE tenant_id='a' AND state='succeeded' AND version=4;
INSERT INTO agent_state_assertions SELECT count(*)=1 FROM agent_runs WHERE tenant_id='b' AND state='queued' AND version=0;
