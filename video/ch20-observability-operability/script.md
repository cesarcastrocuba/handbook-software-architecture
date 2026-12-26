---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch20-observability-operability.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 20, Observability and Operability by Design {#sec-observability-operability}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Structured events, metrics and traces.

Observability and operability by design. Instrument code with structured events, metrics and traces
that share context, through a vendor-neutral standard.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch20-landscape-light.svg`)
- card: ch20
- reveal: main @observable | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, making order placement observable: the design the
team adopted, and the alternatives it rejected, such as more log lines, which could not follow a
request across the broker. In short, a component that cannot be understood in production cannot be
run with confidence. The key ideas: telemetry has a cost, so keep useful attributes and control
volume by sampling. Six sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 2); the answer in Appendix J
- screen: *Health or readiness? @health | Answer: restart versus send traffic @restart | More
  questions in the chapter review @more

A question from the chapter review: what is the difference between a health signal and a readiness
signal? Think about it. Health tells the platform whether to restart the process, and readiness
whether the instance can serve traffic now. A health check that calls the database restarts every
instance when it is slow. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: observable order placement @example | Practice: flashcards, quiz, mind
  map, guided tour @practice | *Study this book @study

To see it applied, the worked example emits one wide event per request, and a game day diagnoses
each injected fault in under twenty minutes. Then practice the chapter with its flashcards, quiz,
mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
