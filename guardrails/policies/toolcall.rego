# Agent tool-call authorization: a Policy Gate (P8) at the tool broker that
# enforces guardrail layer 1 (identity and least-privilege tool access).
package agents.toolcall

# Input, built by the tool broker from the authenticated identity and the call:
# {
#   "agent":    {"id": "svc-incident-brief"},
#   "tool":     {"name": "logs.query", "mode": "read"},
#   "target":   {"environment": "production", "service": "checkout"},
#   "args":     {"window_minutes": 30},
#   "approval": {"id": "APR-1042"}
# }
# Data, loaded from a reviewed file in version control:
# {
#   "grants":   {"svc-incident-brief": {"tier": 1, "tools": ["logs.query", "traces.query"]}},
#   "runbooks": {"restart-pod": {"version": "3", "services": ["checkout"]}}
# }

max_query_window_minutes := 60

default allow := false

allow if count(deny) == 0

grant := data.grants[input.agent.id]

deny contains msg if {
	not grant
	msg := sprintf("identity %q has no grant", [input.agent.id])
}

deny contains msg if {
	grant
	not input.tool.name in grant.tools
	msg := sprintf("tool %q is not granted to %q", [input.tool.name, input.agent.id])
}

deny contains msg if {
	grant.tier == 1
	input.tool.mode != "read"
	msg := sprintf("Tier 1 workflow %q may not call %s tool %q", [input.agent.id, input.tool.mode, input.tool.name])
}

deny contains msg if {
	grant.tier == 2
	input.tool.mode == "write"
	not input.approval.id
	msg := sprintf("Tier 2 write %q has no recorded human approval", [input.tool.name])
}

deny contains msg if {
	input.tool.name == "runbook.execute"
	not runbook_action_approved
	msg := sprintf("runbook %q version %q is not approved for service %q", [input.args.runbook_id, input.args.version, input.target.service])
}

deny contains msg if {
	endswith(input.tool.name, ".query")
	not input.args.window_minutes
	msg := sprintf("query tool %q called without a time window", [input.tool.name])
}

deny contains msg if {
	endswith(input.tool.name, ".query")
	input.args.window_minutes > max_query_window_minutes
	msg := sprintf("query window of %d minutes exceeds %d", [input.args.window_minutes, max_query_window_minutes])
}

runbook_action_approved if {
	runbook := data.runbooks[input.args.runbook_id]
	runbook.version == input.args.version
	input.target.service in runbook.services
}
