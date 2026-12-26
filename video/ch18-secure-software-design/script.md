---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch18-secure-software-design.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 18, Secure Software Design {#sec-secure-software-design}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: A property of the design.

Secure software design. Make security a property of the design, not a layer added later.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch18-landscape-light.svg`)
- card: ch18
- reveal: main @design | panel-info @short | panel-takeaways @ideas | panel-when sections @sections

Here is the chapter at a glance. At its center, the security design for saved payment methods: a
threat model with eleven threats, domain primitives for card tokens, signed provider callbacks, and
an ownership check in every use case. In short, most security failures are design and coding
defects, such as a missing authorization check. The key ideas: model threats regularly, make
dangerous states unrepresentable, and treat all input as untrusted. Eight sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 3); the answer in Appendix J
- screen: *Why check ownership in the application? @ownership | Answer: the gateway only knows who
  is calling @authenticated | More questions in the chapter review @more

A question from the chapter review: why must ownership of an order be checked in the application,
not only at the gateway? Think about it. Because the gateway confirms that a caller is
authenticated, not that it may act on a specific order. One forgotten check in one path is enough.
The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: saved payment methods @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example keeps card data out of the system entirely, and a penetration
test finds no way to another customer's cards. Then practice the chapter with its flashcards, quiz,
mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
