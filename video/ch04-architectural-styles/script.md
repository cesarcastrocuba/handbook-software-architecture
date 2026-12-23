---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch04-architectural-styles.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 4, Architectural Styles

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Each style is a bundle of trade-offs.

No style is best; each is a bundle of trade-offs. Choose the simplest style that meets the ranked
characteristics, and distribute only the parts whose characteristics really differ. A modular
monolith is a legitimate destination.

## 2. Selecting a style

- layout: figure
- visual: Figure 4.7, revealed from the characteristics to the decision record
- source: 4.7 Selecting and Combining Styles
- figure: ch04-selection
- reveal: chars @ranked | cons @constraints | quanta @quanta | comp @compare | style @primary |
  integ @integration | adr @record

Selection starts from the ranked characteristics and the constraints: teams, skills and platform.
Identify the architecture quanta, then compare candidate styles for each quantum. Choose a primary
style with local variations, an integration style between quanta, and a decision record with its
fitness functions.

## 3. Worked example: the checkout platform

- layout: list
- visual: the constraints, the candidates and the hybrid the team chose
- source: 4.8 Worked Example — Choosing the Checkout's Style
- screen: Five times normal load, two teams @load | Three candidate styles compared @three | Core: a
  modular monolith @monolith | Catalogue: a separate service @catalog | *Events between the two
  quanta @events

In the worked example, the checkout must handle five times normal load with two teams. They compare
three candidate styles and choose a hybrid of two quanta. The core is a modular monolith with cart,
order and payment. The product catalog is a separate service, scaled on its own. Notification and
loyalty subscribe to events from the core.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Architectural Styles
- screen: Domain-based partitioning @partitioning | Topology justified by characteristics @topology
  | Data ownership enforced @ownership | *Two alternatives compared @alternatives

Before a review, ask four questions. Is the top-level partitioning stated, and based on the domain?
Is the deployment topology justified by characteristics? Is data ownership defined and enforced for
every schema? And was the style compared with at least two alternatives?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
