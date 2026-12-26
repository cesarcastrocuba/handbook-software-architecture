---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch12-api-design.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 12, API and Interface Design {#sec-api-design}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: From the consumer's goals.

Application programming interface design. Design the interface from the consumer's goals, not from
the provider's tables.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch12-landscape-light.svg`)
- card: ch12
- reveal: main @style | panel-info @short | panel-takeaways @ideas | panel-when sections @sections

Here is the chapter at a glance. At its center, the style of a component's main interface:
resource-oriented for public entities, remote procedure calls for internal actions, queries for
clients with varied views, and asynchronous messages for events and long work. In short, an
interface is the part of a component others may depend on, and once published it is hard to change.
The key ideas: design operations in the domain's language, and keep one style guide. Seven sections
cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 1); the answer in Appendix J
- screen: *Why consumer goals, not tables? @consumer | Answer: goals change more slowly than tables
  @slowly | More questions in the chapter review @more

A question from the chapter review: why design an interface from consumer goals rather than from the
provider's data model? Think about it. Consumer goals change more slowly than internal structure, so
the interface is easier to use and more stable. One shaped like the tables changes whenever the
internals change. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the order interface @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example maps nine consumer goals to operations, and placing an order
returns at once, pending until payment completes. Then practice the chapter with its flashcards,
quiz, mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
