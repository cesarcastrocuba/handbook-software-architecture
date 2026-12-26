---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch13-front-end-architecture.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 13, Client and Front-End Architecture {#sec-front-end-architecture}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Rendering per route, state kept apart.

Client and front-end architecture. Choose the rendering model per route, keep server data and local
interface state separate, and share components through a design system.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch13-landscape-light.svg`)
- card: ch13
- reveal: main @decisions | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, the decisions for the storefront rebuild: static
content, server-rendered product pages and a client-rendered checkout, a query cache for server
data, a state machine for checkout, and a backend for each client. In short, clients hold a large
share of a product's code, state and behavior. The key ideas: separate the kinds of client state,
and shape data for each client in its own backend. Eight sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 2); the answer in Appendix J
- screen: *Where should server data live? @server | Answer: in a query cache, not a global store
  @cache | More questions in the chapter review @more

A question from the chapter review: where should server data live in a client application? Think
about it. In a query cache owned by the server, with revalidation and invalidation after changes. A
long-lived global store treats server data as client-owned, so its copies go stale. The chapter
review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the storefront rebuild @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example renders only the checkout in the browser, with a state machine
for its pending payment states. Then practice the chapter with its flashcards, quiz, mind map and
guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
