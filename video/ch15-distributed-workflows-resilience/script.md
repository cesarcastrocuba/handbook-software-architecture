---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch15-distributed-workflows-resilience.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 15, Distributed Workflows and Resilience

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Every remote call can fail.

Assume that every remote interaction can be slow, fail, or succeed without telling you. Replace
distributed transactions with sagas and compensation, bound every call with a timeout, and shed load
before overload does it for you.

## 2. Protecting a remote call

- layout: figure
- visual: Figure 15.4, revealed from the request deadline to the fallback
- source: 15.4 Timeouts, Retries and Circuit Breakers
- figure: ch15-call-protection
- reveal: app @deadline | br @breaker | dep @inventory | rt @attempts | to @timeout | fb @fallback

Each order request has a deadline of three seconds. A circuit breaker guards the call to inventory.
Inside it, there are at most two more attempts, with backoff and an idempotency key. Each attempt
has a timeout of five hundred milliseconds. When the breaker is open, the caller gets a fallback or
fails fast.

## 3. Worked example: order placement

- layout: list
- visual: the resilience design of the rebuilt order placement, one decision at a time
- source: 15.7 Worked Example — Making Order Placement Resilient
- screen: A saga with a pivot step @saga | Pending payment, then a status query @pending | Outbox
  and inbox @outbox | *Order history shed before placement @shed

In the worked example, the rebuilt order placement uses an orchestrated saga: reserve stock,
authorize payment, confirm as the pivot, capture, then fulfill. An unclear payment stays pending
until a status query resolves it. Messages go through an outbox and an inbox. And under overload,
order history is shed before order placement.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Distributed Workflows and Resilience
- screen: A timeout on every remote call @timeout | Sagas with compensations @sagas | Repeated
  attempts at one layer only @attempts | *Bulkheads and load shedding @bulkheads

Before a review, ask four questions. Does every remote call have a timeout from measured latency? Do
multi-step operations use sagas with specified compensations? Do repeated attempts happen at one
layer only, for idempotent operations? And do bulkheads and load shedding contain overload?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
