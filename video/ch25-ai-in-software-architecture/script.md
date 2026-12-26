---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch25-ai-in-software-architecture.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 25, AI in Software Architecture {#sec-ai-software-architecture}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: A model is an unreliable dependency.

Artificial intelligence in software architecture. Treat a model as an unreliable, expensive,
external dependency: put it behind a port, and design fallbacks for when it fails.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch25-landscape-light.svg`)
- card: ch25
- reveal: main @assistant | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, an order support assistant built with
specifications: the decisions the team took, and the hosted widget it rejected because it needed
broad access to orders. In short, artificial intelligence reaches a system in the product and in how
it is built. The key ideas: correctness of a model-backed component is a measured rate, so
evaluation sets become the tests that gate a release. Six sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 2); the answer in Appendix J
- screen: *How does an evaluation set test a model? @evaluation | Answer: quality measured over
  representative inputs @representative | More questions in the chapter review @more

A question from the chapter review: how does an evaluation set replace example-based tests for a
model-backed component? Think about it. It measures output quality over representative inputs with
known expectations, including adversarial cases, and thresholds per metric gate every change. Unit
tests with a fake model remain underneath. The chapter review has more questions, answered in
Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: an order support assistant @example | Practice: flashcards, quiz, mind
  map, guided tour @practice | *Study this book @study

To see it applied, the worked example gives an order support assistant two read-only tools, and
forty adversarial cases gate every change. Then practice the chapter with its flashcards, quiz, mind
map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
