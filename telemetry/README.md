# Telemetry and Evaluation

The telemetry and evaluation files from *AI Agent Patterns for Software Delivery*, Appendix F. The appendix defines the span tree, the attribute names, and the measures these files feed.

| File | From the book |
|---|---|
| [`instrument_run.py`](instrument_run.py) | F.6 Instrumenting a Run: one run's spans, using the OpenTelemetry API for Python |
| [`eval-rubric.yaml`](eval-rubric.yaml) | F.7 Offline Evaluation Rubric, filled in for one model step (example schema) |
| [`eval-set.example.jsonl`](eval-set.example.jsonl) | F.8 Evaluation Set Format, as example cases in JSON Lines |

The OpenTelemetry API records nothing until an SDK and an exporter are configured. Set those up for your platform, and send the data to a store the workflow's identity can append to but not delete from.
