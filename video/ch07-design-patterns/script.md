---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch07-design-patterns.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 7, Design Patterns in Architectural Context

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: A pattern earns its place by its problem.

Use a pattern when its problem is present and its consequences are acceptable, and name it in the
code. The most important choices are how domain logic is organized and how it reaches data.

## 2. Domain logic by complexity

- layout: figure
- visual: Figure 7.3, revealed from simple rules to rich ones, then the data patterns
- source: 7.3 Domain Logic Patterns
- figure: ch07-domain-logic
- reveal: low ts @simple | mid tmod @moderate | high dm @rich | sl @service | gw @gateways | map
  @mapper

Choose domain logic from the complexity of the rules. Simple, sequential rules fit a transaction
script. Moderate rules over record sets fit a table module. Rich, interacting rules need a domain
model with aggregates. A service layer is the entry point for all three. Scripts and table modules
use gateways or active record; a domain model needs a data mapper and repositories.

## 3. Worked example: a pattern review

- layout: list
- visual: what the order team's pattern review kept, removed and measured
- source: 7.7 Worked Example — Patterns in the Order Service
- screen: Each pattern named with its force @force | Factory and generic repository removed @removed
  | Twelve strategies became functions @functions | *Eleven patterns down to nine @nine

In the worked example, the team listed every pattern with the force it balanced. It removed an
abstract factory and a generic repository. Twelve single-method strategy interfaces became plain
functions. The pattern map fell from eleven patterns to nine, and about nine hundred lines were
removed with no change in behavior.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Design Patterns
- screen: Each pattern names its force @pattern | Domain logic chosen per module @domain | Data
  access matches it @data | *No blocking work on the event loop @concurrency

Before a review, ask four questions. Can each pattern be named with the force it balances? Is the
domain logic pattern chosen per module? Does data access match that pattern? And is the concurrency
structure explicit, with no blocking work on an event loop?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
