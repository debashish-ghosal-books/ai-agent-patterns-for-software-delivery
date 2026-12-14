# AI Agent Patterns for Software Delivery

*10 Patterns and 20 Workflows That Remove the Waits Across Product, Engineering, Security, and SRE*

<img src="cover.jpg" alt="Cover of AI Agent Patterns for Software Delivery" width="200" align="right">

Companion repository for the book by Debashish Ghosal. This repository is for the files a reader can put to work: the guardrail and policy templates that the book's Appendix B describes, the telemetry example, evaluation rubric, and evaluation set that Appendix F defines, and the before-and-after measurement worksheet from Appendix A. The book describes these files and doesn't print them in full, so this repository is their only complete copy. The chapters aren't here.

## About the Book

The waits a value stream map finds in software delivery repeat from team to team, and the agent workflows that remove them are built from a small set of patterns. The book teaches ten of those patterns, then shows for twenty delivery workflows which patterns each one combines, how much autonomy to grant it, and which deterministic checks stop it when it goes wrong. It is written for product managers, engineers and architects, quality engineers, DevOps and platform engineers, security engineers, SREs, and the leaders who decide which waits to remove first.

- Formats: Kindle e-book and paperback (6 x 9 in, 274 pages)
- E-book ASIN: B0HTKD3K5B
- Paperback ISBN: 9798152126570
- Paperback ASIN: B0HW19PY72 ([amazon.com/dp/B0HW19PY72](https://www.amazon.com/dp/B0HW19PY72))
- Published: December 2026
- Amazon: [amazon.com/dp/B0HTKD3K5B](https://www.amazon.com/dp/B0HTKD3K5B)

<br clear="right">

## What's in This Repository

| Folder | What it holds | From the book |
|---|---|---|
| [`guardrails/`](guardrails/) | Four policies for Open Policy Agent (OPA), tests for the tool-call and dependency policies, the grant file and an example call; server-side and client-side Git hooks; read-only Kubernetes and PostgreSQL roles for diagnostics agents; and the run and campaign limits | Appendix B |
| [`telemetry/`](telemetry/) | The OpenTelemetry instrumentation example in Python, the offline evaluation rubric, and an example evaluation set in JSON Lines | Appendix F |
| [`worksheets/`](worksheets/) | The before-and-after measurement worksheet | Appendix A |

Every name, path, and number in these files is a placeholder to replace with your own. Keep your copies in version control with a reviewer.

## About the Author

<img src="https://raw.githubusercontent.com/debashish-ghosal-books/.github/main/profile/author.jpg" alt="Debashish Ghosal" width="160" align="right">

Debashish Ghosal is a product leader, technologist and technical author with more than two decades of building cloud infrastructure and high-traffic consumer systems at Microsoft, Warner Brothers and Skydance. Inside his organization, he leads AI-native transformation as a player-coach, building developer platforms that serve roughly a thousand engineers. He also publishes open-source tools for the trust, verification, and governance of AI agents.

[Amazon author page](https://www.amazon.com/author/debashish.ghosal) · [LinkedIn](https://www.linkedin.com/in/deghosal)

<br clear="right">

## Other Books by the Author

- [The AI-Native Engineering Manager's Field Manual](https://www.amazon.com/dp/B0HTYDWN6H): *Leading the Shift from Traditional Software Teams to Reliable AI-Native Delivery*
- [The Agentic Delivery Playbook](https://www.amazon.com/dp/B0HTK7ZGN3): *An Operating Manual for Leaders of Engineering Organizations*
- [The New Engineering Ladder](https://www.amazon.com/dp/B0HTVQW8DC): *What Every Software Engineer Owns When AI Writes the Code, from Junior to Principal*
- [Leading Through the Cuts](https://www.amazon.com/dp/B0HV3CL76F): *A Technology Leader's Guide to Layoffs, Reorgs, and Shifting Priorities*
- [The AI Value Stream Handbook](https://www.amazon.com/dp/B0HVYR4M87): *A Guide for IT Leaders and Process Owners to Map Workflows, Find Where Work Waits, and Apply AI*

All the books and their companion repositories: [github.com/debashish-ghosal-books](https://github.com/debashish-ghosal-books)

## License and Copyright

Copyright © 2026 Debashish Ghosal. All rights reserved. You may copy and adapt the templates and configurations in this repository for use inside your own organization. Don't republish or sell them. The full terms are in [LICENSE](LICENSE).
