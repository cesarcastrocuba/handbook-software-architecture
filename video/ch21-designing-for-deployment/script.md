---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch21-designing-for-deployment.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 21, Designing for Deployment {#sec-designing-for-deployment}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Disposable, stateless, configured by environment.

Designing for deployment. Design applications to be disposable, stateless where possible, and
configured by their environment.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch21-landscape-light.svg`)
- card: ch21
- reveal: main @checklist | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, a review checklist: stateless, disposable instances
with fast startup and graceful shutdown, explicit backing services, and one immutable artifact per
commit, promoted unchanged with injected configuration. In short, a system that cannot be deployed
safely and often cannot be improved quickly. The key ideas: run the same artifact in every
environment, and deployment becomes routine when changes are small. Six sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 4); the answer in Appendix J
- screen: *Canary or flagged rollout? @canary | Answer: infrastructure versus user-visible features
  @infrastructure | More questions in the chapter review @more

A question from the chapter review: when would you expose a risky change through a canary, and when
through a flagged rollout? Think about it. A canary for infrastructure or broad code changes,
compared with the old version on a small share of traffic. A flagged feature with a percentage
rollout for user-visible features. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: deploying the order service @example | Practice: flashcards, quiz, mind
  map, guided tour @practice | *Study this book @study

To see it applied, the worked example builds one image per commit, and an automatic canary rolls
each release back on regression. Then practice the chapter with its flashcards, quiz, mind map and
guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
