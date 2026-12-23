---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch22-architecture-as-code.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 22, Architecture as Code and Living Documentation

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Architecture knowledge kept with the code.

Keep architecture knowledge where the code is, in plain text, reviewed with the code. Generate
diagrams from a model, record significant decisions as short immutable records, and test what must
stay true.

## 2. A decision record's life

- layout: figure
- visual: Figure 22.3, the lifecycle of a decision record revealed step by step
- source: 22.3 Decision Records in the Repository
- figure: ch22-adr
- reveal: need @significant | prop @proposed | disc @discussion | acc @accepted | rej @rejected |
  sup @supersedes | dep @deprecated

When a significant decision is needed, it is proposed as a record in a pull request. A discussion
with the affected teams follows. The record is accepted, merged and never edited again; a rejected
proposal is recorded too. When the context changes, a new record supersedes it, or it is deprecated.

## 3. Worked example: living documentation

- layout: list
- visual: the documentation approach of the rebuilt checkout and what it changed
- source: 22.6 Worked Example — Living Documentation for the Checkout
- screen: Documentation in each repository @repository | Views rendered from one model @model |
  References generated, samples executed @generated | *First change in under two weeks @weeks

In the worked example, documentation now lives in each repository, reviewed in pull requests.
Diagram views are rendered from one model and checked against the code. References are generated,
and code samples run in the pipeline. A new developer's first significant change now takes under two
weeks, instead of six.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Architecture as Code and Living Documentation
- screen: Documentation in the repository @documentation | Diagrams checked against the code
  @diagrams | Decisions superseded, not edited @decisions | *Examples tested in the pipeline
  @examples

Before a review, ask four questions. Does documentation live in the repository and change with the
code? Are diagrams produced from a model and checked against the structure? Are decisions superseded
rather than edited? And are examples and claims tested in the pipeline?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
