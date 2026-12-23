---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch17-code-quality.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 17, Code Quality and Craftsmanship

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Code written for the next reader.

Write code for the next reader: name things in the domain's language, and keep units small and deep.
Refactor in small steps under tests, review changes for design, and let tools check what is
mechanical.

## 2. Refactoring in small steps

- layout: figure
- visual: Figure 17.2, the refactoring loop revealed step by step
- source: 17.2 Refactoring
- figure: ch17-refactoring
- reveal: need @feature | prep @preparatory | step @small | test @tests | commit @commit | feat
  @then | tidy @tidy

When a feature or fix is needed, start with a preparatory refactoring that makes the change easy.
Work in small steps, automated where possible. Run the tests after each one: if they pass, commit;
if they fail, undo. Then make the easy change, and tidy up after it.

## 3. Worked example: lead time in ordering

- layout: list
- visual: the quality measures the order team adopted and what they changed
- source: 17.7 Worked Example — Raising Code Quality in the Order Service
- screen: One error-handling convention @error | Reviews within four hours @reviews | The largest
  service split in five @split | *Lead time back to one day @lead

In the worked example, the team agreed on one error-handling convention, after finding three.
Reviews of small changes now return within four hours. The largest application service was split
into five, through twenty-three small refactorings. Lead time, which had grown to four days,
returned to about one day.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Code Quality and Craftsmanship
- screen: Names in the domain language @names | Continuous, tested refactoring @refactoring |
  Reviews check design first @reviews | *Rules automated in the pipeline @formatting

Before a review, ask four questions. Do names follow the domain language? Is refactoring continuous,
and protected by tests? Do reviews check design and boundaries first? And are formatting, typing and
architecture rules automated in the pipeline?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
