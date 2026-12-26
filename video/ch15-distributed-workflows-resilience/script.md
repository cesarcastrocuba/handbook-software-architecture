---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch15-distributed-workflows-resilience.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 15, Distributed Workflows and Resilience {#sec-distributed-workflows}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Slow, failed, or silent success.

Distributed workflows and resilience. Assume that every remote interaction can be slow, fail, or
succeed without telling you.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch15-landscape-light.svg`)
- card: ch15
- reveal: main @checklist | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, a review checklist: timeouts from measured latency,
ambiguous outcomes resolved by idempotent retry or reconciliation, sagas with compensations and a
pivot step, and messages published through an outbox. In short, once an operation spans several
components, it must stay correct without one transaction. The key ideas: a timeout does not tell the
caller whether the work was done, and every retry needs a limit. Seven sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 1); the answer in Appendix J
- screen: *A payment call timed out: now what? @payment | Answer: an unknown state, then a status
  query @unknown | More questions in the chapter review @more

A question from the chapter review: how should a caller resolve a payment call that timed out? Think
about it. It must not treat the timeout as failure or success. It models an unknown state, tries
again only with idempotency, asks a status query, and relies on reconciliation to repair
differences. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: order placement @example | Practice: flashcards, quiz, mind map, guided
  tour @practice | *Study this book @study

To see it applied, the worked example replaces a distributed transaction with an orchestrated saga,
and an unclear payment stays pending until a status query resolves it. Then practice the chapter
with its flashcards, quiz, mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
