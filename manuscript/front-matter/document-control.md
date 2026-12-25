[Contents](../../README.md) · [Introduction](introduction.md) →

<a id="sec_document_control"></a>

# Document Control

<a id="tbl-0-1"></a>



Table 0.1: Document control

| Field | Value |
|:---|:---|
| Title | Software Architecture Handbook |
| Author | Franz César Castro Cuba |
| Approver and maintainer | Franz César Castro Cuba |
| Version | 1.9.0 |
| Status | Released |
| Date | December 2026 |
| Language | English |
| License | Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0) |
| Scope | The Software Architect Role, Chapters <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>–<a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">25</a>, Conclusions, Appendices <a href="../appendices/appendix-a-worked-cases.md#sec_app_a">A</a>–<a href="../appendices/appendix-j-answers-to-the-review-questions.md#sec_app_j">J</a> and References |
| Companion works | *Solutions Architecture Handbook*, which covers architecture across systems, and *Enterprise Architecture Handbook*, which gives the organization-wide context; both are cross-referenced rather than repeated |
| Review cycle | At least annually, and whenever a referenced standard or major source publishes a new edition |



<a id="B_sec_version_history_manuscr_812837511f"></a>

#### Version History

<a id="tbl-0-2"></a>



Table 0.2: Version history

| Version | Date | Summary of changes |
|:---|:---|:---|
| 1.0.1 | December 2026 | GitHub edition: each final release also publishes the book on the repository’s `read` branch, one Markdown file per chapter with its figures, readable on github.com (toolkit 0.23.0) |
| 1.0.2 | December 2026 | Contents of the GitHub edition as a bulleted list, since chapter titles carry their own numbers (toolkit 0.23.1) |
| 1.0.3 | December 2026 | Worked cases: each worked example developed as a case on the companion DocForge site ends with a link to it, <a href="../appendices/appendix-a-worked-cases.md#tbl-a-6">Table A.6</a> links each case, and the cover and header link the site; all generated from `xrefs.lock.json` (toolkit 0.31.0) |
| 1.0.4 | December 2026 | Reading site: the home page opens with the shared full-width hero of the library (title, subtitle, author, edition, licence, Start reading and the downloads) and one card per part of the book; the chapters and the content are unchanged (toolkit 0.36.0) |
| 1.0.5 | December 2026 | Security trilogy: each chapter’s Further Reading lists, section by section, the chapters of the *Security Architecture Handbook*, the *Secure Software Delivery Handbook* and the *Detection and Incident Response Handbook* that develop the topic, with links to them; the content is otherwise unchanged (toolkit 0.37.0) |
| 1.1.0 | December 2026 | Artificial intelligence across the book: fifteen sections in Chapters <a href="../chapters/ch03-quality-attribute-tactics.md#sec-quality-attribute-tactics">3</a>, <a href="../chapters/ch05-domain-centric-architectures.md#sec-domain-centric-architectures">5</a>, <a href="../chapters/ch07-design-patterns.md#sec-design-patterns">7</a>, <a href="../chapters/ch10-data-design.md#sec-data-design">10</a>, <a href="../chapters/ch11-decomposition.md#sec-decomposition">11</a>, <a href="../chapters/ch12-api-design.md#sec-api-design">12</a>, <a href="../chapters/ch15-distributed-workflows-resilience.md#sec-distributed-workflows">15</a>, <a href="../chapters/ch17-code-quality.md#sec-code-quality">17</a>, <a href="../chapters/ch18-secure-software-design.md#sec-secure-software-design">18</a>, <a href="../chapters/ch19-performance-concurrency.md#sec-performance-concurrency">19</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec-designing-for-deployment">21</a>, <a href="../chapters/ch22-architecture-as-code.md#sec-architecture-as-code">22</a>, <a href="../chapters/ch23-evolving-architecture.md#sec-evolving-architecture">23</a> and <a href="../chapters/ch24-socio-technical-architecture.md#sec-socio-technical">24</a> connect their topic to model-backed features and agents; <a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">Chapter 25</a> names the frameworks it applies (NIST AI RMF, ISO/IEC 42001, ISO/IEC 42005, the EU AI Act, the OWASP Top 10 for LLM Applications 2026 and for Agentic Applications, ETSI EN 304 223, NIST SP 800-218A and the Model Context Protocol), with Further Reading and References (toolkit 0.42.0) |
| 1.1.1 | December 2026 | <a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-worked-example">Section 25.6</a> links to its worked case, the order-support assistant, on the companion case site (toolkit 0.42.0) |
| 1.9.0 | December 2026 | On the web, Reference Cards listed right after the Overview in Study this book, with a box on the Overview, a link to each chapter’s card from the study pages, an index and a full-screen button under each card (toolkit 0.51.0) |
| 1.8.0 | December 2026 | Links to the AI trilogy: <a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">Chapter 25</a> opens with a paragraph on the three AI handbooks, and its Further Reading lists the sections of the *Enterprise AI Governance Handbook*, the *AI Systems Architecture Handbook* and the *AI Software Engineering Handbook* that develop its subject. |
| 1.7.0 | December 2026 | Reference cards gathered on one Reference Cards page at the end of the book (on the web, under Study this book), no longer inside the Introduction and each chapter, and without the boxes that repeated the chapter’s text (toolkit 0.50.0) |
| 1.6.0 | December 2026 | Learning inside the book: <a href="../appendices/appendix-j-answers-to-the-review-questions.md#sec_app_j">Appendix J</a>, Answers to the Review Questions (one short answer per review question, each restating the section it cites); a “Practice this chapter” box after each chapter’s Review Questions (with a QR code in the PDF, Word and EPUB editions); a “Study this book” section with an overview, practice by chapter (flashcards, quiz, mind map with its own control bar, guided tour and per-chapter downloads), reading paths by role, a final exam and the book’s flashcards as Anki and CSV downloads. No chapter text changes. |
| 1.5.0 | December 2026 | Reference cards redrawn: every card stands upright in every edition and is followed by its boxes as text (What it is, Key Takeaways and When to Use This Chapter; for the book card, the Objectives and where to start), and a box that does not fit moves whole to the next page; in Word the card is drawn with native shapes and text boxes laid out as in the PDF, so every word can be searched and edited; the book card prints at the full text width (toolkit 0.48.0) |
| 1.4.2 | December 2026 | Corrections of facts that disagreed between chapters: a confirmed order can be cancelled before shipment (<a href="../chapters/ch09-tactical-domain-modeling.md#sec-tactical-worked-example">9.7</a>); a count of sellable stock at placement and the reservation in the saga (<a href="../chapters/ch10-data-design.md#sec-transactions">10.3</a>, <a href="../chapters/ch10-data-design.md#sec-data-worked-example">10.8</a>, <a href="../appendices/appendix-a-worked-cases.md#sec_a_2">A.2</a>); the 202 response returns `ACCEPTED` (<a href="../chapters/ch12-api-design.md#sec-api-design">Chapter 12</a>, <a href="../appendices/appendix-a-worked-cases.md#sec_a_2">A.2</a>); one event name, `PaymentFailed`; the ordinary day, the provider’s limit and the recovery hour state their load (<a href="../chapters/ch01-software-architecture-foundations.md#sec-foundations-worked-example">1.6</a>, <a href="../chapters/ch03-quality-attribute-tactics.md#sec-tactics-worked-example">3.8</a>, <a href="../chapters/ch10-data-design.md#sec-data-worked-example">10.8</a>, <a href="../chapters/ch19-performance-concurrency.md#sec-performance-worked-example">19.6</a>, <a href="../appendices/appendix-a-worked-cases.md#sec_a_7">A.7</a>); one order-number scheme (<a href="../chapters/ch10-data-design.md#sec_10_1_4">10.1.4</a>, <a href="../chapters/ch10-data-design.md#sec-data-worked-example">10.8</a>) |
| 1.4.1 | December 2026 | Web reference cards sit on the page colour: the light card no longer draws a white background of its own; PDF and Word are unchanged (toolkit 0.46.0) |
| 1.4.0 | December 2026 | Reference cards: the Introduction opens the book with a card of its parts and chapters, and every chapter has a card after “When to Use This Chapter” (one of nine shapes chosen from what the chapter holds, such as its worked example, review checklist, options compared, main table, sections as steps, levels or the cycle of its Key Takeaway), each quoting the chapter word for word; in the PDF and Word editions each card has a page of its own (toolkit 0.45.0) |
| 1.3.0 | December 2026 | Comparison tables and current sources: 25 new comparison tables, one per chapter, such as the domain-centric structures (<a href="../chapters/ch05-domain-centric-architectures.md#sec-onion-clean-architecture">Section 5.3</a>), context-mapping patterns (<a href="../chapters/ch08-strategic-ddd.md#sec-context-mapping">Section 8.4</a>), migration patterns (<a href="../chapters/ch11-decomposition.md#sec-migration-patterns">Section 11.5</a>), API styles (<a href="../chapters/ch12-api-design.md#sec-api-styles">Section 12.1</a>), rendering models (<a href="../chapters/ch13-front-end-architecture.md#sec-rendering-models">Section 13.1</a>), orchestration and choreography (<a href="../chapters/ch15-distributed-workflows-resilience.md#sec-sagas">Section 15.2</a>), concurrency models (<a href="../chapters/ch19-performance-concurrency.md#sec-concurrency-models">Section 19.2</a>) and methods for AI-assisted work (<a href="../chapters/ch25-ai-in-software-architecture.md#sec-spec-driven-development">Section 25.4</a>); References grow from 146 to 154, and Further Reading and References add the second editions of *Building Event-Driven Microservices* (2025) and *Observability Engineering* (2026), *Architecture for Flow* (2025), *Frictionless* (2025), *Collaborative Software Design* (2024), *Patterns of Distributed Systems* (2023), the CloudEvents specification and the Cyber Resilience Act; every Further Reading list now starts after a blank line; toolkit 0.44.0: on a phone, the table of contents opens on the left |
| 1.2.0 | December 2026 | Chapter review: every chapter closes with Key Takeaways and three to five Review Questions, each naming the section that answers it, before Further Reading, which moves one number on; References grow from 121 to 146 entries with current editions (*Fundamentals of Software Architecture*, 2nd ed.; *Designing Data-Intensive Applications*, 2nd ed.; *Team Topologies*, 2nd ed.; *A Philosophy of Software Design*, 2nd ed.) and new works on coupling, API patterns, modernization, architecture metrics, the OWASP Top 10:2025 and the DORA 2025 report (standard profile 1.2.0, toolkit 0.43.0) |
| 1.0.0 | December 2026 | First edition: the content of 0.2.0-rc.4, approved by the author and maintainer after review of the pre-releases |
| 0.2.0-rc.4 | December 2026 | Pre-release for review: the Introduction presents the three companion handbooks, and 28 sections add references to the *Enterprise Architecture Handbook* for the enterprise context of a design choice |
| 0.2.0-rc.3 | December 2026 | Pre-release for review: architecture tests (<a href="../chapters/ch16-testable-architecture.md#sec_16_8_6">16.8.6</a>); new section on code and design metrics (<a href="../chapters/ch17-code-quality.md#sec-code-design-metrics">17.5</a>); mapping of an application-security clause to practices and evidence (<a href="../chapters/ch18-secure-software-design.md#sec_18_7_5">18.7.5</a>); comparison of branching strategies (<a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_6">21.4.6</a>); further methods for AI-assisted development (<a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_3">25.4.3</a>–<a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_6">25.4.6</a>); glossary moved to the last appendix (<a href="../appendices/appendix-i-glossary.md#sec_app_i">Appendix I</a>), with standards as <a href="../appendices/appendix-g-standards-guidelines.md#sec_app_g">Appendix G</a> and the artifact catalog as <a href="../appendices/appendix-h-artifact-catalog.md#sec_app_h">Appendix H</a> |
| 0.2.0-rc.2 | December 2026 | Pre-release for review: new <a href="../appendices/appendix-g-standards-guidelines.md#sec_app_g">Appendix G</a> on standards, guidelines and good practices; new <a href="../appendices/appendix-h-artifact-catalog.md#sec_app_h">Appendix H</a>, a catalog of software architecture artifacts with traceability and right-sizing; <a href="../appendices/appendix-f-templates.md#sec_app_f">Appendix F</a> extended with templates F.5–F.9; ISO/IEC 25010 in <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_3_1">1.3.1</a>; corrected chapter numbers in the stages table of the Conclusions |
| 0.2.0-rc.1 | December 2026 | Restructure to 25 chapters, published as a pre-release for review: performance testing and the complete test portfolio in <a href="../chapters/ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a> (<a href="../chapters/ch16-testable-architecture.md#sec-performance-testing">16.7</a>, <a href="../chapters/ch16-testable-architecture.md#sec-test-portfolio">16.8</a>); <a href="../chapters/ch19-performance-concurrency.md#sec-performance-concurrency">Chapter 19</a> refocused on performance and concurrency; new <a href="../chapters/ch20-observability-operability.md#sec-observability-operability">Chapter 20</a> on observability and operability; environments and promotion (<a href="../chapters/ch21-designing-for-deployment.md#sec_21_2_6">21.2.6</a>); new <a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">Chapter 25</a> on AI in software architecture, including spec-driven development; internal cross-references and references to the *Solutions Architecture Handbook* published as links |
| 0.1.0-rc.1 | December 2026 | First complete draft, published as a pre-release for review: front matter, Chapters <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>–<a href="../chapters/ch24-socio-technical-architecture.md#sec-socio-technical">24</a> in six parts, Conclusions, Appendices <a href="../appendices/appendix-a-worked-cases.md#sec_app_a">A</a>–<a href="../appendices/appendix-f-templates.md#sec_app_f">F</a>, the glossary (now <a href="../appendices/appendix-i-glossary.md#sec_app_i">Appendix I</a>) and References, written to the standard handbook profile with the checkout reference scenario shared with the *Solutions Architecture Handbook* |



Section and chapter numbers in this history follow the current numbering, so each reference leads to the content it describes.

<a id="B_sec_maintenance_and_contrib_3ec98f394d"></a>

#### Maintenance and Contributions

The handbook follows a single-maintainer model: the maintainer is the author and final approver of all changes. Substantive changes, including the maintainer’s own, also require an independent review record before approval; the reviewer must not be the author.

- **Minor corrections** — typographical errors, broken references, formatting — are integrated directly.
- **Substantive changes**, including the maintainer’s own, are published as proposals open for comments and independently reviewed before approval.
- **Contributions** from other architects and engineers are welcome as proposals with a short rationale and supporting sources. Contributions are accepted under the same CC BY-SA 4.0 license.

Each release is recorded in the version history. A minor version adds or corrects content without changing the structure; a major version changes the structure or the reference scenario. Statements that depend on an external standard name that standard and its version, so that they can be rechecked when the standard changes.

<a id="B_sec_license_and_usage_notic_7443dd232c"></a>

#### License and Usage Notice

© 2026 Franz César Castro Cuba. This work is licensed under the Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0): it may be shared and adapted, including commercially, provided that appropriate credit is given and adaptations are distributed under the same license. License text: creativecommons.org/licenses/by-sa/4.0. Code samples and build scripts in the repository are licensed under the MIT License.

This handbook is a professional reference, not legal, regulatory or contractual advice. Numeric targets and examples are illustrative. Standards, frameworks, languages and product names cited are the property of their respective owners and appear only as labelled examples.

---

[Contents](../../README.md) · [Introduction](introduction.md) →
