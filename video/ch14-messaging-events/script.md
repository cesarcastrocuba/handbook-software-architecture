---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch14-messaging-events.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 14, Messaging and Event-Driven Design

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: A command asks, an event tells.

Decide what each message means before deciding how it travels: a command asks, an event tells.
Assume every message can arrive more than once, make every consumer idempotent, and evolve schemas
compatibly.

## 2. Command, event, query

- layout: figure
- visual: Figure 14.1, the three kinds of message revealed in turn
- source: 14.1 Messages, Commands and Events
- figure: ch14-message-kinds
- reveal: ord bus pay @command | loy ana ful @event | cat @query

Ordering sends a command, authorize payment, through a queue to its one receiver, Payment, which
owns it. It publishes an event, order confirmed, to any number of subscribers: loyalty, analytics
and fulfillment. And it asks the catalog a query, get product, which is synchronous.

## 3. Worked example: order confirmation

- layout: list
- visual: the messaging decisions that replaced the old synchronous chain
- source: 14.7 Worked Example — Event Design for Order Confirmation
- screen: A command to payment, an event to all @command | Order state in the event @state |
  Published through an outbox @outbox | *Delivered twice, counted once @twice

In the worked example, payment now gets a command, and confirmation is an event to any subscriber.
The old synchronous chain is gone, so a slow warehouse no longer delays orders. The event carries
the order's state: lines, totals and address. It is published through an outbox. And a test delivers
every message twice and out of order, with no points counted twice.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Messaging and Event-Driven Design
- screen: Named for its intent @intent | Event state limited to the contract @contract | Schemas
  checked in the build @schemas | *Idempotent consumers, tested replay @idempotent

Before a review, ask four questions. Is each message named for its intent: a command, an event or a
query? Is the state in each event limited to the contract? Are schemas registered and checked in the
producer's build? And is every consumer idempotent, with a tested replay procedure?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
