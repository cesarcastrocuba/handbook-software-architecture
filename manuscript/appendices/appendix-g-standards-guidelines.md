← [Appendix F — Templates for Software Architecture Artifacts](appendix-f-templates.md) · [Contents](../../README.md) · [Appendix H — Software Architecture Artifact Catalog](appendix-h-artifact-catalog.md) →

<a id="sec_app_g"></a>

# Appendix G — Standards, Guidelines and Good Practices

The chapters apply standards, specifications and widely adopted guidelines where they are useful. Each one is cited in the section that applies it. This appendix brings them together in one place, grouped by concern. For each entry it gives the body that maintains it, what it governs in the design and code of one system, and the section where the handbook applies it, in the column *Where covered*. It is a map of what the handbook uses, not a complete list of what exists.

**Using this appendix.** Use it to pick the reference a team should adopt for a concern, such as a description standard, an interface specification language or a security verification standard. Use it also to check that a design or a pull request follows the references the team has already adopted. Adopt only what serves a stated characteristic or obligation (<a href="../chapters/ch01-software-architecture-foundations.md#sec-architecture-characteristics">1.3</a>) and record the choice as a decision (<a href="../chapters/ch22-architecture-as-code.md#sec-decision-records">22.3</a>). A standard that nobody checks is decoration, so prefer references that can be verified in the build (<a href="../chapters/ch03-quality-attribute-tactics.md#sec-fitness-functions">3.7</a>, <a href="../chapters/ch17-code-quality.md#sec-static-analysis">17.4</a>).

**Versions.** Standards and guidelines publish new versions. The version shown is the one this edition was written against. Check the maintainer’s current version before relying on specific clauses, and record the version adopted in the decision record. Standards that apply across systems or at organization level, such as enterprise frameworks, assurance schemes and regulations, are covered in the *Solutions Architecture Handbook*, [Chapter 8](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch08-architecture-frameworks-methods-and-standards.md), and its security references in its [Appendix I](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/appendices/appendix-g-security-reference.md).

<a id="sec_g_1"></a>

## G.1 Architecture Description and Quality

<a id="tbl-g-1"></a>



Table G.1: Architecture description and quality references

| Standard or guideline | Maintainer | What it governs here | Where covered |
|:---|:---|:---|:---|
| <span data-source="iso-iec-ieee-42010">ISO/IEC/IEEE 42010:2022</span>, architecture description | ISO, IEC and IEEE | Stakeholders, concerns, viewpoints and views as the vocabulary of an architecture description | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_1_3">1.1.3</a>, <a href="../chapters/ch22-architecture-as-code.md#sec-diagrams-c4">22.2</a> |
| <span data-source="iso-iec-25010">ISO/IEC 25010:2023</span>, product quality model | ISO and IEC | Checklist of quality characteristics from which the system’s driving characteristics are chosen | <a href="../chapters/ch01-software-architecture-foundations.md#sec_1_3_1">1.3.1</a>, <a href="../chapters/ch03-quality-attribute-tactics.md#sec-scenarios-to-tactics">3.1</a> |
| <span data-source="starke-arc42-architecture-documentation">arc42</span> template | arc42 project (Starke and Hruschka) | Structure of a lightweight architecture description kept in the repository | <a href="../chapters/ch22-architecture-as-code.md#sec-arc42">22.5</a> |
| <span data-source="brown-c4-model-visualising">C4 model</span> | Simon Brown | Levels of abstraction for diagrams: context, containers, components and code | <a href="../chapters/ch22-architecture-as-code.md#sec-diagrams-c4">22.2</a> |
| Architecture decision records | Community practice originated by <span data-source="nygard-2011-documenting-architecture-decisions">Michael Nygard</span> | Format and life cycle of recorded decisions next to the code | <a href="../chapters/ch22-architecture-as-code.md#sec-decision-records">22.3</a>, <a href="appendix-f-templates.md#sec_app_f">Appendix F</a> |



