---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch24-socio-technical-architecture.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 24, Socio-Technical Architecture {#sec-socio-technical}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Team and system boundaries together.

Socio-technical architecture. Design team boundaries and system boundaries together, so that each
team owns components it can understand and change on its own.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch24-landscape-light.svg`)
- card: ch24
- reveal: main @design | panel-info @short | panel-takeaways @ideas | panel-when sections @sections

Here is the chapter at a glance. At its center, the socio-technical design for the checkout: five
stream-aligned teams by bounded context, supported by a platform team and a pricing team. In short,
the shape of the teams leaves its mark on the software. The key ideas: systems mirror the
organizations that build them, and a team can own only as much as it can understand. Six sections
cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 1); the answer in Appendix J
- screen: *What is the inverse Conway maneuver? @inverse | Answer: teams shaped to the target
  boundaries @shapes | More questions in the chapter review @more

A question from the chapter review: what is the inverse Conway maneuver, and what are its limits?
Think about it. It shapes team structure on purpose, aligning teams with the target boundaries such
as bounded contexts. Its limit: reorganization has costs, so it should follow stable boundaries, not
tentative ones. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: reorganizing the checkout teams @example | Practice: flashcards, quiz,
  mind map, guided tour @practice | *Study this book @study

To see it applied, the worked example turns three layer-based teams into five stream-aligned teams,
and changes touching one team rise to ninety percent. Then practice the chapter with its flashcards,
quiz, mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
