---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch19-performance-concurrency.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 19, Performance and Concurrency by Design

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Measure before optimizing.

Measure before optimizing, and optimize where time is really spent: usually waiting and moving data,
not computing. Set objectives and budgets, bound every resource pool, and treat contention as a
design problem.

## 2. The optimization loop

- layout: figure
- visual: Figure 19.5, the loop revealed from the missed objective to the guard
- source: 19.5 Profiling and the Optimization Workflow
- figure: ch19-optimization
- reveal: obj @objective | meas @measure | loc @locate | chg @change | ver @verify | guard @guard

The loop starts when an objective or budget is missed. Measure under representative load. Locate the
cause with traces and profiles. Change one thing, structural causes first. Verify with the same
measurement, and go back if the objective is not met. Then guard the gain with a benchmark or a load
threshold.

## 3. Worked example: the annual sale

- layout: list
- visual: the performance decisions for the annual sale and how they held
- source: 19.6 Worked Example — Preparing Checkout for the Annual Sale
- screen: Eight hundred milliseconds at three times peak @placement | Order numbers generated per
  partition @sequence | Separate, bounded pools @pools | *Stress test passed before the sale @stress

In the worked example, order placement must stay under eight hundred milliseconds at three times
last year's peak. The global order number sequence became per-partition generation, and hot stock
rows were sharded. Checkout and history got separate, bounded pools. A stress test before the sale
passed, and on the day, placement stayed under seven hundred milliseconds.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Performance and Concurrency
- screen: Percentiles under stated load @objectives | Concurrency model fits the workload
  @concurrency | Bounded, monitored pools and queues @pool | *A bounded number of queries @queries

Before a review, ask four questions. Are performance objectives percentiles under a stated load?
Does the concurrency model fit the workload, with blocking calls kept off event loops? Is every pool
and queue bounded and monitored? And does each use case issue a bounded number of queries?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
