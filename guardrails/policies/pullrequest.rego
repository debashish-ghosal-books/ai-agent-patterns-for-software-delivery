# Blast-radius check on agent pull requests: a Policy Gate (P8) run in CI that
# enforces the guardrail layer 4 limits (blast radius, rate and cost limits).
package agents.pullrequest

# Input, built by a CI step from the code host's API:
# {
#   "author":            {"login": "svc-dep-patcher", "is_agent": true},
#   "team":              "payments",
#   "open_agent_prs":    {"payments": 3},
#   "files":             [{"path": "go.mod", "additions": 1, "deletions": 1}]
# }

limits := {
	"max_files_changed": 20,
	"max_lines_changed": 400,
	"max_open_agent_prs_per_team": 5,
	"protected_paths": [".github/workflows/", "infra/prod/", "db/migrations/", "CODEOWNERS"],
}

lines_changed := sum([n | some f in input.files; n := f.additions + f.deletions])

# A missing field must block, not pass: read it through object.get and give
# each one a rule with a fixed message.
deny contains "input does not say whether the author is an agent" if {
	not is_boolean(object.get(input, ["author", "is_agent"], null))
}

deny contains "agent PR input has no list of files" if {
	input.author.is_agent
	not is_array(object.get(input, "files", null))
}

deny contains msg if {
	input.author.is_agent
	some f in object.get(input, "files", [])
	not is_number(object.get(f, "additions", null))
	msg := sprintf("file %q has no count of added lines", [object.get(f, "path", "")])
}

deny contains msg if {
	input.author.is_agent
	some f in object.get(input, "files", [])
	not is_number(object.get(f, "deletions", null))
	msg := sprintf("file %q has no count of deleted lines", [object.get(f, "path", "")])
}

deny contains "agent PR input has no team or no open agent PR counts" if {
	input.author.is_agent
	not is_string(object.get(input, "team", null))
}

deny contains "agent PR input has no team or no open agent PR counts" if {
	input.author.is_agent
	not is_object(object.get(input, "open_agent_prs", null))
}

deny contains msg if {
	input.author.is_agent
	count(input.files) > limits.max_files_changed
	msg := sprintf("agent PR changes %d files; the limit is %d", [count(input.files), limits.max_files_changed])
}

deny contains msg if {
	input.author.is_agent
	lines_changed > limits.max_lines_changed
	msg := sprintf("agent PR changes %d lines; the limit is %d", [lines_changed, limits.max_lines_changed])
}

deny contains msg if {
	input.author.is_agent
	some f in input.files
	some prefix in limits.protected_paths
	startswith(f.path, prefix)
	msg := sprintf("agent PR touches protected path %q", [f.path])
}

deny contains msg if {
	input.author.is_agent
	open := object.get(input.open_agent_prs, input.team, 0)
	open >= limits.max_open_agent_prs_per_team
	msg := sprintf("team %q already has %d open agent PRs; the limit is %d", [input.team, open, limits.max_open_agent_prs_per_team])
}
