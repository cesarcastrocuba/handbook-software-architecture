# Editorial brief — *Software Architecture Handbook*

| Field | Value |
| --- | --- |
| Status | **Approved** — Gate 1, 2026-12-07 |
| Approval evidence | Owner merge of [PR #1](https://github.com/cesarcastrocuba/handbook-software-architecture/pull/1) |
| Version | 0.1 |
| Date | 2026-12-07 |
| Repository | `handbook-software-architecture` |
| Catalog slug | `software-architecture-handbook` |
| Decision owner | Project owner |
| Related documents | [Outline](outline.md) · [`AGENTS.md`](../../AGENTS.md) |

## 1. Approval status

Approved at Gate 1 on 2026-12-07, when the owner merged PR #1. The owner also agreed the overall
size, the shared reference scenario, a dedicated front-end chapter and the repository name. This
approval does not cover the pilot (Gate 3) or any chapter text.

## 2. Purpose

The *Solutions Architecture Handbook* covers one solution across several systems and teams. It
treats software architecture — the internal structure of one system — only at its interfaces. This
book provides that missing depth: how a single system is structured, from architectural decisions
down to modules, domain models, interfaces and code, and how that structure is kept healthy as the
system evolves.

## 3. Reader and reader promise

**Primary readers:**

- software architects and tech leads responsible for the structure of one system;
- senior developers moving into design responsibility;
- solutions architects who need to review or reason about a system's internals.

Readers can program in at least one mainstream language. No specific language, framework or cloud
provider is assumed.

**After reading, the reader can:**

1. identify the architecture characteristics that matter for a system and the tactics that achieve them;
2. choose and combine architectural styles with explicit trade-offs;
3. define module and service boundaries from the domain and enforce them in code;
4. design interfaces, data handling and distributed workflows that survive failure and change;
5. build testability, security, performance and operability into the design;
6. keep the architecture visible, documented and evolvable as the system and its teams change.

**Reader promise.** *This book teaches how to give one system a structure that its team can
explain, test and change safely — and how to keep it that way.*

## 4. Scope

**In scope:**

- design principles, quality attribute tactics and fitness functions in the codebase;
- architectural styles, domain-centric architectures, modularity and patterns;
- strategic and tactical domain-driven design; data design inside one system;
- decomposition, API design, client and front-end architecture, messaging and distributed workflows;
- testable architecture, code quality, secure design, performance, observability and deployability by design;
- architecture as code, technical debt, evolution and socio-technical structure.

**Out of scope** (covered by the *Solutions Architecture Handbook* and cross-referenced, not repeated)

- architecture governance, review boards, frameworks such as TOGAF and ArchiMate;
- requirements elicitation and solution-level artifacts (HLD, ICD);
- cloud landing zones, networking, platform engineering and SRE operations;
- AI and machine learning architecture;
- product-specific configuration and language tutorials.

## 5. Editorial stance

- **Vendor- and language-neutral.** Products, frameworks and languages appear only as labelled examples.
- **Decision-oriented.** Every section closes with an example, a common pitfall and a decision trade-off.
- **No duplication with the sibling book.** Where a topic exists in both, this book treats it at design
  and code level and links to the matching Solutions Architecture chapter.
- **Evidence over assertion.** No invented sources, measurements or validation claims.

## 6. Structure and length

Six parts and 23 chapters, plus front matter, appendices and references. The full outline is in
[`outline.md`](outline.md).

| Part | Chapters | Question |
| --- | --- | --- |
| I — Foundations | 1–3 | What makes a structure good, and how is quality achieved? |
| II — Structuring a system | 4–7 | Which shapes can a system take, and how are boundaries kept? |
| III — Domain and data | 8–10 | How does the domain drive the model and its data? |
| IV — Distributed and client design | 11–15 | How do parts communicate across processes and with their clients? |
| V — Building quality in | 16–20 | How are testability, security, performance and deployability designed in? |
| VI — Evolution and practice | 21–23 | How does the architecture stay visible and changeable over time? |

Target: 6,500–9,000 words per chapter (about 7,500 on average), consistent with the *Solutions
Architecture Handbook* (mean about 8,600 words, range 4,800–13,100, measured 2026-12-07). Revised
after the pilot; length comes from additional units and fuller worked examples, not padding.

## 7. Reference scenario

The book reuses the online checkout of the *Solutions Architecture Handbook* (Order, Inventory,
Payments and Notification services; 500 order submissions per second at peak; acknowledgment within
2 seconds at p99; no double charge per `payment_attempt_id`). This book zooms into the **Order
service** and the **web storefront client** that calls it, so that examples in both books describe
the same system at different levels.

## 8. Sources

Sources come from the owner's reference library and are recorded per chapter in
[`outline.md`](outline.md). Only current editions are cited; superseded editions and duplicates are
excluded. Every source requires a rights check before any quotation or figure is reused.
