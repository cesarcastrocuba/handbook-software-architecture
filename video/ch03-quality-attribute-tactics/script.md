---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch03-quality-attribute-tactics.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 3, Quality Attribute Tactics {#sec-quality-attribute-tactics}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: From the scenario, not from habit.

Quality attribute tactics. Choose tactics from the scenario, not from habit: the tactic must move
the scenario's measure.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch3-landscape-light.svg`)
- card: ch3
- reveal: main @tactics | panel-info @short | panel-takeaways @idea | panel-when sections @sections

Here is the chapter at a glance. At its center, the tactics selected for the order service: an
idempotency key against duplicate authorization, a timeout and a circuit breaker when payments are
unavailable, and a port with contract tests for a new provider, each with its cost and its test. In
short, a tactic is a single design decision that shapes how a system responds to a stimulus. The key
idea: every tactic has side effects. Eight sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 3); the answer in Appendix J
- screen: *A dependency fails: fail fast or degrade? @dependency | Answer: it depends on what the
  business accepts @essential | More questions in the chapter review @more

A question from the chapter review: how should a component behave when a dependency fails? Think
about it. Fail fast when the dependency is essential and no partial result is useful. Degrade
gracefully when a deferred result is acceptable to the business, at the cost of more states and
reconciliation. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the order service scenarios @example | Practice: flashcards, quiz, mind
  map, guided tour @practice | *Study this book @study

To see it applied, the worked example rejects a price cache that could price an order with a stale
promotion, and precomputes the price list instead. Then practice the chapter with its flashcards,
quiz, mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
