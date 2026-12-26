---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch16-testable-architecture.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 16, Testable Architecture {#sec-testable-architecture}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Important behavior, tested without infrastructure.

Testable architecture. Design so that the most important behavior can be tested without
infrastructure: keep domain logic free of side effects, and reach infrastructure through ports.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch16-landscape-light.svg`)
- card: ch16
- reveal: main @takeaway | panel-info @short | panel-takeaways @idea | panel-when sections @sections

Here is the chapter at a glance. At its center, the key takeaway in five parts: test without
infrastructure, test observable behavior, use real infrastructure where integration is the risk,
replace end-to-end tests between teams with consumer contracts, and express key characteristics as
tests. In short, testability is decided by where dependencies point. The key idea: seams, ports and
a functional core let behavior be tested alone. Nine sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 3); the answer in Appendix J
- screen: *What do contract tests prove? @contract | Answer: what each consumer uses, not the
  journey @rely | More questions in the chapter review @more

A question from the chapter review: what can consumer-driven contract tests prove, and what can they
not? Think about it. They prove that a provider still meets the parts of the interface its consumers
rely on. They do not check full business behavior, performance, security or availability. The
chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the order service tests @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example replaces a three-hour nightly browser suite with component
tests and consumer contracts. Then practice the chapter with its flashcards, quiz, mind map and
guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
