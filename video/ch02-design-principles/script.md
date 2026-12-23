---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch02-design-principles.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 2, Design Principles

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Less to understand for a safe change.

Good design reduces what a developer must understand to make a change safely. Keep related things
together, hide decisions behind stable interfaces, and point dependencies toward what changes least.

## 2. Two kinds of complexity

- layout: figure
- visual: Figure 2.1, revealed from the problem domain to the two outcomes of accidental complexity
- source: 2.1 Managing Complexity: Essential and Accidental
- figure: ch02-complexity
- reveal: prob @problem | ess @essential | model @deep | sol @solution | acc @accidental | inv
  @investment | debt @debt

Complexity has two sources. The problem domain brings essential complexity: model it faithfully and
contain it in deep modules. Solution choices bring accidental complexity. When it buys a
characteristic, it is a deliberate investment, recorded with its benefit. When it buys nothing, it
is debt, so remove it.

## 3. Worked example: pricing

- layout: list
- visual: the diagnosis and the three changes to the order service's pricing, one by one
- source: 2.7 Worked Example — Untangling the Order Service's Pricing Code
- screen: Eleven files per discount change @eleven | A deep pricing module @pricing | Money and
  currency value types @money | *The dependency cycle inverted @cycle

In the worked example, one market discount needed edits in eleven files across four packages. The
team built a deep pricing module with a single quote operation. It replaced raw strings with money
and currency value types, and broke the cycle between orders and pricing by inverting the
dependency.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Design Principles
- screen: Each module hides a decision @hide | One kind of change, one module @kind | Strong
  coupling inside modules @coupling | *No cycles in the component graph @graph

Before a review, ask four questions. Does each module hide a decision likely to change? Does one
kind of change stay inside one module? Is strong coupling kept within module boundaries? And is the
component graph free of cycles?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
