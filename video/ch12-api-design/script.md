---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch12-api-design.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 12, API and Interface Design

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Designed from the consumer's goals.

Design the API from the consumer's goals, not from the provider's tables. Make errors, pagination
and repeated requests predictable, evolve by addition, and secure every operation at the object
level.

## 2. A request sent twice

- layout: figure
- visual: Figure 12.3, an idempotent create request revealed step by step
- source: 12.3 Errors, Pagination and Idempotency
- figure: ch12-idempotency
- reveal: client @storefront | api @key | order @creates | store @saves

The storefront sends a create request with an idempotency key. The order API creates the order once,
and saves the key with the order identifier for a day. If the response is lost in a timeout, the
storefront sends the same request again, with the same key. The API finds the key and returns the
same result, so no second order is created.

## 3. Worked example: the order API

- layout: list
- visual: the main design decisions of the new order API, one by one
- source: 12.7 Worked Example — Designing the Order API
- screen: Nine consumer goals mapped to operations @nine | Problem details with stable error types
  @errors | Cursor pages of at most one hundred items @cursors | *An idempotency key on every create
  @idempotency

In the worked example, workshops with each consumer produced nine goals, each mapped to operations.
Errors use problem details with stable types. Collections are paged with cursors, at most one
hundred items. Every create request needs an idempotency key, kept for a day. And placing an order
returns at once, with the order pending until payment completes.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, API Design
- screen: Operations from consumer goals @goals | Standard, machine-readable errors @errors |
  Breaking changes versioned @breaking | *Object-level authorization everywhere @authorization

Before a review, ask four questions. Are operations derived from consumer goals, in the domain
language? Do errors use standard codes and a stable, machine-readable body? Are breaking changes
given a new version and a retirement plan? And does every operation check object-level authorization
in the owning component?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
