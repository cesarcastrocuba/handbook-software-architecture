---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch17-code-quality.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 17, Code Quality and Craftsmanship {#sec-code-quality}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Write code for the next reader.

Code quality and craftsmanship. Write code for the next reader: name things in the domain's
language, keep units small and deep, and make the design visible.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter and the section chips
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch17-landscape-light.svg`)
- card: ch17
- reveal: main @codebase | panel-info @short | panel-takeaways @ideas | panel-when sections
  @sections

Here is the chapter at a glance. At its center, how to keep a codebase readable: a community style
guide with automatic formatting for most teams, custom conventions for specific needs, or
conventions team by team. In short, architecture is realized in code, and it decays in code. The key
ideas: refactoring is continuous, small and behavior-preserving, and code review is architecture
practice. Seven sections cover it.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 4); the answer in Appendix J
- screen: *How does a ratchet work? @ratchet | Answer: the count of violations can only fall @level
  | More questions in the chapter review @more

A question from the chapter review: how does a ratchet introduce a quality gate on a code base with
many existing violations? Think about it. It records the current level of violations, fails the
build if a change makes it worse, and lowers the baseline whenever it improves. The chapter review
has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the order service code @example | Practice: flashcards, quiz, mind map,
  guided tour @practice | *Study this book @study

To see it applied, the worked example agrees one error-handling convention, and splits the largest
service into five through small refactorings. Then practice the chapter with its flashcards, quiz,
mind map and guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