The *Solutions Architecture Handbook* compares 42010, arc42 and C4 as description frameworks across systems in its Sections [8.2.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch08-architecture-frameworks-methods-and-standards.md#sec_8_2_2) to [8.2.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch08-architecture-frameworks-methods-and-standards.md#sec_8_2_4).

<a id="sec_g_2"></a>

## G.2 Design and Construction Guidelines

<a id="tbl-g-2"></a>



Table G.2: Design and construction guidelines

| Standard or guideline | Maintainer | What it governs here | Where covered |
|:---|:---|:---|:---|
| SOLID principles | <span data-source="martin-2002-agile-software-development">Robert C. Martin</span> and the object-oriented design literature | Class- and component-level dependency and responsibility rules | <a href="../chapters/ch02-design-principles.md#sec-solid">2.4</a> |
| Twelve-Factor App methodology | Originated at Heroku; community-maintained | Configuration, statelessness, disposability and parity of cloud-ready components | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_1_3">21.1.3</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec-configuration">21.2</a> |
| <span data-source="sei-cert-coding-standards">SEI CERT Coding Standards</span> | Software Engineering Institute, Carnegie Mellon University | Language-specific secure coding rules for review and static analysis | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_4">18.7.4</a> |
| Executable specifications in Gherkin (given–when–then) | Cucumber project and BDD community | Behaviour scenarios that serve as acceptance tests and specifications | <a href="../chapters/ch16-testable-architecture.md#sec-executable-specifications">16.6</a>, <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_1">25.4.1</a> |
| Delivery performance measures (deployment frequency, lead time, change failure rate, recovery time) | <span data-source="dora-research-program">DORA research programme</span> (Forsgren, Humble and Kim) | Measures used to judge the effect of architecture on delivery | <a href="../chapters/ch21-designing-for-deployment.md#sec_21_4_3">21.4.3</a>, <a href="../chapters/ch23-evolving-architecture.md#sec_23_1_5">23.1.5</a>, <a href="../chapters/ch24-socio-technical-architecture.md#sec_24_4_1">24.4.1</a> |
| Team types and interaction modes | <span data-source="skelton-2025-team-topologies-organizing">Team Topologies</span> (Skelton and Pais) | Aligning team boundaries and ownership with system boundaries | <a href="../chapters/ch24-socio-technical-architecture.md#sec-team-topologies">24.2</a> |



<a id="sec_g_3"></a>

## G.3 Interface and Data Contracts

<a id="tbl-g-3"></a>



Table G.3: Interface and data contract references

| Standard or guideline | Maintainer | What it governs here | Where covered |
|:---|:---|:---|:---|
| <span data-source="openapi-initiative-openapi-specification">OpenAPI Specification</span> | OpenAPI Initiative | Machine-readable description of HTTP APIs, used for contract-first design, generation and checks | <a href="../chapters/ch12-api-design.md#sec-api-specifications">12.5</a> |
| <span data-source="asyncapi-spec">AsyncAPI Specification</span> | AsyncAPI Initiative | Description of message-driven interfaces: channels, messages and their schemas | <a href="../chapters/ch12-api-design.md#sec_12_5_1">12.5.1</a> |
| <span data-source="arazzo-1-1">Arazzo</span> Specification 1.1 | OpenAPI Initiative | Description of sequences of API calls across OpenAPI and AsyncAPI descriptions | <a href="../chapters/ch12-api-design.md#sec_12_5_1">12.5.1</a> |
| <span data-source="rfc-9457">RFC 9457</span>, Problem Details for HTTP APIs | IETF | Standard error format for HTTP APIs | <a href="../chapters/ch12-api-design.md#sec_12_3_1">12.3.1</a> |
| <span data-source="json-schema-2020-json-schema-specification">JSON Schema</span>, <span data-source="avro-spec">Apache Avro</span> and <span data-source="google-protocol-buffers-documentation">Protocol Buffers</span> | JSON Schema project, Apache Software Foundation, Protocol Buffers project | Schema languages for events and messages, with compatibility rules for evolution | <a href="../chapters/ch14-messaging-events.md#sec-event-schemas">14.5</a> |



<a id="sec_g_4"></a>

## G.4 Security

<a id="tbl-g-4"></a>



Table G.4: Security references

| Standard or guideline | Maintainer | What it governs here | Where covered |
|:---|:---|:---|:---|
| <span data-source="owasp-2025-application-security-verification">Application Security Verification Standard</span> (ASVS) 5.0.0 | OWASP | Verifiable security requirements by level, traced to tests | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_1">18.7.1</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_7_2">18.7.2</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_7_3">18.7.3</a> |
| <span data-source="owasp-top-10-2025">OWASP Top 10</span> and <span data-source="owasp-api-security-top-10-2023">API Security Top 10</span> (2023) | OWASP | Awareness lists of frequent weaknesses, used as review and threat-modeling prompts | <a href="../chapters/ch12-api-design.md#sec_12_6_1">12.6.1</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_1_2">18.1.2</a>, <a href="../chapters/ch18-secure-software-design.md#sec_18_7_4">18.7.4</a> |
| Web Security Testing Guide (<span data-source="owasp-wstg-4-2">WSTG</span>) 4.2 | OWASP | Techniques for testing web applications, including authenticated dynamic scanning | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_3">18.7.3</a> |
| STRIDE threat categories | Microsoft, now common practice (<span data-source="shostack-2014-threat-modeling-designing">Shostack</span>) | Prompts for finding threats at component level | <a href="../chapters/ch18-secure-software-design.md#sec_18_1_2">18.1.2</a> |
| Common Vulnerability Scoring System (<span data-source="cvss-4-0">CVSS</span>) | FIRST | Severity rating of vulnerabilities for prioritization and disclosure to customers | <a href="../chapters/ch18-secure-software-design.md#sec_18_7_5">18.7.5</a> |
| Supply-chain Levels for Software Artifacts (<span data-source="slsa-spec">SLSA</span>) | OpenSSF | Integrity levels for the build and provenance of artifacts | <a href="../chapters/ch18-secure-software-design.md#sec_18_6_2">18.6.2</a> |
| Software bill of materials in a standard format | Industry formats such as <span data-source="spdx-2024-spdx-specification-3">SPDX</span> and <span data-source="ecma-424">CycloneDX</span> | Machine-readable inventory of components for vulnerability response | <a href="../chapters/ch18-secure-software-design.md#sec_18_6_3">18.6.3</a>, <a href="../chapters/ch21-designing-for-deployment.md#sec_21_3_1">21.3.1</a> |



Vulnerability management, security requirements and assurance across systems are covered in the *Solutions Architecture Handbook*, [Chapter 13](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md).

<a id="sec_g_5"></a>

## G.5 Client, Observability and Operations

<a id="tbl-g-5"></a>



Table G.5: Client, observability and operations references

| Standard or guideline | Maintainer | What it governs here | Where covered |
|:---|:---|:---|:---|
| <span data-source="w3c-2023-web-content-accessibility">Web Content Accessibility Guidelines</span> (WCAG) 2.2 | W3C | Accessibility requirements for web clients, checked in the build and in review | <a href="../chapters/ch13-front-end-architecture.md#sec_13_7_2">13.7.2</a> |
| <span data-source="eu-directive-2019-882">European Accessibility Act</span>, Directive (EU) 2019/882 | European Union | Accessibility of consumer services such as e-commerce and banking in the EU, from 28 June 2025 | <a href="../chapters/ch13-front-end-architecture.md#sec_13_7_2">13.7.2</a> |
| Core Web Vitals | Web performance community, published by Google | User-centric performance metrics and budgets for web clients | <a href="../chapters/ch13-front-end-architecture.md#sec_13_7_1">13.7.1</a> |
| <span data-source="opentelemetry-specification">OpenTelemetry</span> | OpenTelemetry project (Cloud Native Computing Foundation) | Vendor-neutral instrumentation API, data model and semantic conventions | <a href="../chapters/ch20-observability-operability.md#sec_20_1_4">20.1.4</a> |
| Service-level indicators, objectives and error budgets | Site reliability engineering practice (<span data-source="beyer-2016-site-reliability-engineering">Beyer et al.</span>) | Measuring a component against what its users experience | <a href="../chapters/ch20-observability-operability.md#sec-component-slos">20.3</a> |



Telemetry architecture and service-level management across systems are covered in the *Solutions Architecture Handbook*, [Section 14.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md#sec_14_1) and [Section 14.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md#sec_14_2).

<a id="sec_g_6"></a>

## G.6 AI-Enabled Components and AI-Assisted Development

<a id="tbl-g-6"></a>



Table G.6: AI-related references

| Standard or guideline | Maintainer | What it governs here | Where covered |
|:---|:---|:---|:---|
| Lists of weaknesses for applications built on language models | OWASP (<span data-source="ogsp-2026-owasp-top-10">Top 10 for LLM Applications</span>) | Review prompts for prompt injection, insecure output handling and excessive agency | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_2_3">25.2.3</a> |
| Spec-driven development flow (principles, specification, plan, tasks) | Open-source toolkits such as GitHub’s <span data-product="spec-kit">Spec Kit</span> | Method for delegating work to coding agents from reviewed specifications | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_4_1">25.4.1</a> |
| Agent instruction files (<span data-source="agentic-ai-foundation-agents-md">AGENTS.md</span>) in the repository | Community practice across coding assistants | Tool-neutral context and rules that assistants read before acting | <a href="../chapters/ch25-ai-in-software-architecture.md#sec_25_3_2">25.3.2</a> |



AI governance, model selection and AI security across systems are covered in the *Solutions Architecture Handbook*, [Chapter 19](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch19-ai-and-machine-learning-architecture.md).

---

← [Appendix F — Templates for Software Architecture Artifacts](appendix-f-templates.md) · [Contents](../../README.md) · [Appendix H — Software Architecture Artifact Catalog](appendix-h-artifact-catalog.md) →
