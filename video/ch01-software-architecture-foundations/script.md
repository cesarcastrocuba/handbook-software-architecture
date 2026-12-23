---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch01-software-architecture-foundations.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 1, Software Architecture Foundations

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: The decisions that are costly to reverse.

Architecture is the part of design that is costly to reverse and that decides the system's
qualities. Find those decisions early, measure the qualities they serve, and defer the rest until it
is cheap to decide.

## 2. Is it significant?

- layout: figure
- visual: Figure 1.2, the significance test revealed question by question
- source: 1.2 Architectural Significance and the Cost of Change
- figure: ch01-significance
- reveal: d @candidate | q1 @characteristic | q2 @cross | q3 @expensive | sig @significant | des
  @left

Take any candidate decision. Does it affect a ranked characteristic? Does it cross modules, teams or
published interfaces? Is it expensive to reverse later? A yes to any question makes it
architecturally significant: record it, review it and trace it. Otherwise, it is a design decision
left to the team.

## 3. Worked example: the order service

- layout: list
- visual: the five significant decisions of the order service, one by one
- source: 1.6 Worked Example — Framing the Architecture of the Order Service
- screen: Order identifier format @identifier | Idempotency per payment attempt @idempotency | Order
  confirmed event schema @schema | Storefront status updates @storefront | *Order store deferred
  behind a port @deferred

In the worked example, five decisions pass the test. The order identifier format, idempotency per
payment attempt, and the schema of the order confirmed event. Then how the storefront receives
status updates. The choice of order store is deferred behind a port. Framework and logging choices
stay with the developers.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Software Architecture Foundations
- screen: Each diagram states its structure and audience @diagram | An explicit significance test
  @significant | Few, ranked, measured characteristics @characteristics | *The simplest credible
  option compared @trade

Before a review, ask four questions. Does each diagram state its structure and its audience? Are
significant decisions found by an explicit test? Are the characteristics few, ranked and measured?
And does every trade-off include the simplest credible option?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
