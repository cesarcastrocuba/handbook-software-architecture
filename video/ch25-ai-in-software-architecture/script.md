---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch25-ai-in-software-architecture.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 25, AI in Software Architecture

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: A model is an unreliable dependency.

Treat a model as an unreliable, expensive, external dependency: put it behind a port, give its
prompts and outputs contracts, and measure its quality with evaluations. Review what coding agents
produce like any other change.

## 2. A model behind a port

- layout: figure
- visual: Figure 25.1, revealed from the application service to the adapters
- source: 25.1 Model-Backed Components
- figure: ch25-model-port
- reveal: caller app @application | mport @port | rport @retrieval | tools @tools | madapter fake
  @adapter

An application service owns the prompt contract, validation, fallback and budgets. It calls a model
port, named for the task and typed. A retrieval port works with the caller's permissions, and tools
are read-only use cases. Behind the model port sits a provider adapter, or a fake model for tests.

## 3. Worked example: an order support assistant

- layout: list
- visual: the design of the order support assistant and its results
- source: 25.6 Worked Example — An Order-Support Assistant Built with Specifications
- screen: A support module behind ports @support | Two read-only tools @tools | An evaluation set
  gates every change @evaluation | *Sixty percent answered without a hand-off @sixty

In the worked example, an order support assistant lives in a new support module, with the model
behind ports. It has two read-only tools, and no tool can change state. An evaluation set with forty
adversarial cases gates every change. After launch, the assistant answered about sixty percent of
order questions without a hand-off.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, AI in Software Architecture
- screen: A port per task, with a fake @port | Versioned prompts, validated outputs @prompts |
  Evaluations gate changes @evaluation | *Budgets and a fallback @fallback

Before a review, ask four questions. Does every model call sit behind a port named after the task,
with a fake for tests? Are prompts versioned and outputs validated? Does an evaluation set gate
changes to prompts and models? And does each model feature have a latency budget, a cost budget and
a fallback?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
