---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch10-data-design.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 10, Data Design Inside the System

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Data models chosen from access patterns.

Choose the data model from the access patterns and the consistency the context needs, not from
habit. Keep the write model small, give demanding reads their own models, and change schemas in
compatible steps.

## 2. Commands, events and read models

- layout: figure
- visual: Figure 10.4, revealed from the commands to the queries
- source: 10.4 CQRS and Read Models
- figure: ch10-cqrs
- reveal: cmd @commands | wm @write | db @record | ev @events | p1 r1 @history | p2 r2 @support | q
  @queries

Commands, such as place or cancel, reach the write model, the order aggregate. It is saved in the
system of record, with an outbox, and order events follow. One projection builds the history read
table; another builds a support read model in a document store. Queries read those models, never the
write model.

## 3. Worked example: ordering and search

- layout: list
- visual: the stores chosen for ordering, search and payment, and how they were tested
- source: 10.8 Worked Example — Data Design for Ordering and Search
- screen: Ordering: one relational schema with the outbox @relational | A search index fed by
  catalogue events @search | The payment ledger is event-sourced @payment | *History rebuilt from
  events in forty minutes @rebuild

In the worked example, ordering keeps one relational schema as the system of record, with the outbox
in the same schema. Product search moved from slow queries to an index fed by catalog events. Only
the payment ledger is event-sourced, because its history is the record. A rebuild test recreated the
history table from events in forty minutes.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Data Design
- screen: Access patterns with targets @access | One system of record per piece of data @record |
  Short transactions, no remote calls @transactions | *Expand and contract schema changes @schema

Before a review, ask four questions. Are access patterns listed with volume, latency and consistency
targets? Does each piece of data have one system of record? Are transactions short, with no remote
calls? And are schema changes backward compatible, staged with expand and contract?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
