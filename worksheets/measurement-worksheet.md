# Before-and-After Measurement Worksheet

From *AI Agent Patterns for Software Delivery*, Appendix A.

Use one copy of this worksheet for each workflow you build from the catalog. Fill in sections A.1 to A.4 before the workflow runs for the first time, and fill in the after columns once it has run at its tier for the period you set in advance. The terms are the ones defined in What This Book Assumes: lead time, touch time, wait time, flow efficiency, percent complete and accurate (%C&A), rework loop and cost per run, with change failure rate, defect escape rate, and mean time to detect, mitigate and resolve (MTTD, MTTM and MTTR) as guard measures. The worksheet compares a workflow with itself, so every definition you write in section A.1 stays fixed for both measurements.

## A.1 Define the Workflow

Write each event as a timestamp that a system records, such as the issue tracker, the code host, the continuous integration (CI) system or the incident tool. An event that only a person remembers can't be measured the same way twice. If the target step has no recorded event for the moment work starts, write down which events you will use instead, and use the same ones after the change.

| Field | Entry |
|---|---|
| Workflow name and use case number | |
| Wait removed (the entry's wait sentence) | |
| Start event (starts lead time) | |
| End event (ends lead time) | |
| Target step (where the wait sits) | |
| Event: item arrives at the target step | |
| Event: work starts at the target step | |
| Event: item leaves the target step | |
| Receiving step (the step that measures %C&A) | |
| Item type and inclusion rule | |
| Exclusions, each with its reason | |
| Timestamp sources (system and field) | |
| Tier during the after-measurement | |
| Worksheet owner | |

## A.2 Plan the Sample

Take the timestamp measures (lead time, wait time at the target step, rework loops) from every item in the window, since the systems already hold them and a sample only adds error. The judgment measures, %C&A and a person's touch time where no system records it, need someone to record them per item, so choose a sampling rule before the window opens: every item, every k-th item by arrival time, or the first n items of each week. Never let the person who records the measure choose which items to record, because hand-picked items lean toward the ones someone remembers, and the measure then describes those items instead of the step.

Make the window cover at least one full cycle of whatever sets the rhythm of the work: a sprint, a release train, an on-call rotation or a month-end close. Then extend it a week at a time until the median and the 85th percentile of the wait at the target step stop moving by more than a tolerance you write down in advance. Use a window of the same length for the after-measurement, and start it only after the settling period you set in A.1, so the first runs at a new tier don't count. If the workflow changes tier inside the after window, end the window there and start a new one at the new tier.

List every event inside either window that could move the numbers by itself: a release freeze, a holiday, a reorganization, a major incident, a change to the tools or a change in who staffs the target step. A difference between before and after that coincides with one of these events can't be credited to the workflow.

| Field | Baseline | After |
|---|---|---|
| Window start date | | |
| Window end date | | |
| Length in days | | |
| Cycle the window covers | | |
| Stability tolerance for the median and 85th percentile | | |
| Items in the window (all) | | |
| Sampling rule for judgment measures | | |
| Items sampled for judgment measures | | |
| Settling period before the window (after only) | | |
| Events in the window that could move the numbers | | |

## A.3 Record Each Item

Keep one row per item. Compute wait at the target step as the time work started minus the time the item arrived; if no system records the start of work, use the time the item left minus the time it arrived, minus the touch time at the step. Compute lead time as the end event minus the start event in calendar hours, nights and weekends included. Record a person's touch time from a system where one tracks working time, and otherwise from the person's own note written when they finish the item. Record the agent's touch time from the run's spans (Appendix F) at its real length, never as zero. Count touch time only on the steps along the item's longest path, the path that sets its lead time, so that work done side by side counts once.

The receiving step fills in the last three columns. Mark an item usable as-is only when the receiving step used it with nothing to correct, add or send back, and give the reason when it is not, in a few fixed categories such as missing information, wrong information, wrong format or needed rework. Count a rework loop each time the item came back after someone called it done: a pull request reopened after review, a ticket reopened after closing, or a handoff sent back to the step before.

| Item ID | Start event | Arrived at target step | Work started at target step | Left target step | End event | Person touch time (min) | Agent touch time (min) | Wait at target step (h) | Lead time (h) | Usable as-is (Y/N) | Reason if not | Rework loops |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | | | | |
| | | | | | | | | | | | | |
| | | | | | | | | | | | | |

## A.4 Compute the Measures

When a few items take far longer than the rest, the mean moves with them and stops describing the typical item. Report the median and the 85th percentile for the time measures, with the number of items behind each, and leave the mean out of the comparison. Compute flow efficiency per item as the touch time along the longest path that sets the lead time, divided by the lead time and multiplied by 100, then take the median across items. Touch time on steps that ran beside that path stays out of the ratio, since adding it can take flow efficiency past 100%. %C&A and rework loops are one value per window: %C&A is the items marked usable as-is divided by the items the receiving step recorded, multiplied by 100, and rework loops are the total loops divided by the items in the window.

| Measure | How to compute | Baseline median | Baseline 85th percentile | After median | After 85th percentile | Items (before / after) |
|---|---|---|---|---|---|---|
| Lead time (h) | End event minus start event | | | | | |
| Wait time at the target step (h) | Work started minus arrived | | | | | |
| Touch time, person (min) | From A.3 | | | | | |
| Touch time, agent (min) | From A.3 | | | | | |
| Flow efficiency (%) | Touch time along the longest path divided by lead time, times 100, per item | | | | | |

| Measure | How to compute | Baseline | After | Items (before / after) |
|---|---|---|---|---|
| %C&A of the receiving step | Usable as-is divided by items recorded, times 100 | | | |
| Rework loops per item | Total loops divided by items | | | |
| Cost per run | Formula in Appendix D; for the baseline, the cost of handling one item by hand today | | | |

## A.5 Use-Case Measure and Guard Measures

Copy the measure specific to the use case from the Signals list in its entry, with the entry's definition. For example, a workflow that retries failed builds (Use Case 14) would record the retried jobs later traced to a regression. Then add the guard measures that apply, so that a shorter wait bought with more failures shows up in the same table: change failure rate for any workflow that changes code or configuration, defect escape rate for workflows that write tests or review code, and MTTD, MTTM and MTTR for workflows that take part in incidents. When a guard measure gets worse while the wait gets shorter, hold the workflow at its current tier until you know why.

| Measure | Definition | Source | Baseline | After |
|---|---|---|---|---|
| Use-case measure | | | | |
| Change failure rate | Share of deployments to production that needed a fix | | | |
| Defect escape rate | Share of defects found after release | | | |
| MTTD | Incident start to detection | | | |
| MTTM | Incident start to the end of user impact | | | |
| MTTR | Incident start to the cause being fixed | | | |

## A.6 Workflow Record (After Only)

Take these counts from the workflow's telemetry (Appendix F) for the after window. They don't measure the wait, but they show how the workflow reached its results, and they are the promotion evidence Chapter 7 lists, in its categories. A falling %C&A together with a rising count of edited outputs points to the model step; a rising count of breaker trips points to the limits or to the input.

| Count | Number | Share of runs |
|---|---|---|
| Runs | | |
| Outputs applied or approved as they arrived | | |
| Outputs applied or approved with small edits | | |
| Outputs changed in substance before use | | |
| Outputs discarded or rejected | | |
| Conclusions the person disagreed with (costly direction counted separately) | | |
| Runs where the person had to fetch missing context | | |
| Drafts sent back by Generator-Critic (P7) | | |
| Actions blocked by a Policy Gate (P8) | | |
| Runs halted by the Circuit-Breaker (P10) | | |
| Runs handed to a person by low confidence | | |
| Errors found after approval (escaped errors) | | |

## A.7 Compare and Decide

Fill in the comparison, then write the decision and its reason under the table. Judge the workflow first by the lead time it removed and the wait it shortened at the target step, set against its cost per run from Appendix D. Then check the receiving step: if its %C&A fell or its rework loops rose, the wait has moved downstream, and the workflow needs work before it moves up a tier. The decision is one of five: keep at the current tier, promote with the evidence Chapter 7 lists, hold while you investigate, change the workflow and measure again, or retire it.

| Measure | Baseline | After | Change | Direction wanted | Notes |
|---|---|---|---|---|---|
| Lead time, median | | | | Down | |
| Lead time, 85th percentile | | | | Down | |
| Wait at target step, median | | | | Down | |
| Wait at target step, 85th percentile | | | | Down | |
| Flow efficiency, median | | | | Up | |
| %C&A of the receiving step | | | | Up or unchanged | |
| Rework loops per item | | | | Down or unchanged | |
| Cost per run | | | | Below the value of the wait removed | |
| Use-case measure | | | | | |
| Guard measures | | | | Unchanged or better | |

Decision and reason:

Date and signature of the worksheet owner:
