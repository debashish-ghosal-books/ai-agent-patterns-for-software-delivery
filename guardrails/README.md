# Guardrails

The guardrail and policy templates from *AI Agent Patterns for Software Delivery*, Appendix B. The appendix explains what each one blocks, which guardrail layer it implements, and where it runs.

| File | From the book | Runs in |
|---|---|---|
| [`policies/toolcall.rego`](policies/toolcall.rego) | B.1 Tool-Call Authorization | The tool broker |
| [`policies/toolcall_test.rego`](policies/toolcall_test.rego) | B.1, the tests | CI, with `opa test` |
| [`grants.json`](grants.json) | B.1, the grant file | Loaded as data next to the policy |
| [`call.json`](call.json) | B.1, the example input in the policy's header comment | `opa eval`, to try the policy |
| [`policies/pullrequest.rego`](policies/pullrequest.rego) | B.2 Pull Request Blast Radius | CI, as a required check |
| [`policies/dependencies.rego`](policies/dependencies.rego) | B.3 Dependency Version, License and Provenance | Before a dependency pull request opens |
| [`policies/dependencies_test.rego`](policies/dependencies_test.rego) | B.3, the tests | CI, with `opa test` |
| [`policies/citations.rego`](policies/citations.rego) | B.4 Citation Check for Generated Briefs | Before a brief reaches a person |
| [`hooks/pre-receive`](hooks/pre-receive) | B.5 Server-Side Pre-Receive Hook | The Git server |
| [`hooks/pre-push`](hooks/pre-push) | B.6 Client-Side Pre-Push Hook | The agent's sandbox |
| [`roles/kubernetes-diagnostics-role.yaml`](roles/kubernetes-diagnostics-role.yaml) | B.7 Kubernetes Role for Diagnostics | The cluster |
| [`roles/postgresql-diagnostics-role.sql`](roles/postgresql-diagnostics-role.sql) | B.8 PostgreSQL Role for Diagnostics | The database |
| [`limits/run-limits.yaml`](limits/run-limits.yaml) | B.9 Run Limits for One Workflow | Your orchestration platform (example schema) |
| [`limits/campaign-limits.yaml`](limits/campaign-limits.yaml) | B.10 Limits for a Campaign | Your orchestration platform (example schema) |

The policies are written for Open Policy Agent (OPA) 1.0 or later. From this folder, the commands in Appendix B run as printed:

```bash
opa check --strict policies/
opa test policies/
opa eval --data policies/ --data grants.json --input call.json "data.agents.toolcall.allow"
```
