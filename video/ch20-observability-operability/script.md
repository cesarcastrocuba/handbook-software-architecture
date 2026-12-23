---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch20-observability-operability.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 20, Observability and Operability by Design

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Telemetry is part of the contract.

Instrument code with structured events, metrics and traces that share context, through a
vendor-neutral standard. Build health signals and runtime controls into every component, and measure
it against what its users experience.

## 2. From indicators to objectives

- layout: figure
- visual: Figure 20.3, revealed from instrumented code to planning
- source: 20.3 Service-Level Objectives for Components
- figure: ch20-slo
- reveal: code @instrumented | sli @indicators | slo @objectives | budget @budget | alert @alerts |
  plan @planning

Instrumented code counts good and valid events. Indicators turn them into availability, latency and
freshness. Objectives set a target over a window, and what remains is the error budget: the failure
you allow. Burn-rate alerts, each with a runbook, watch that budget, and the budget guides planning
between reliability and features.

## 3. Worked example: order placement

- layout: list
- visual: the observability design for order placement and the game day that tested it
- source: 20.6 Worked Example — Making Order Placement Observable
- screen: One wide event per request @wide | Objectives over four weeks @objectives | Burn-rate
  alerts with runbooks @burn | *Three faults diagnosed in under twenty minutes @faults

In the worked example, each request and message emits one wide event with business attributes, and
traces cross the broker. Placement has objectives for availability and latency over four weeks.
Alerts fire on burn rate, each with a runbook. In a game day, three injected faults were each
diagnosed in under twenty minutes.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Observability and Operability
- screen: Shared context, open standard @context | Business attributes in wide events @wide | A
  telemetry budget @budget | *Alerts on symptoms, with runbooks @alerts

Before a review, ask four questions. Do events, metrics and traces share context through an open
standard? Do wide events carry the business attributes needed to tell requests apart? Does telemetry
have a budget? And are alerts on objective burn rates or user-visible symptoms, each with a runbook?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
