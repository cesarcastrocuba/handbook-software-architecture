---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch11-decomposition.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 11, Decomposition and Service Granularity {#sec-decomposition}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Distribute only for a real need.

Decomposition and service granularity. Distribute only for a characteristic that a well-built
modular monolith cannot provide.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch11-landscape-light.svg`)
- card: ch11
- reveal: main @takeaway | panel-info @short | panel-takeaways @idea | panel-when sections @sections

Here is the chapter at a glance. At its center, the key takeaway: draw service boundaries along
bounded contexts, split the data with the code, and decompose incrementally with a way back at every
step. A service that cannot be deployed on its own is not a service. In short, decomposition divides
a system into independently deployable services, one of the least reversible decisions. The key
idea: distribution is a means, not an end. Seven sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 2); the answer in Appendix J
- screen: *How do you validate a service boundary? @boundary | Answer: count the services each
  change touches @twenty | More questions in the chapter review @more

A question from the chapter review: how would you validate a candidate service boundary before
committing to it? Think about it. Test it before any code moves: take the last twenty significant
changes, and count how many services each would touch. A good boundary keeps most changes inside one
service. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: decomposing the checkout @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example extracts the catalog first, then pricing, whose lead time
falls from three weeks to four days. Then practice the chapter with its flashcards, quiz, mind map
and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
