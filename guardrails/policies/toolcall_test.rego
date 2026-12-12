package agents.toolcall_test

import data.agents.toolcall

grants := {
	"svc-incident-brief": {"tier": 1, "tools": ["logs.query"]},
	"svc-remediate-t2": {"tier": 2, "tools": ["runbook.execute"]},
	"svc-remediate-t3": {"tier": 3, "tools": ["runbook.execute"]},
}

runbooks := {"restart-pod": {"version": "3", "services": ["checkout"]}}

call(agent, tool, mode, args) := {
	"agent": {"id": agent},
	"tool": {"name": tool, "mode": mode},
	"target": {"environment": "production", "service": "checkout"},
	"args": args,
}

test_bounded_read_allowed if {
	toolcall.allow with input as call("svc-incident-brief", "logs.query", "read", {"window_minutes": 30})
		with data.grants as grants
}

test_unbounded_read_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "logs.query", "read", {})
		with data.grants as grants
}

test_wide_window_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "logs.query", "read", {"window_minutes": 600})
		with data.grants as grants
}

test_ungranted_tool_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "db.write", "write", {})
		with data.grants as grants
}

test_unknown_identity_denied if {
	not toolcall.allow with input as call("svc-unknown", "logs.query", "read", {"window_minutes": 5})
		with data.grants as grants
}

test_wrong_runbook_version_denied if {
	not toolcall.allow with input as call("svc-remediate-t3", "runbook.execute", "write", {"runbook_id": "restart-pod", "version": "2"})
		with data.grants as grants
		with data.runbooks as runbooks
}

test_tier3_approved_runbook_allowed if {
	toolcall.allow with input as call("svc-remediate-t3", "runbook.execute", "write", {"runbook_id": "restart-pod", "version": "3"})
		with data.grants as grants
		with data.runbooks as runbooks
}

test_tier2_write_without_approval_denied if {
	not toolcall.allow with input as call("svc-remediate-t2", "runbook.execute", "write", {"runbook_id": "restart-pod", "version": "3"})
		with data.grants as grants
		with data.runbooks as runbooks
}

test_tier2_write_with_approval_allowed if {
	toolcall.allow with input as object.union(
		call("svc-remediate-t2", "runbook.execute", "write", {"runbook_id": "restart-pod", "version": "3"}),
		{"approval": {"id": "APR-1042"}},
	)
		with data.grants as grants
		with data.runbooks as runbooks
}
