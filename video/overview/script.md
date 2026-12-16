---
book: software-architecture-handbook
book_commit: 289b629a2ac995b12f2a521128976672148f5616
subject:
  kind: overview
language: en
target_seconds: 120
voice: owner-clone
status: approved
---

# Software Architecture Handbook: overview

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned.

## 1. Title

- layout: title
- visual: "Software Architecture Handbook" and the catalog summary, in the book's theme
- source: `book.yaml` (catalog summary)

Every codebase has an architecture. The question is whether its team can explain it, test it and
change it safely, and whether it stays that way a year later.

## 2. Purpose

- layout: statement
- visual: the levels it covers appear one by one: decisions, modules, domain models, interfaces,
  code
- source: Introduction, Purpose
- screen: Decisions @decisions | Modules @modules | Domain models @domain | Interfaces @interfaces |
  Code @code

The Software Architecture Handbook is a practitioner reference for giving one software system that
kind of structure, and for keeping it. It goes from architectural decisions down to modules, domain
models, interfaces and code.

## 3. Three disciplines

- layout: diagram
- visual: three columns, enterprise, solutions and software architecture; the software column is
  highlighted
- source: Introduction, Software, Solutions and Enterprise Architecture
- shape: columns
- screen: Enterprise: the whole organization @Enterprise | Solutions: one solution across systems
  and teams @Solutions | *Software: inside one system, in depth @This book

Enterprise architecture looks at the whole organization. Solutions architecture designs one
solution across several systems and teams. This book goes inside one system, with the depth the
other two leave out.

## 4. Six questions

- layout: list
- visual: the six parts of the book, each with its question
- source: Introduction, Structure of the Handbook (Parts of the handbook table)
- screen: What makes a structure good? @What makes | Which shapes can a system take? @Which shapes |
  How does the domain drive the model? @domain | How do parts communicate? @communicate | How is
  quality designed in? @quality | How does it stay changeable? @changeable

It is organized in six parts, each answering one question. What makes a structure good? Which
shapes can a system take, and how are boundaries kept? How does the domain drive the model and its
data? How do parts communicate across processes? How is quality designed in? And how does the
architecture stay visible and changeable over time?

## 5. From decision to code

- layout: diagram
- visual: a module boundary drawn from the domain, then enforced by an architecture test
- source: Introduction, Objectives (items 3 and 6); Structure of the Handbook (Part V)
- shape: flow
- screen: Domain @domain | Module boundary @boundaries | Code @code | Architecture test @tests
- caption: The architecture is something you can check, not just a diagram on a wall.

You will define module and service boundaries from the domain and enforce them in code, with tests
that fail when the structure erodes, so the architecture is something you can check, not just a
diagram on a wall.

## 6. Same anatomy, every chapter

- layout: list
- visual: the chapter anatomy as a checklist that ticks itself
- source: Introduction, Structure of the Handbook (chapter anatomy)
- screen: When to use it @when | Key takeaway @takeaway | Example from the checkout @example |
  Common pitfall @pitfall | Trade-off table @trade | Worked example @worked | Review checklist
  @checklist

Every chapter follows the same anatomy: when to use it, a key takeaway, an example from the
reference checkout for each section, a common pitfall, a trade-off table, a worked example and a
review checklist.

## 7. Who it is for

- layout: list
- visual: reader profiles appear as tags
- source: Introduction, Objectives
- screen: Software architects @software | Tech leads @tech | Senior developers @senior

It is written for software architects, tech leads and senior developers who shape a system every
day.

## 8. Close

- layout: closing
- visual: the handbook's web address and its two companion books
- source: `book.yaml` (licence, repository); Introduction (companion handbooks)
- screen: Solutions Architecture Handbook @Solutions | Enterprise Architecture Handbook @Enterprise

The handbook is free to read online, alongside its companions, the Solutions and the Enterprise
Architecture Handbooks. This voice was generated with artificial intelligence from my own.
