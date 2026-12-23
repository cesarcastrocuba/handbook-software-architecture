---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch05-domain-centric-architectures.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 5, Domain-Centric Architectures

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Dependencies point toward policy.

Decide the direction of dependencies before the folder structure. When every technology depends on
the application, and the application depends on nothing technical, business rules can be tested in
isolation.

## 2. Ports and adapters

- layout: figure
- visual: Figure 5.2, revealed from the core to the configurator
- source: 5.2 Hexagonal Architecture (Ports and Adapters)
- figure: ch05-hexagonal
- reveal: place core @driving | driven @driven | sql http pub fake @adapters | rest cons test
  @controller | conf @configurator

In the order service, a driving port, place order, leads to the use case and the order state
machine. The core declares driven ports for the repository, inventory, payment and events. Adapters
implement them: a relational repository, HTTP clients, a publisher and in-memory fakes. A REST
controller, a message consumer and the test harness drive it. One configurator wires adapters to
ports.

## 3. Worked example: no rewrite

- layout: list
- visual: the four steps that moved the order service to ports and adapters
- source: 5.7 Worked Example — Introducing Ports into an Existing Order Service
- screen: Use case behind a driving port @extracted | Payment as a domain port @payment | One
  contract suite: fake and sandbox @contract | *A build check guards the core @build

In the worked example, the team extracted the place order use case behind a driving port, without a
rewrite. It declared payment authorization as a port in domain terms. One contract test suite runs
against both a fake and the provider sandbox. A build check stops the core from importing the
provider's library. The provider change then touched one adapter.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Domain-Centric Architectures
- screen: Ports named in domain terms @port | Adapters make no business decision @adapters | A fake
  for each driven port @fake | *Core tests need no infrastructure @core

Before a review, ask four questions. Is every port named in domain terms? Do adapters translate
without making business decisions? Does each driven port have a fake that passes the same contract
tests? And do core tests run without a database, broker or network?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
