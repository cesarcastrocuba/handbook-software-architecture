---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch21-designing-for-deployment.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 21, Designing for Deployment

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Deployment separated from release.

Design applications to be disposable, stateless where possible, and configured by their environment.
Build one immutable artifact, integrate small changes into the main branch continuously, and
separate deployment from release.

## 2. Progressive delivery

- layout: figure
- visual: Figure 21.5, the release revealed from the dark deployment to the flag's removal
- source: 21.5 Feature Flags and Progressive Delivery
- figure: ch21-progressive
- reveal: dep @dark | emp @employees | one @percent | mkt @whole | all @users | rm @remove

A change is deployed dark, with its flag off. It is released first to employees, then to five
percent of one market, with an automated comparison. A regression halts it and rolls it back. Then
the whole market, then all users. Finally, remove the release flag and the old code path.

## 3. Worked example: daily deployment

- layout: list
- visual: the deployment design of the rebuilt order service and what it changed
- source: 21.6 Worked Example — From Monthly Releases to Daily Deployment
- screen: One image per commit @image | Trunk-based development @trunk | An automatic canary with
  rollback @canary | *About fifteen deployments a week @fifteen

In the worked example, the order service now builds one image per commit, promoted unchanged with
injected configuration. Developers work on the trunk with short-lived branches. An automatic canary
compares each release and rolls it back on regression. Monthly releases gave way to about fifteen
deployments a week, and lead time fell to under an hour.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Designing for Deployment
- screen: Stateless, disposable instances @stateless | One immutable artifact @artifact | Expand and
  contract schemas @schema | *Daily integration into the trunk @trunk

Before a review, ask four questions. Are instances stateless and disposable, with fast startup and
graceful shutdown? Is one immutable artifact promoted unchanged, with configuration injected? Do
schema changes follow expand and contract? And are changes integrated into the trunk daily?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
