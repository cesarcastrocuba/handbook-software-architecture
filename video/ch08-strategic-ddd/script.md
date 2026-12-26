---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch08-strategic-ddd.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 8, Strategic Domain-Driven Design {#sec-strategic-ddd}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Invest where the business competes.

Strategic domain-driven design. Invest design effort where the business competes, and buy or
simplify the rest.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch8-landscape-light.svg`)
- card: ch8
- reveal: main @subdomains | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, the checkout's subdomains and decisions: pricing and
ordering are core, built with rich models, catalog and fulfillment are supporting and built simply,
and payment processing is generic, bought from a provider. In short, the strategic part decides
where the boundaries of models and teams fall. The key ideas: a ubiquitous language keeps the model
honest, and a term with several meanings signals several contexts. Seven sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 2); the answer in Appendix J
- screen: *One word, three meanings? @word | Answer: separate contexts with translation @meaning |
  More questions in the chapter review @more

A question from the chapter review: how do you handle a word such as order that means different
things to sales, warehouse and finance? Think about it. Treat the change of meaning as the strongest
signal of a context boundary, and model separate concepts in separate contexts, with translation
between them. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: finding the checkout contexts @example | Practice: flashcards, quiz, mind
  map, guided tour @practice | *Study this book @study

To see it applied, the worked example turns three meanings of order into an order, a shipment and an
invoice, and moves pricing first. Then practice the chapter with its flashcards, quiz, mind map and
guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
