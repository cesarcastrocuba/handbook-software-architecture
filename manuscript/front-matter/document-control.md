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
| Version | 1.0.5 |
| Status | Released |
| Date | December 2026 |
| Language | English |
| License | Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0) |
| Scope | The Software Architect Role, Chapters <a href="../chapters/ch01-software-architecture-foundations.md#sec-software-architecture-foundations">1</a>–<a href="../chapters/ch25-ai-in-software-architecture.md#sec-ai-software-architecture">25</a>, Conclusions, Appendices <a href="../appendices/appendix-a-worked-cases.md#sec_app_a">A</a>–<a href="../appendices/appendix-i-glossary.md#sec_app_i">I</a> and References |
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
