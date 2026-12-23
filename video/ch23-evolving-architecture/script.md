---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch23-evolving-architecture.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 23, Evolving Architecture and Technical Debt

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Debt paid where the code changes.

Protect the characteristics that matter with fitness functions, and keep decisions reversible where
possible. Make technical debt visible, pay it down in the code that changes most, and finish every
migration by removing what it replaces.

## 2. Managing technical debt

- layout: figure
- visual: Figure 23.2, the debt loop revealed step by step
- source: 23.2 Technical Debt: Identify, Classify, Prioritize
- figure: ch23-debt
- reveal: id @identify | cl @classify | pr @prioritize | pay @pay | prev @prevent

Debt management is a loop. Identify debt from the register, hotspots, surveys and metrics. Classify
it by kind, cause and scale. Prioritize by interest, how often the code changes, and risk. Pay it
down within features, in reserved capacity or in initiatives. And prevent new debt with gates and
recorded shortcuts.

## 3. Worked example: two years on

- layout: list
- visual: the evolution programme of the order service and its results
- source: 23.6 Worked Example — Two Years of Evolving the Order Service
- screen: Fitness functions caught six regressions @fitness | Fifteen percent of each iteration for
  debt @fifteen | Returns under characterization tests @returns | *Old client and old events retired
  @retired

In the worked example, fitness functions guard dependencies, budgets and event compatibility, and
caught six regressions. Fifteen percent of each iteration goes to debt. The legacy returns module
was put under characterization tests, then replaced step by step. An old HTTP client and the first
version of the order events were retired. Lead time came back to one day.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Evolving Architecture and Technical Debt
- screen: Fitness functions for what matters @fitness | Debt prioritized by interest @debt |
  Characterization tests first @legacy | *Done includes deletion @deletion

Before a review, ask four questions. Are the characteristics that matter protected by fitness
functions? Is technical debt recorded with its cause and interest, and prioritized by interest? Is
legacy code under characterization tests before it changes? And does every large refactoring end
with a deletion?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
