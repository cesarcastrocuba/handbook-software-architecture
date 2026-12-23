---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch06-modularity.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 6, Modularity

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: A module is defined by what it hides.

A module is defined by what it hides. Draw boundaries around capabilities that change together, give
each module a small interface and its own data, and enforce the boundary in the build.

## 2. Anatomy of a module

- layout: figure
- visual: Figure 6.1, revealed from the public interface to the forbidden access
- source: 6.1 Modules and Boundaries
- figure: ch06-module-anatomy
- reveal: api @public | app @handlers | dom @domain | repo db @repositories | caller @another

A module has a public interface of commands, queries, events and view types. Behind it sit the
use-case handlers, the domain model, and the repositories that reach the schema it owns. Another
module may call the public interface, but never its repositories or its data.

## 3. Worked example: the checkout core

- layout: list
- visual: the modules of the checkout core and how their boundaries are kept
- source: 6.6 Worked Example — Building the Checkout's Modular Core
- screen: Four modules for the core @four | Cart and pricing merged @merged | A schema and database
  user per module @schema | *Violations on an allow-list that only shrinks @violations

In the worked example, the checkout core gets four modules, chosen from event storming and a year of
change history. Cart and pricing are merged, because they always changed together. Each module owns
its schema and has its own database user. Architecture tests enforce the dependency rules, and the
known violations sit on an allow-list that only shrinks.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Modularity
- screen: Named for a capability, one owner @capability | A small interface, never persistence
  @interface | One module per schema @schema | *Boundaries enforced in the build @boundaries

Before a review, ask four questions. Is each module named for a business capability, with one owning
team? Does it expose a small interface, and never its persistence? Does each schema belong to
exactly one module? And are boundaries enforced in the build, with an allow-list that only shrinks?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
