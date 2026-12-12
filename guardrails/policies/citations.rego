# Citation check on generated briefs: structural validation (guardrail layer 2)
# run as a Policy Gate (P8) before a brief, postmortem draft or status report
# reaches a person. Every claim must cite evidence the workflow itself retrieved.
package briefs.citations

# Input, assembled by the workflow from its own run record:
# {
#   "evidence": [{"id": "trace:4bf92f3577b34da6", "kind": "trace"},
#                {"id": "deploy:2026-12-11T09:14Z:checkout", "kind": "deploy"}],
#   "brief": {"claims": [{"text": "...", "type": "cause",
#                         "citations": ["deploy:2026-12-11T09:14Z:checkout"]}]}
# }

evidence_ids := {e.id | some e in input.evidence}

# A brief with no list of claims, or a claim with no type, blocks: read
# through object.get, a missing field would otherwise let the brief through.
deny contains "brief has no list of claims" if {
	not is_array(object.get(input, ["brief", "claims"], null))
}

deny contains msg if {
	some i, claim in input.brief.claims
	not is_string(object.get(claim, "type", null))
	msg := sprintf("claim %d has no type", [i])
}

deny contains msg if {
	some i, claim in input.brief.claims
	count(object.get(claim, "citations", [])) == 0
	msg := sprintf("claim %d has no citation", [i])
}

deny contains msg if {
	some i, claim in input.brief.claims
	some cited in claim.citations
	not cited in evidence_ids
	msg := sprintf("claim %d cites %q, which this run did not retrieve", [i, cited])
}

causal_kinds := {"log", "trace", "deploy"}

evidence_kind := {e.id: e.kind | some e in input.evidence}

deny contains msg if {
	some i, claim in input.brief.claims
	claim.type == "cause"
	kinds := {evidence_kind[c] | some c in object.get(claim, "citations", [])}
	count(kinds & causal_kinds) == 0
	msg := sprintf("cause claim %d cites no log line, trace or deploy", [i])
}
