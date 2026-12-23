---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch11-decomposition.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 11, Decomposition and Service Granularity

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Distribute only for a reason.

Distribute only for a characteristic that a well-built modular monolith cannot provide. Draw service
boundaries along bounded contexts, split the data with the code, and decompose in small steps with a
way back.

## 2. Whether to distribute

- layout: figure
- visual: Figure 11.1, revealed from the candidate to the two outcomes
- source: 11.1 When (Not) to Distribute
- figure: ch11-when-distribute
- reveal: start @candidate | q1 reasons @reason | mod @module | q2 @measurable | prep @prepare | svc
  @extract

Take a candidate part of the system. Is there a named reason to distribute it, such as independent
deployment, scaling, fault isolation or security? If not, keep it as an enforced module. If there
is, is the benefit measurable? Not yet: prepare the boundary and revisit later. Yes: extract it as a
service, and plan for its costs.

## 3. Worked example: splitting the checkout

- layout: list
- visual: the four steps that decomposed the old checkout, with their results
- source: 11.7 Worked Example — Decomposing the Checkout Incrementally
- screen: Catalogue browsing first @catalog | Pricing: three weeks down to four days @pricing |
  Ordering and payment, with their data @ordering | *Legacy screens removed at zero traffic @legacy

In the worked example, the catalog went first, and product pages became much faster. Pricing
followed, and its lead time fell from three weeks to four days. Ordering and payment moved next,
together with their data. Finally, the legacy order screens were removed once their traffic reached
zero, and the old database was archived.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Decomposition and Granularity
- screen: A measurable reason for each service @reason | Each service owns its data @data | Designed
  consistency @consistency | *Small, reversible migration steps @migration

Before a review, ask four questions. Does each service exist for a named, measurable reason? Does
each service own its data, with no shared tables? Do operations that lost a local transaction have
designed consistency? And does migration go in small, reversible steps?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
