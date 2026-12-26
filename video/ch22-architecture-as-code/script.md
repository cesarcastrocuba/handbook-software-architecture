---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch22-architecture-as-code.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 22, Architecture as Code and Living Documentation {#sec-architecture-as-code}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Knowledge where the code is.

Architecture as code and living documentation. Keep architecture knowledge where the code is, in
plain text, reviewed with the code.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch22-landscape-light.svg`)
- card: ch22
- reveal: main @documentation | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, where a component's documentation lives: in the
repository as plain text for most of it, in a shared wiki for cross-system audiences, or in a portal
generated from the repositories. In short, documentation goes stale when it lives away from the
code. The key ideas: diagrams generated from text can be reviewed, and decision records capture why
a decision was made. Six sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 3); the answer in Appendix J
- screen: *What deserves a decision record? @record | Answer: what affects structure or constrains
  others @structure | More questions in the chapter review @more

A question from the chapter review: what deserves a decision record? Think about it. Decisions that
affect structure or quality attributes, that constrain other teams such as event schemas, that were
contested or surprising, and that deliberately accept technical debt. The chapter review has more
questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: checkout documentation @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example renders every diagram from one model checked against the code,
and runs its code samples in the pipeline. Then practice the chapter with its flashcards, quiz, mind
map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
