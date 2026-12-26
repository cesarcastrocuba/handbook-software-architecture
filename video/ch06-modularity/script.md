---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch06-modularity.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 6, Modularity {#sec-modularity}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Defined by what it hides.

Modularity. A module is defined by what it hides: its boundary decides which changes stay local.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch6-landscape-light.svg`)
- card: ch6
- reveal: main @takeaway | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, the key takeaway: draw boundaries around
capabilities that change together, give each module a small interface and its own data, and enforce
the boundary in the build. In short, modularity is choosing boundaries, designing what crosses them
and keeping them intact. The key ideas: a good interface is narrow, deep and stable, and boundaries
erode one shortcut at a time unless the build checks them. Six sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 1); the answer in Appendix J
- screen: *Is the boundary in the wrong place? @boundary | Answer: changes that never stay local
  @changes | More questions in the chapter review @more

A question from the chapter review: which signals tell you that a module boundary is in the wrong
place? Think about it. Few changes stay inside one module, the interface changes as often as the
internals, use cases chat across modules, and, most strongly, dependencies form cycles. The chapter
review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the checkout modules @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example merges cart and pricing because they always changed together,
and enforces the rest with architecture tests. Then practice the chapter with its flashcards, quiz,
mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
