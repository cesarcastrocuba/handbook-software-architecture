---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch23-evolving-architecture.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 23, Evolving Architecture and Technical Debt {#sec-evolving-architecture}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Protect what matters, keep it reversible.

Evolving architecture and technical debt. Design for change by protecting the characteristics that
matter with fitness functions, and by keeping decisions reversible.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch23-landscape-light.svg`)
- card: ch23
- reveal: main @takeaway | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, the key takeaway: protect what matters with fitness
functions, make technical debt visible, pay it down in the code that changes most, and get legacy
code under test before changing it. In short, no architecture survives years of change unchanged.
The key ideas: an evolutionary architecture makes change cheap, and debt is useful only when it
leads to decisions. Six sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 3); the answer in Appendix J
- screen: *What is a characterization test? @characterization | Answer: it pins what the code does
  today @actually | More questions in the chapter review @more

A question from the chapter review: what is a characterization test, and why does it come first with
legacy code? Think about it. It records what the code actually does, not what it should do, so that
any change in behavior is detected. Legacy code embodies rules nobody remembers, and the test pins
them before refactoring. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the returns module @example | Practice: flashcards, quiz, mind map, guided
  tour @practice | *Study this book @study

To see it applied, the worked example guards dependencies and budgets with fitness functions, and
replaces the legacy returns module step by step. Then practice the chapter with its flashcards,
quiz, mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
