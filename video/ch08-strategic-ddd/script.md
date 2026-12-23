---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch08-strategic-ddd.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 8, Strategic Domain-Driven Design

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Invest where the business competes.

Invest design effort where the business competes, and buy or simplify the rest. Draw bounded
contexts around consistent language, not around data or technology, and make their relationships
explicit.

## 2. Core, supporting, generic

- layout: figure
- visual: Figure 8.1, the subdomains of the online retailer revealed by kind
- source: 8.1 Problem Space: Subdomains and the Core Domain
- figure: ch08-subdomains
- reveal: pricing ordering @core | catalogue fulfil cust @supporting | pay tax ident email @generic

In the online retailer, pricing and ordering are the core: that is where the business competes, so
build them with rich models. The catalog, fulfillment and customer accounts are supporting, built
simply. Payment processing, tax, identity and email delivery are generic: buy them or adopt them.

## 3. Worked example: mapping the checkout

- layout: list
- visual: what event storming found and how the new contexts replaced the old system
- source: 8.7 Worked Example — Mapping the Checkout's Domain
- screen: Three meanings of order @three | Order, shipment, invoice @shipment | Pricing moved first
  @pricing | *An anti-corruption layer for legacy orders @anti

In the worked example, event storming found three meanings of order in the old system. They became
the order in ordering, the shipment in fulfillment, and the invoice in finance. Pricing, the core
subdomain with the highest rate of change, moved first. An anti-corruption layer let the new context
read legacy orders in its own language.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Strategic Domain-Driven Design
- screen: Subdomains classified, investment to match @subdomains | Each context named, owned, with a
  glossary @bounded | The map says who adapts to whom @map | *Units and teams follow boundaries
  @deployable

Before a review, ask four questions. Are subdomains classified as core, supporting or generic, with
investment to match? Does each bounded context have a name, an owner and a glossary? Does the
context map say who adapts to whom? And do deployable units and teams follow context boundaries?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
