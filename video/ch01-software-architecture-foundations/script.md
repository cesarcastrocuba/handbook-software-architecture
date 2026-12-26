---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch01-software-architecture-foundations.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 1, Software Architecture Foundations {#sec-software-architecture-foundations}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Costly to reverse, decisive for qualities.

Software architecture foundations. Architecture is the subset of design that is costly to reverse,
and that decides the system's qualities.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch1-landscape-light.svg`)
- card: ch1
- reveal: main @structures | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, which structures to document first: the module view
when the main risks are change and ownership, the runtime view for latency and availability, or the
allocation view for cost and deployment. In short, architecture is the set of decisions about
structure that are expensive to change. The key ideas: reversibility is the test of significance,
and every option improves some characteristics and degrades others. Six sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 1); the answer in Appendix J
- screen: *Why reversibility, not size? @reversibility | Answer: what depends on the decision
  @depends | More questions in the chapter review @more

A question from the chapter review: why does reversibility, rather than size, decide whether a
decision is architectural? Think about it. Because what matters is what depends on the decision, and
how fast the cost of changing it grows. Data and published interfaces are the usual sources of
irreversibility. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the order service decisions @example | Practice: flashcards, quiz, mind
  map, guided tour @practice | *Study this book @study

To see it applied, the worked example puts five decisions through the test, and defers the choice of
order store behind a port. Then practice the chapter with its flashcards, quiz, mind map and guided
tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
