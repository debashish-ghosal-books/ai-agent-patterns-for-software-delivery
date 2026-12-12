package agents.toolcall_test

import data.agents.toolcall

grants := {
	"svc-incident-brief": {"tier": 1, "tools": ["logs.query", "runbook.execute"]},
	"svc-remediate-t2": {"tier": 2, "tools": ["runbook.execute"]},
	"svc-remediate-t3": {"tier": 3, "tools": ["runbook.execute"]},
}

tools := {"logs.query": {"mode": "read"}, "runbook.execute": {"mode": "write"}}

runbooks := {"restart-pod": {"version": "3", "services": ["checkout"]}}

approvals := {"APR-1042": {"agent": "svc-remediate-t2", "tool": "runbook.execute", "service": "checkout"}}

call(agent, tool, args) := {
	"agent": {"id": agent},
	"tool": {"name": tool},
	"target": {"environment": "production", "service": "checkout"},
	"args": args,
}

restart := {"runbook_id": "restart-pod", "version": "3"}

test_bounded_read_allowed if {
	toolcall.allow with input as call("svc-incident-brief", "logs.query", {"window_minutes": 30})
		with data.grants as grants with data.tools as tools
}

test_unbounded_read_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "logs.query", {})
		with data.grants as grants with data.tools as tools
}

test_zero_window_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "logs.query", {"window_minutes": 0})
		with data.grants as grants with data.tools as tools
}

test_wide_window_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "logs.query", {"window_minutes": 600})
		with data.grants as grants with data.tools as tools
}

test_ungranted_tool_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "db.write", {})
		with data.grants as grants with data.tools as tools
}

test_tier1_write_denied if {
	not toolcall.allow with input as call("svc-incident-brief", "runbook.execute", restart)
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
}

test_unknown_identity_denied if {
	not toolcall.allow with input as call("svc-unknown", "logs.query", {"window_minutes": 5})
		with data.grants as grants with data.tools as tools
}

test_missing_identity_denied if {
	not toolcall.allow with input as {"tool": {"name": "logs.query"}, "args": {"window_minutes": 5}}
		with data.grants as grants with data.tools as tools
}

test_wrong_runbook_version_denied if {
	not toolcall.allow with input as call("svc-remediate-t3", "runbook.execute", {"runbook_id": "restart-pod", "version": "2"})
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
}

test_runbook_without_args_denied if {
	not toolcall.allow with input as call("svc-remediate-t3", "runbook.execute", {})
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
}

test_runbook_without_service_denied if {
	not toolcall.allow with input as {"agent": {"id": "svc-remediate-t3"}, "tool": {"name": "runbook.execute"}, "args": restart}
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
}

test_tier3_approved_runbook_allowed if {
	toolcall.allow with input as call("svc-remediate-t3", "runbook.execute", restart)
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
}

test_tier2_write_without_approval_denied if {
	not toolcall.allow with input as call("svc-remediate-t2", "runbook.execute", restart)
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
		with data.approvals as approvals
}

test_tier2_write_with_unknown_approval_denied if {
	not toolcall.allow with input as object.union(call("svc-remediate-t2", "runbook.execute", restart), {"approval": {"id": "APR-9999"}})
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
		with data.approvals as approvals
}

test_tier2_write_with_recorded_approval_allowed if {
	toolcall.allow with input as object.union(call("svc-remediate-t2", "runbook.execute", restart), {"approval": {"id": "APR-1042"}})
		with data.grants as grants with data.tools as tools with data.runbooks as runbooks
		with data.approvals as approvals
}

test_grant_without_tier_denied if {
	not toolcall.allow with input as call("svc-bad", "runbook.execute", restart)
		with data.grants as {"svc-bad": {"tools": ["runbook.execute"]}}
		with data.tools as tools with data.runbooks as runbooks
}

test_grant_without_tools_denied if {
	not toolcall.allow with input as call("svc-bad", "runbook.execute", restart)
		with data.grants as {"svc-bad": {"tier": 3}}
		with data.tools as tools with data.runbooks as runbooks
}
