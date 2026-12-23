---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch18-secure-software-design.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 18, Secure Software Design

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Security as a property of the design.

Make security a property of the design, not a layer added later. Model threats for each significant
change, treat all input as untrusted, enforce authorization close to the domain, and keep secrets
out of code.

## 2. Authentication and authorization

- layout: figure
- visual: Figure 18.4, revealed from the customer to the audit log
- source: 18.4 Authentication and Authorization in the Application
- figure: ch18-authz
- reveal: user idp @customer | bff @token | ad @adapter | app @object | dom audit @audit

The customer signs in with the identity provider. The web backend for frontend exchanges the token
for one scoped to each audience. The adapter validates the token and maps it to a principal. The
application service checks every object: is this the owner, or a support role? Then it reaches the
domain, and writes an audit log.

## 3. Worked example: saved payment methods

- layout: list
- visual: the security design of saved payment methods, one decision at a time
- source: 18.8 Worked Example — Securing Saved Payment Methods
- screen: Eleven threats, each with a mitigation @threat | No card data, provider tokens only @card
  | An ownership check in every use case @ownership | *A penetration test before launch @penetration

In the worked example, the threat model for saved payment methods found eleven threats, each with a
mitigation as an acceptance criterion. No card data enters the system: only provider tokens. Every
saved card use case checks ownership. Before launch, a penetration test found no way to reach
another customer's saved methods.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Secure Software Design
- screen: Threat models for significant changes @threat | Input untrusted, queries parameterized
  @input | Authorization for every object @authorization | *Secrets from a secret store @secrets

Before a review, ask four questions. Are significant changes threat-modeled by the team? Is all
input treated as untrusted, with parameterized queries? Is authorization enforced in the application
for every object? And do secrets come from a secret store, never from code?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
