---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch04-architectural-styles.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 4, Architectural Styles {#sec-architectural-styles}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Each style is a bundle of trade-offs.

Architectural styles. No style is best: each one is a bundle of trade-offs.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch4-landscape-light.svg`)
- card: ch4
- reveal: main @parts | panel-info @short | panel-takeaways @ideas panel-when

Here is the chapter at a glance. At its center, the parts of the chapter: a taxonomy of styles,
layered architecture, pipeline and microkernel, modular monolith and service-based architecture,
then distributed styles and how to choose. In short, a style is a named way of organizing a whole
system: how it is partitioned, deployed and connected. The key ideas: compare styles on partitioning
and deployment before their names, and most systems need one primary style with local exceptions.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 2); the answer in Appendix J
- screen: *Modular monolith or service-based? @monolith | Answer: a few teams with uniform needs
  @teams | More questions in the chapter review @more

A question from the chapter review: when is a modular monolith a better choice than service-based
architecture? Think about it. When one or a few teams share uniform characteristics: it gives simple
operations and local transactions. Service-based architecture fits when a few parts need separate
deployment or scaling. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: choosing the checkout style @example | Practice: flashcards, quiz, mind
  map, guided tour @practice | *Study this book @study

To see it applied, the worked example handles five times normal load with a modular monolith at the
core and a separate catalog service. Then practice the chapter with its flashcards, quiz, mind map
and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
