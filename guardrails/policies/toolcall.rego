# Agent tool-call authorization: a Policy Gate (P8) at the tool broker that
# enforces guardrail layer 1 (identity and least-privilege tool access).
package agents.toolcall

# Input, built by the tool broker from the authenticated identity and the call:
# {
#   "agent":    {"id": "svc-incident-brief"},
#   "tool":     {"name": "logs.query"},
#   "target":   {"environment": "production", "service": "checkout"},
#   "args":     {"window_minutes": 30},
#   "approval": {"id": "APR-1042"}
# }
# Data, loaded from reviewed files in version control, except approvals,
# which the broker loads from the approval store at query time:
# {
#   "grants":    {"svc-incident-brief": {"tier": 1, "tools": ["logs.query", "traces.query"]}},
#   "tools":     {"logs.query": {"mode": "read"}, "runbook.execute": {"mode": "write"}},
#   "runbooks":  {"restart-pod": {"version": "3", "services": ["checkout"]}},
#   "approvals": {"APR-1042": {"agent": "svc-remediate", "tool": "runbook.execute", "service": "checkout"}}
# }

max_query_window_minutes := 60

default allow := false

allow if count(deny) == 0

agent_id := object.get(input, ["agent", "id"], "")

tool_name := object.get(input, ["tool", "name"], "")

grant := data.grants[agent_id]

# The mode comes from the tool catalog, never from the request.
tool_mode := data.tools[tool_name].mode

# Read fields through object.get or a helper rule. A missing field passed
# to sprintf, to a function or to "in" leaves the whole deny rule undefined,
# even under "not", and an undefined deny rule allows the call.
deny contains "request has no agent identity" if agent_id == ""

deny contains "request has no tool name" if tool_name == ""

deny contains msg if {
	agent_id != ""
	not grant
	msg := sprintf("identity %q has no grant", [agent_id])
}

deny contains msg if {
	grant
	not object.get(grant, "tier", 0) in {1, 2, 3}
	msg := sprintf("grant for %q has no tier of 1, 2 or 3", [agent_id])
}

deny contains msg if {
	tool_name != ""
	not tool_mode
	msg := sprintf("tool %q is not in the tool catalog", [tool_name])
}

deny contains msg if {
	grant
	tool_name != ""
	not tool_name in object.get(grant, "tools", [])
	msg := sprintf("tool %q is not granted to %q", [tool_name, agent_id])
}

deny contains msg if {
	grant.tier == 1
	tool_mode != "read"
	msg := sprintf("Tier 1 workflow %q may not call %s tool %q", [agent_id, tool_mode, tool_name])
}

deny contains msg if {
	grant.tier == 2
	tool_mode == "write"
	not approval_recorded
	msg := sprintf("Tier 2 write %q has no recorded human approval for this identity, tool and service", [tool_name])
}

deny contains "runbook call is missing runbook_id, version or target service" if {
	tool_name == "runbook.execute"
	not runbook_fields_present
}

deny contains msg if {
	tool_name == "runbook.execute"
	runbook_fields_present
	not runbook_action_approved
	msg := sprintf("runbook %q version %q is not approved for service %q", [input.args.runbook_id, input.args.version, input.target.service])
}

deny contains msg if {
	endswith(tool_name, ".query")
	not valid_window
	msg := sprintf("query tool %q needs a time window between 1 and %d minutes", [tool_name, max_query_window_minutes])
}

valid_window if {
	w := input.args.window_minutes
	is_number(w)
	w > 0
	w <= max_query_window_minutes
}

runbook_fields_present if {
	is_string(input.args.runbook_id)
	is_string(input.args.version)
	is_string(input.target.service)
}

runbook_action_approved if {
	runbook := data.runbooks[input.args.runbook_id]
	runbook.version == input.args.version
	input.target.service in runbook.services
}

approval_recorded if {
	a := data.approvals[input.approval.id]
	a.agent == agent_id
	a.tool == tool_name
	a.service == input.target.service
}
