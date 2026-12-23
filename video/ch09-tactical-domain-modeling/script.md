---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch09-tactical-domain-modeling.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 9, Tactical Domain Modeling

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Aggregates as small as the invariants allow.

Put each business rule with the data it governs, make values immutable, and draw aggregates as small
as the true invariants allow. Change one aggregate per transaction, and let domain events carry the
consequences.

## 2. The order aggregate

- layout: figure
- visual: Figure 9.3, revealed from the root to the references by identity
- source: 9.3 Aggregates and Invariants
- figure: ch09-aggregate
- reveal: root @root | lines @lines | atts @attempts | addr @address | caller @application | cust
  prod @identity

The order aggregate has one root, which holds its state and its version. Inside it are the order
lines, as values, the payment attempts, as entities, and the delivery address. The application
service makes every change through the root. The customer and the products are other aggregates,
referenced only by identity.

## 3. Worked example: modeling the order

- layout: list
- visual: the invariants, eventual rules and evidence behind the order aggregate
- source: 9.7 Worked Example — Modeling the Order Aggregate
- screen: Five true invariants @five | Three eventual rules after commit @eventual | An idempotent
  payment callback @callback | *Conflicts below one in ten thousand @conflicts

In the worked example, design-level event storming found five true invariants, such as one payment
attempt in progress at a time. Loyalty points, stock release and notification are eventual rules,
run after commit. A repeated payment callback with the same attempt identifier changes nothing.
Under load, version conflicts stayed below one in ten thousand commands.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Tactical Domain Modeling
- screen: Immutable value objects @value | Aggregates around true invariants @aggregate | One
  aggregate per transaction @transaction | *Events named as business facts @events

Before a review, ask four questions. Are domain concepts immutable value objects, not primitives? Is
each aggregate drawn around true invariants, with changes through its root? Does one transaction
change one aggregate? And are domain events named as business facts and sent reliably after commit?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
