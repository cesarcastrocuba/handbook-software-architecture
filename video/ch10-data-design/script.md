---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch10-data-design.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 10, Data Design Inside the System {#sec-data-design}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: From access patterns, not habit.

Data design inside the system. Choose the data model from the access patterns and consistency the
context needs, not from habit.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch10-landscape-light.svg`)
- card: ch10
- reveal: main @checklist | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, a review checklist: access patterns with targets,
one system of record for each piece of data, and short transactions with no remote calls. In short,
data outlives code, and the data model shapes performance, consistency and the cost of every later
change. The key ideas: measure the queries the mapper issues, and protect decisions on current data
with version checks. Eight sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 4); the answer in Appendix J
- screen: *Why is a same-release rename destructive? @renaming | Answer: expand, migrate, then
  contract @rollout | More questions in the chapter review @more

A question from the chapter review: why is renaming a column in the same release as the code change
destructive? Think about it. During the rollout, old instances still use the old name and fail.
Expand and contract adds the new column, copies the data, switches reads and writes, and only then
drops the old one. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: ordering data @example | Practice: flashcards, quiz, mind map, guided tour
  @practice | *Study this book @study

To see it applied, the worked example keeps ordering in one relational schema with its outbox, and
event-sources only the payment ledger. Then practice the chapter with its flashcards, quiz, mind map
and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
