---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch24-socio-technical-architecture.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 24, Socio-Technical Architecture

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Team and system boundaries designed together.

Design team boundaries and system boundaries together, so that each team owns what it can understand
and change on its own. Limit cognitive load, make ownership explicit, and spread decisions to the
teams.

## 2. Team types

- layout: figure
- visual: Figure 24.2, the team types revealed around a stream-aligned team
- source: 24.2 Team Topologies and Cognitive Load
- figure: ch24-topologies
- reveal: sa @stream | pl @platform | cs @complicated | en @enabling | sa2 @collaboration

At the center is a stream-aligned team, delivering a business stream from end to end. A platform
team offers deployment, observability and messaging as a service. A complicated-subsystem team owns
the pricing engine. An enabling team brings new capabilities. And with another stream-aligned team,
collaboration is temporary.

## 3. Worked example: reorganizing the checkout

- layout: list
- visual: the team design adopted with the rebuild and what it changed
- source: 24.6 Worked Example — Reorganizing Around the Checkout's Contexts
- screen: Five teams by bounded context @five | Platform and pricing teams in support @platform |
  Code owners and orphan checks @owner | *Lead time from six weeks to one @lead

In the worked example, three layer-based teams became five stream-aligned teams, one per bounded
context. A platform team and a pricing team support them. Code owner files make ownership explicit,
and checks find orphaned components. Changes touching only one team rose from fifteen to ninety
percent, and lead time fell from six weeks to under one.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Socio-Technical Architecture
- screen: Teams aligned with boundaries @team | Ownership fits cognitive capacity @cognitive |
  Explicit ownership of code and alerts @alerts | *An advice process for decisions @decentralized

Before a review, ask four questions. Are team boundaries aligned with component and domain
boundaries? Does each team's ownership fit its cognitive capacity? Is ownership of code, alerts and
runbooks explicit? And are architecture decisions decentralized, with an advice process and records?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
