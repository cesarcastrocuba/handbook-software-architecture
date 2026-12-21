# Outline — *Software Architecture Handbook*

| Field | Value |
| --- | --- |
| Status | **Approved** — Gate 2, 2026-12-07 |
| Approval evidence | Owner merge of [PR #1](https://github.com/cesarcastrocuba/handbook-software-architecture/pull/1) |
| Version | 0.1 |
| Date | 2026-12-07 |
| Depends on | [Editorial brief](brief.md) approval (Gate 1) |
| Profile | `standard` `1.2.0` (chapter review, `HF-DEC-015`; `1.1.0` until the 2026-12-21 pilot) |
| Pilot | Section 5.2 Hexagonal Architecture (Ports and Adapters), in `manuscript/chapters/ch05-domain-centric-architectures.qmd` — **approved, Gate 3, 2026-12-07** (merge of PR #2) |

Every chapter opens with *When to Use This Chapter* and *Key Takeaway* and ends with a *Worked
Example* (with its *Review Checklist*), a *Chapter Review* (*Key Takeaways* and *Review Questions*,
profile `1.2.0`) and *Further Reading*; those elements are not repeated below.
"SA" refers to the *Solutions Architecture Handbook*; a ⚠ marks a topic with a counterpart there,
treated here at design and code level with a cross-reference.

The toolkit groups the reading order into front matter, chapters, appendices and references; the
six parts below are an editorial grouping, presented in the introduction.

## Front matter

- **Document Control**
- **Introduction** — Purpose · Scope · Software, Solutions and Enterprise Architecture · Audience and
  Prerequisites · How to Use This Handbook · Conventions · Reference Scenario
- **The Software Architect Role** — Architect, Tech Lead and Developer · Architecture in the Team's
  Daily Work · Working with Solutions Architects · Mentoring and Design Facilitation · Competencies
  and Anti-Patterns

## Part I — Foundations

### Chapter 1 — Software Architecture Foundations

1.1 Architecture, Design and Code: Structures and Views · 1.2 Architectural Significance and the
Cost of Change · 1.3 Architecture Characteristics: Identify, Define, Measure ⚠ SA 1 · 1.4 Trade-off
Analysis · 1.5 Architecture in Iterative Delivery: Just Enough Up-Front Design

*Sources:* Software Architecture in Practice 4e; Fundamentals of Software Architecture; Head First
Software Architecture.

### Chapter 2 — Design Principles

2.1 Managing Complexity: Essential and Accidental · 2.2 Cohesion, Coupling and Connascence · 2.3
Abstraction, Encapsulation and Information Hiding · 2.4 Class-Level Principles (SOLID) · 2.5
Component Principles · 2.6 Dependency Management and Inversion of Control

*Sources:* Clean Architecture; Agile Software Development: Principles, Patterns, and Practices;
Code That Fits in Your Head; Dependency Injection: Principles, Practices, and Patterns.

### Chapter 3 — Quality Attribute Tactics

3.1 From Quality Scenarios to Tactics ⚠ SA 1.3 · 3.2 Modifiability and Testability · 3.3
Performance and Scalability · 3.4 Availability and Fault Tolerance · 3.5 Security · 3.6
Deployability and Operability · 3.7 Fitness Functions in the Codebase ⚠ SA 4.7

*Sources:* Software Architecture in Practice 4e; Software Architecture: The Hard Parts.

## Part II — Structuring a system

### Chapter 4 — Architectural Styles ⚠ SA 11.1

4.1 Style Taxonomy: Partitioning and Deployment Topology · 4.2 Layered · 4.3 Pipeline and
Microkernel · 4.4 Modular Monolith and Service-Based · 4.5 Event-Driven and Space-Based · 4.6
Microservices and Serverless · 4.7 Selecting and Combining Styles

*Sources:* Fundamentals of Software Architecture; Architectural Metapatterns; POSA vol. 1.

### Chapter 5 — Domain-Centric Architectures

5.1 The Dependency Rule · 5.2 Hexagonal Architecture (Ports and Adapters) · 5.3 Onion and Clean
Architecture · 5.4 Vertical Slice Architecture · 5.5 Functional Core, Imperative Shell · 5.6 Mapping
the Architecture to the Code Structure

*Sources:* Hexagonal Architecture Explained; Get Your Hands Dirty on Clean Architecture 2e; Clean
Architecture.

### Chapter 6 — Modularity

6.1 Modules and Boundaries · 6.2 Designing Module Interfaces · 6.3 Enforcing Boundaries · 6.4
Communication and Data between Modules · 6.5 Granularity: Disintegrators and Integrators

*Sources:* Software Architecture: The Hard Parts; Fundamentals of Software Architecture.

### Chapter 7 — Design Patterns in Architectural Context

7.1 Patterns, Pattern Languages and Anti-Patterns · 7.2 Object Design Patterns · 7.3 Domain Logic
Patterns · 7.4 Data Source Patterns · 7.5 Distribution Patterns · 7.6 Concurrency and
Event-Handling Patterns

*Sources:* Design Patterns (GoF); Patterns of Enterprise Application Architecture; POSA vols. 1, 2 and 4.

## Part III — Domain and data

### Chapter 8 — Strategic Domain-Driven Design

8.1 Problem Space: Subdomains and the Core Domain · 8.2 Ubiquitous Language · 8.3 Bounded Contexts ·
8.4 Context Mapping · 8.5 Collaborative Modeling · 8.6 From Bounded Contexts to Architecture

*Sources:* Learning Domain-Driven Design; Domain-Driven Design (Evans).

### Chapter 9 — Tactical Domain Modeling

9.1 Choosing a Business Logic Pattern · 9.2 Entities and Value Objects · 9.3 Aggregates and
Invariants · 9.4 Domain Services, Factories and Repositories · 9.5 Domain Events · 9.6
Anti-Corruption Layers and Legacy Models

*Sources:* Learning Domain-Driven Design; Implementing Domain-Driven Design; Domain-Driven Design (Evans).

### Chapter 10 — Data Design Inside the System ⚠ SA 9

10.1 Choosing Data Models and Storage Engines · 10.2 Persistence and Object-Relational Mapping ·
10.3 Transactions, Isolation and Consistency · 10.4 CQRS and Read Models · 10.5 Event Sourcing ·
10.6 Caching · 10.7 Schema Evolution and Data Migration

*Sources:* Designing Data-Intensive Applications; Patterns of Enterprise Application Architecture.

## Part IV — Distributed and client design

### Chapter 11 — Decomposition and Service Granularity ⚠ SA 11.1, 18.1

11.1 When (Not) to Distribute · 11.2 Decomposition Strategies · 11.3 Service Granularity Drivers ·
11.4 Decomposing Data · 11.5 Incremental Migration Patterns · 11.6 Distributed-System Anti-Patterns

*Sources:* Building Microservices 2e; Monolith to Microservices; Software Architecture: The Hard Parts.

### Chapter 12 — API and Interface Design ⚠ SA 10.2

12.1 API Styles: Resource, RPC, Query and Asynchronous · 12.2 Resource and Operation Modeling · 12.3
Errors, Pagination and Idempotency · 12.4 Evolution and Versioning · 12.5 Specifications and
Developer Experience · 12.6 API Security Design

*Sources:* The Design of Web APIs 2e; API Security in Action.

### Chapter 13 — Client and Front-End Architecture ⚠ SA 11.6

13.1 Rendering Models: Server, Client, Static and Hybrid · 13.2 Client State Management and Data
Fetching · 13.3 Backend for Frontend and API Composition · 13.4 Component Architecture and Design
Systems · 13.5 Micro-Frontends · 13.6 Offline, Mobile and Cross-Platform Clients · 13.7 Front-End
Performance and Accessibility

*Sources:* Building Micro-Frontends; High Performance Browser Networking; Designing Interfaces 2e
(complementary). Gap: no current general front-end architecture book in the library.

### Chapter 14 — Messaging and Event-Driven Design ⚠ SA 10

14.1 Messages, Commands and Events · 14.2 Messaging Patterns · 14.3 Event Notification, State
Transfer and Sourcing · 14.4 Event Streams and Stream Processing · 14.5 Event Schemas and Evolution ·
14.6 Delivery Semantics, Ordering and Idempotent Consumers

*Sources:* Building Event-Driven Microservices; Enterprise Integration Patterns.

### Chapter 15 — Distributed Workflows and Resilience ⚠ SA 10.3, 10.4

15.1 Fallacies and Failure Modes · 15.2 Sagas: Orchestration and Choreography · 15.3 Transactional
Outbox and Inbox · 15.4 Timeouts, Retries and Circuit Breakers · 15.5 Bulkheads, Backpressure and
Load Shedding · 15.6 Sidecar, Ambassador and Leader Election

*Sources:* Microservices Patterns; Designing Distributed Systems.

## Part V — Building quality in

### Chapter 16 — Testable Architecture ⚠ SA 16

16.1 Designing for Testability: Seams and Boundaries · 16.2 Unit Testing Principles · 16.3
Test-Driven and Outside-In Development · 16.4 Integration and Component Tests · 16.5
Consumer-Driven Contract Testing · 16.6 Executable Specifications (BDD)

*Sources:* Unit Testing: Principles, Practices, and Patterns; Growing Object-Oriented Software, Guided by Tests.

### Chapter 17 — Code Quality and Craftsmanship

17.1 Readable Code at Scale · 17.2 Refactoring · 17.3 Code Review as Architecture Practice · 17.4
Static Analysis and Quality Gates · 17.5 Professional Practice

*Sources:* Refactoring; Clean Code; The Pragmatic Programmer (20th anniversary edition).

### Chapter 18 — Secure Software Design ⚠ SA 13

18.1 Threat Modeling at Component Level · 18.2 Secure Design Principles in Code · 18.3 Input
Handling and Injection Defenses · 18.4 Authentication and Authorization in the Application · 18.5
Secrets, Cryptography and Data Protection in Code · 18.6 Dependencies and Software Supply Chain ·
18.7 Verification Standards

*Sources:* Secure by Design; Threat Modeling: A Practical Guide for Development Teams; OWASP ASVS 5.0.0.

### Chapter 19 — Performance, Concurrency and Observability by Design ⚠ SA 14

19.1 Latency, Throughput and Contention · 19.2 Concurrency Models · 19.3 Resource Management
Patterns · 19.4 Instrumentation: Logs, Metrics and Traces · 19.5 Health, Diagnostics and Operability
Hooks · 19.6 Performance Testing

*Sources:* Observability Engineering; Mastering OpenTelemetry and Observability.

### Chapter 20 — Designing for Deployment ⚠ SA 15

20.1 Cloud-Native Application Principles · 20.2 Configuration and Environment Parity · 20.3
Packaging and Containers · 20.4 Trunk-Based Development and Continuous Delivery · 20.5 Feature Flags
and Progressive Delivery

*Sources:* Continuous Delivery; Cloud Native Patterns.

## Part VI — Evolution and practice

### Chapter 21 — Architecture as Code and Living Documentation ⚠ SA 5

21.1 Documentation Close to the Code · 21.2 Diagrams as Code and the C4 Model · 21.3 Decision
Records in the Repository · 21.4 Generated and Tested Documentation · 21.5 Lightweight Templates (arc42)

*Sources:* Living Documentation; Software Architecture for Developers v2.

### Chapter 22 — Evolving Architecture and Technical Debt ⚠ SA 18

22.1 Evolutionary Architecture · 22.2 Technical Debt: Identify, Classify, Prioritize · 22.3 Working
with Legacy Code · 22.4 Refactoring at Scale · 22.5 Large-Scale Change and Deprecation

*Sources:* Working Effectively with Legacy Code; Refactoring at Scale.

### Chapter 23 — Socio-Technical Architecture ⚠ SA 4.10

23.1 Conway's Law and the Inverse Conway Maneuver · 23.2 Team Topologies and Cognitive Load · 23.3
Code Ownership and Repository Strategy · 23.4 Delivery Performance and Architecture · 23.5
Facilitating Architecture Decisions in Teams

*Sources:* Team Topologies; Accelerate.

## Back matter and appendices

- Conclusions
- Appendix A — Worked Cases on the Reference Scenario
- Appendix B — Design and Architecture Pattern Catalog
- Appendix C — Code and Architecture Smell Catalog
- Appendix D — Quality Attribute Tactics Catalog
- Appendix E — Software Design Review Checklist
- Appendix F — Templates: Component Design, Module Contract, API Specification, ADR
- Appendix G — Glossary of Terms and Acronyms
- References

## Source gaps

Recommended acquisitions before the affected chapters are written: Fundamentals of Software
Architecture 2nd ed. (2025) and Designing Data-Intensive Applications 2nd ed. (2026), which supersede
the library's editions; Building Evolutionary Architectures 2nd ed.; Release It! 2nd ed.; A
Philosophy of Software Design; and a current front-end architecture reference for Chapter 13.
