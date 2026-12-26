---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch14-messaging-events.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 14, Messaging and Event-Driven Design {#sec-messaging-events}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: A command asks, an event tells.

Messaging and event-driven design. Decide what each message means before deciding how it travels: a
command asks, an event tells.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch14-landscape-light.svg`)
- card: ch14
- reveal: main @parts | panel-info @short | panel-takeaways @ideas panel-when

Here is the chapter at a glance. At its center, the parts of the chapter: messages, commands and
events, messaging patterns, how much state an event carries, schemas and compatibility, delivery
guarantees, and a worked example. In short, messaging lets components communicate without waiting
for each other. The key ideas: the intent of a message decides who owns it, and a message that keeps
failing is retried a bounded number of times, then a dead-letter channel with an alert.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 4); the answer in Appendix J
- screen: *How does an inbox make a consumer idempotent? @inbox | Answer: record each message with
  its effect @records | More questions in the chapter review @more

A question from the chapter review: how does an inbox table make a consumer idempotent? Think about
it. The consumer records each message identifier in the same transaction as the business change, so
a redelivered message is recognized and skipped. Exactly-once ends at the platform boundary. The
chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: checkout messaging @example | Practice: flashcards, quiz, mind map, guided
  tour @practice | *Study this book @study

To see it applied, the worked example replaces a synchronous chain with a payment command and a
confirmation event, delivered twice in tests. Then practice the chapter with its flashcards, quiz,
mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
