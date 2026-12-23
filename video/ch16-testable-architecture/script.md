---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch16-testable-architecture.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 16, Testable Architecture

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Behaviour tested without infrastructure.

Design so that the most important behavior can be tested without infrastructure. Keep domain logic
free of side effects, test what is observable, and replace end-to-end tests between teams with
consumer-driven contracts.

## 2. Seams and tests

- layout: figure
- visual: Figure 16.1, revealed from the application services to the three kinds of test
- source: 16.1 Designing for Testability: Seams and Boundaries
- figure: ch16-seams
- reveal: api msg app @application | dom @domain | repo clk stk @ports | t1 @unit | t2 @fakes | t3
  @infrastructure

The application services are called by an HTTP controller and a message handler. The domain model is
pure, with no side effects. Ports for the repository, the clock and inventory each have a real
adapter and a fake. Unit tests exercise the domain, service tests use the fakes, and adapter tests
use real infrastructure.

## 3. Worked example: the order service's tests

- layout: list
- visual: the test architecture of the rebuilt order service, one decision at a time
- source: 16.9 Worked Example — A Test Architecture for the Order Service
- screen: A pure domain core behind ports @pure | Real database and broker in containers @containers
  | Consumer contracts gate deployment @contracts | *Three end-to-end journeys @three

In the worked example, the rebuilt order service keeps a pure domain core behind ports. Adapters are
tested against a real database and broker in containers. Consumer contracts gate deployment, and
only three critical journeys run end to end. The old nightly suite of four hundred browser tests is
gone: the pipeline now runs in nine minutes.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Testable Architecture
- screen: Domain logic tested without infrastructure @domain | Fakes kept faithful @fakes |
  Behaviour, not implementation @observable | *Contracts gate deployment @contracts

Before a review, ask four questions. Can domain logic be tested without infrastructure? Are fakes
kept faithful by contract suites? Do unit tests assert observable behavior, and survive refactoring?
And do consumer-driven contracts gate deployment between components?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
