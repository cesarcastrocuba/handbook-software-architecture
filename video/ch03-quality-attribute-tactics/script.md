---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch03-quality-attribute-tactics.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 3, Quality Attribute Tactics

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Tactics chosen from the scenario.

Choose tactics from the scenario, not from habit. Each tactic improves one response at a cost to
something else, so record the cost and protect the tactic with a fitness function.

## 2. From scenario to tactic

- layout: figure
- visual: Figure 3.1, revealed from the scenario to the recorded decision
- source: 3.1 From Quality Scenarios to Tactics
- figure: ch03-scenario-tactic
- reveal: src @source | env @environment | resp @response | tac @tactics | se @side | adr @decision

Start from a scenario. The source and stimulus: Payments is unavailable. The environment: peak load.
The response and its measure: accept orders within two seconds. Candidate tactics follow, such as a
timeout, a circuit breaker or degraded acceptance. Evaluate their side effects on other
characteristics, then record the decision with its fitness function.

## 3. Worked example: before the campaign

- layout: list
- visual: the order team's scenarios, tactics and the one conflict it resolved
- source: 3.8 Worked Example — Meeting the Order Service's Scenarios with Tactics
- screen: Four scenarios, one per characteristic @four | A fitness function for each tactic @fitness
  | Price cache rejected: stale promotions @cache | *Price list precomputed instead @precomputed

In the worked example, the order team wrote four scenarios, one for each ranked characteristic. Each
chosen tactic was traced to a fitness function. One conflict appeared: a cache for product prices
would have been faster, but could price an order with a stale promotion. The team rejected the cache
and precomputed the price list instead.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Quality Attribute Tactics
- screen: A scenario with a measure per characteristic @scenario | Each tactic names its measure
  @tactic | Side effects and conflicts recorded @side | *Fitness functions with owners @protected

Before a review, ask four questions. Does each driving characteristic have a scenario with a
response measure? Does each tactic name the measure it should move? Are side effects recorded and
conflicts resolved? And is each top characteristic protected by a fitness function with an owner?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
