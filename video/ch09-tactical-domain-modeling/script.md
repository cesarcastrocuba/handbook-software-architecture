---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch09-tactical-domain-modeling.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 9, Tactical Domain Modeling {#sec-tactical-domain-modeling}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Rules with their data, small aggregates.

Tactical domain modeling. Put each business rule with the data it governs, and draw aggregates as
small as the true invariants allow.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch9-landscape-light.svg`)
- card: ch9
- reveal: main @parts | panel-info @short | panel-takeaways @ideas panel-when

Here is the chapter at a glance. At its center, the parts of the chapter: choosing a business logic
pattern, entities and value objects, aggregates and invariants, domain services, factories and
repositories, domain events, and a worked example. In short, strategic design draws the boundaries
and tactical design fills them. The key ideas: use tactical patterns only where the rules need them,
and keep each aggregate small, referencing others by identity.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 2); the answer in Appendix J
- screen: *One aggregate or eventual consistency? @aggregate | Answer: only a true invariant needs
  one aggregate @invariant | More questions in the chapter review @more

A question from the chapter review: does a rule spanning two objects belong in one aggregate, or is
it enforced eventually? Think about it. One aggregate only when a true invariant must hold at every
commit. When a short delay is acceptable, keep them apart and enforce the rule through events. The
chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the order aggregate @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example finds five true invariants in the order, and runs loyalty,
stock release and notification after commit. Then practice the chapter with its flashcards, quiz,
mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
