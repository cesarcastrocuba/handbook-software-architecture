---
book: software-architecture-handbook
book_commit: a2ebc1937fc63215c1cf2d312f6db141a66e89cb
subject:
  kind: chapter
  source: manuscript/chapters/ch13-front-end-architecture.qmd
language: en
target_seconds: 80
voice: owner-clone
status: approved
---

# Software Architecture Handbook: chapter 13, Client and Front-End Architecture

Each scene has a layout, what is shown, the book passage it is based on (`source`), and the spoken
text. Only the spoken text is narrated and captioned. A `figure` scene draws the chapter's own
figure from `assets/diagrams/src/` and reveals its parts (`reveal`) as the narration names them.

## 1. Title

- layout: title
- visual: the book's name, the chapter heading and one line on what the chapter covers
- source: chapter opening and Key Takeaway
- caption: Rendering chosen per route.

Choose the rendering model per route, keep server data and local interface state separate, and
compose APIs for each client in a backend for frontend. Treat performance and accessibility as
budgets checked in every build.

## 2. Backends for frontends

- layout: figure
- visual: Figure 13.3, revealed from the clients to the domain APIs
- source: 13.3 Backend for Frontend and API Composition
- figure: ch13-bff
- reveal: web mob @web | bffw @session | bffm @adapts | cat pri stock ord @domain | rec
  @recommendations

The web storefront and the mobile app each have their own backend for frontend. The web one holds
the session and composes the calls for each page. The mobile one adapts image sizes and app
versions. Both call the same domain APIs: catalog, pricing, inventory and orders. Recommendations
are optional, with a time limit of three hundred milliseconds.

## 3. Worked example: the storefront rebuild

- layout: list
- visual: the architecture decisions of the storefront rebuild, one by one
- source: 13.8 Worked Example — Rebuilding the Storefront Client
- screen: Static, server and client rendering by route @static | A state machine for checkout
  @machine | A backend for frontend per client @backend | *No micro-frontends for two teams @micro

In the worked example, content pages are static, product pages are rendered on the server, and only
the checkout renders in the browser. The checkout uses a state machine, with explicit pending
payment states. Web and mobile each get a backend for frontend. With only two teams, there are no
micro-frontends; trunk-based delivery ended the release queue.

## 4. Review checklist

- layout: list
- visual: four of the chapter's review questions, one by one
- source: Review Checklist, Client and Front-End Architecture
- screen: Rendering chosen per route @rendering | Server data separate from interface state @server
  | A backend for frontend per client @client | *Budgets checked in every build @budgets

Before a review, ask four questions. Is the rendering model chosen per route? Is server data kept as
a cache, separate from interface state? Does each client type have its own backend for frontend,
with no domain rules in it? And are performance and accessibility budgets checked in every build?

## 5. Closing

- layout: closing
- visual: the book's name and address
- source: the chapter

The full chapter, with its tables and its sources, is in the Software Architecture Handbook.
