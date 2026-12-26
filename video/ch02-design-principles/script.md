---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch02-design-principles.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 2, Design Principles {#sec-design-principles}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Less to understand for a safe change.

Design principles. Good design reduces the amount a developer must understand to make a change
safely.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch2-landscape-light.svg`)
- card: ch2
- reveal: main @takeaway | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, the key takeaway: keep related things together, hide
decisions behind stable interfaces, and point dependencies toward what changes least. Every
principle applies that idea at a different scale. In short, design principles are the reasoning
tools that make a structure easy or hard to change. The key ideas: prefer deep modules with simple
interfaces, and keep strong coupling inside a module, never across a boundary. Seven sections cover
it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 1); the answer in Appendix J
- screen: *Essential or accidental complexity? @essential | Answer: the problem's or the solution's
  @problem | More questions in the chapter review @more

A question from the chapter review: what distinguishes essential from accidental complexity? Think
about it. Essential complexity comes from the problem, such as the rules of pricing. Accidental
complexity comes from the solution, and it shows as change amplification, cognitive load and unknown
unknowns. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the pricing module @example | Practice: flashcards, quiz, mind map, guided
  tour @practice | *Study this book @study

To see it applied, the worked example turns a pricing change that touched eleven files into a deep
pricing module with one quote operation. Then practice the chapter with its flashcards, quiz, mind
map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
