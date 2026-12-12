"""Spans for one run of a workflow (Use Case 22 at Tier 2).

GenAI attribute names follow the OpenTelemetry GenAI semantic conventions
(status: Development). Attributes under com.example.agentflow are this
book's own; replace com.example with your organization's reverse domain.
"""
from opentelemetry import trace
from opentelemetry.trace import SpanKind

tracer = trace.get_tracer("com.example.agentflow")
NS = "com.example.agentflow"


def run_workflow(run_id: str, job_id: str, commit_sha: str) -> None:
    with tracer.start_as_current_span(
        "invoke_workflow ci-failure-triage",
        kind=SpanKind.INTERNAL,
        attributes={
            "gen_ai.operation.name": "invoke_workflow",
            "gen_ai.agent.name": "ci-failure-triage",
            f"{NS}.run.id": run_id,
            f"{NS}.use_case": 22,
            f"{NS}.patterns": ["triage_and_route", "react", "policy_gate", "circuit_breaker"],
            f"{NS}.tier": 2,
            f"{NS}.trigger.type": "event",
            f"{NS}.target.key": f"{job_id}:{commit_sha}",
        },
    ) as run_span:
        with tracer.start_as_current_span(
            "execute_tool ci.fetch_log",
            kind=SpanKind.INTERNAL,
            attributes={
                "gen_ai.operation.name": "execute_tool",
                "gen_ai.tool.name": "ci.fetch_log",
                "gen_ai.tool.type": "function",
                f"{NS}.step.name": "fetch_log",
                f"{NS}.step.kind": "plain_automation",
                f"{NS}.tool.access": "read",
            },
        ):
            pass  # call the CI system's API here

        with tracer.start_as_current_span(
            "chat example-small-model",
            kind=SpanKind.CLIENT,
            attributes={
                "gen_ai.operation.name": "chat",
                "gen_ai.provider.name": "example-provider",
                "gen_ai.request.model": "example-small-model",
                f"{NS}.step.name": "classify_remainder",
                f"{NS}.step.kind": "model",
                f"{NS}.pattern": "triage_and_route",
                f"{NS}.model_tier": "small",
            },
        ) as model_span:
            # After the call, copy the usage the provider reports.
            model_span.set_attribute("gen_ai.response.model", "example-small-model-0601")
            model_span.set_attribute("gen_ai.usage.input_tokens", 5800)
            model_span.set_attribute("gen_ai.usage.output_tokens", 240)
            model_span.set_attribute(f"{NS}.route.class", "infrastructure_fault")
            model_span.set_attribute(f"{NS}.route.confidence", 0.91)

        with tracer.start_as_current_span(
            "gate ci.retry",
            kind=SpanKind.INTERNAL,
            attributes={
                f"{NS}.step.kind": "plain_automation",
                f"{NS}.pattern": "policy_gate",
                f"{NS}.gate.policy": "ci.retry",
                f"{NS}.gate.policy_version": "14",
                f"{NS}.gate.decision": "allow",
                f"{NS}.gate.rules_fired": ["infra_signature_matched"],
            },
        ):
            pass

        # The retry counter for this job and commit is already at its cap,
        # so the Circuit-Breaker (P10) halts the run instead of retrying.
        run_span.add_event(
            f"{NS}.breaker.trip",
            attributes={
                f"{NS}.breaker.limit": "per_target.max_retries",
                f"{NS}.breaker.threshold": 1,
                f"{NS}.breaker.observed": 1,
                f"{NS}.breaker.action": "halt_and_hand_off",
            },
        )
        run_span.set_attribute(f"{NS}.run.outcome", "halted_by_breaker")


if __name__ == "__main__":
    run_workflow("run-000123", "job-88", "4f1c2ab")
