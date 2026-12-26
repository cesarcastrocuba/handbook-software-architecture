---
book: software-architecture-handbook
book_commit: 995e6f8a0e2fd286a4b33f1464100c96ef964e7f
subject:
  kind: chapter
  source: manuscript/chapters/ch19-performance-concurrency.qmd
language: en
target_seconds: 85
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 19, Performance and Concurrency by Design {#sec-performance-concurrency}

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. The `card` scene shows the chapter's reference
card and reveals its parts (`reveal`) as the narration names them; building it needs the edition's
site (`book-html.zip`) unpacked into `_site/`.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and the card's subtitle
- source: the chapter card's header and the first Key Takeaway
- caption: Measure before optimizing.

Performance and concurrency by design. Measure before optimizing, and optimize where time is
actually spent: usually waiting and moving data, not computing.

## 2. The chapter at a glance

- layout: card
- visual: the chapter's reference card, revealed part by part while the camera moves in on each: the
  main block, What it is, Key takeaways, then When to use this chapter
- source: the chapter's reference card (edition 1.9.0,
  `handbook-render/cards/web/ch19-landscape-light.svg`)
- card: ch19
- reveal: main @parts | panel-info @short | panel-takeaways @ideas panel-when

Here is the chapter at a glance. At its center, the parts of the chapter: latency, throughput and
contention, concurrency models, resource management patterns, data access, capacity, and a worked
example for a sale day. In short, performance is cheaper to design in than to tune before launch.
The key ideas: latency is a distribution, not an average, and waiting grows sharply near full
utilization.

## 3. A question and its answer

- layout: list
- visual: one review question, its answer from the chapter, and a pointer to the other review
  questions
- source: Chapter Review, Review Questions (question 1); the answer in Appendix J
- screen: *Why a percentile, not an average? @percentile | Answer: an average hides the slow
  requests @hides | More questions in the chapter review @more

A question from the chapter review: why is a ninety-ninth percentile objective more useful than an
average? Think about it. An average hides the slow requests that users notice: an average of eighty
milliseconds can hide four seconds at the tail. A budget then divides the objective among the steps
of the request. The chapter review has more questions, answered in Appendix J.

## 4. See it, then practice it

- layout: list
- visual: the worked example in one line, then the chapter's practice box and the Study this book
  section
- source: the worked example, the Practice this chapter box and Study this book
- screen: Worked example: the sale day @example | Practice: flashcards, quiz, mind map, guided tour
  @practice | *Study this book @study

To see it applied, the worked example keeps order placement under eight hundred milliseconds at
three times last year's peak. Then practice the chapter with its flashcards, quiz, mind map and
guided tour, then Study this book.

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
