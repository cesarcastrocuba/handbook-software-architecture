← [17. Code Quality and Craftsmanship](ch17-code-quality.md) · [Contents](../../README.md) · [19. Performance and Concurrency by Design](ch19-performance-concurrency.md) →

<a id="sec-secure-software-design"></a>

# 18. Secure Software Design

Most security failures in applications are not failures of cryptography or infrastructure. They are design and coding defects: a missing authorization check, untrusted input passed to an interpreter, a secret committed to a repository, a dependency with a known vulnerability. Security therefore belongs in the same design and review practices as every other quality attribute, applied at the level of components and code. This chapter covers threat modeling at component level, secure design principles in code, input handling and injection defenses, authentication and authorization inside the application, secrets, cryptography and data protection, dependencies and the software supply chain, and verification standards. <a href="ch03-quality-attribute-tactics.md#sec-security-tactics">Section 3.5</a> introduced security tactics and <a href="ch12-api-design.md#sec-api-security">Section 12.6</a> covered API security; the *Solutions Architecture Handbook* covers security architecture across systems, including identity, trust boundaries, vulnerability management and privacy engineering, in its [Chapter 13](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md). This chapter covers how a team designs and builds one system so that it is secure by construction.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A new component, feature or integration changes what data the system handles or who can reach it.
> - Security findings keep recurring in the same categories, release after release.
> - The team needs to decide where authentication and authorization are enforced in the code.
> - An audit, customer or regulator asks for evidence against a verification standard.

> [!TIP]
>
> ### Key Takeaway
>
> Make security a property of the design, not a layer added later. Model threats for each significant change, express domain constraints as types that cannot hold invalid values, treat all input as untrusted and keep it away from interpreters, enforce authorization close to the domain on every request, keep secrets out of code, rely on vetted cryptography, manage dependencies as part of the attack surface, and verify against a recognized standard.

<a id="sec-threat-modeling"></a>

## 18.1 Threat Modeling at Component Level

Threat modeling asks what can go wrong with a design before it is built. At component level, it is a short, regular activity of the team that owns the code, not a one-off review by a separate group. <a href="#fig-18-1">Figure 18.1</a> shows a lightweight threat-modeling loop.



<a id="fig-18-1"></a>

![A lightweight threat-modeling loop for a development team](../../assets/diagrams/rendered/ch18-threat-modeling.png)

*Figure 18.1: A lightweight threat-modeling loop for a development team*



Component threat models feed a wider risk picture. A threat that the team accepts locally may still need to be recorded as an enterprise risk, with an owner who can accept it. The *Enterprise Architecture Handbook* relates enterprise risk management to architecture in [Section 15.2](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch15-enterprise-security-architecture-and-risk.md#sec-enterprise-risk-management).

<a id="sec_18_1_1"></a>

### 18.1.1 What Threat Modeling Answers

**Definition.** Threat modeling is a structured analysis of a system’s design to identify what can go wrong from a security point of view and what to do about it (Tarandach and Coles).

**Purpose.** It finds design flaws early, when they are cheapest to fix, and turns vague worry about security into a prioritized list of concrete threats and mitigations.

**What it includes.** Four questions: what are we working on, what can go wrong, what are we going to do about it, and did we do a good enough job; a model of the system, usually a data-flow diagram with processes, data stores, external entities, data flows and trust boundaries; identification of assets worth protecting, such as personal data, payment tokens and administrative functions; and a record of threats, decisions and owners kept with the code.

**Why it is needed.** Many vulnerabilities cannot be found by scanning code because they are absences: a check that was never designed, a trust boundary nobody noticed. Only reasoning about the design finds them.

<a id="sec_18_1_2"></a>

### 18.1.2 Finding Threats

**Definition.** Threat identification is the systematic search for ways in which each element of the model could be attacked or misused.

**Purpose.** A systematic method ensures that common categories of threat are considered, not only those that come to mind.

**What it includes.** Categorizations such as STRIDE, which prompts for spoofing, tampering, repudiation, information disclosure, denial of service and elevation of privilege at each element and flow; attack trees for high-value goals; abuse cases, which describe how a malicious or careless user could misuse a feature; attention to trust boundaries, where data or control passes between parties with different levels of trust; and catalogues such as the <span data-source="owasp-top-10-2025">OWASP Top 10</span> lists as reminders of frequent weaknesses (<a href="ch12-api-design.md#sec-api-security">Section 12.6</a>). The *Solutions Architecture Handbook* covers methods and security requirements at system level in [Section 13.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_1).

Components that call a language model add threats that general categories do not prompt for: instructions hidden in content the model reads, such as an order note or a retrieved article (indirect prompt injection); disclosure of other users’ data or of the component’s own instructions; excessive agency, where a tool lets a manipulated model do more than the user could; and model output used unchecked as code, a query or HTML. The <span data-source="ogsp-2026-owasp-top-10">OWASP Top 10 for LLM Applications</span>, in its 2026 edition, and the <span data-source="ogsp-2025-owasp-top-10">OWASP Top 10 for Agentic Applications</span> (2026), which adds risks such as agent goal hijack, tool misuse and memory and context poisoning, are the catalogues to walk through for such features; <span data-source="mitre-atlas-adversarial-threat">MITRE ATLAS</span> records attack techniques observed against AI systems. <a href="ch25-ai-in-software-architecture.md#sec_25_2_3">Section 25.2.3</a> places the defences in the deterministic code around the model.

**Why it is needed.** Unstructured discussions find the threats people already know about. A method prompts the questions nobody thought to ask, such as what happens if a message on an internal topic is forged.

<a id="sec_18_1_3"></a>

### 18.1.3 Making Threat Modeling Continuous

**Definition.** Continuous threat modeling is the practice of updating the threat model incrementally as part of design and development, rather than producing it once for a release (Tarandach and Coles).

**Purpose.** It keeps the model current as the system changes, at a cost a team can sustain.

**What it includes.** Triggers for a threat-modeling conversation, such as a new data flow, a new external dependency, a change of trust boundary or handling of a new kind of sensitive data; short sessions within design discussions or refinement; threat models stored as text and diagrams in the repository next to the code (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>); threats tracked as work items or as tests; and periodic review of the whole model for drift.

**Why it is needed.** Large, infrequent threat models are out of date by the time they are approved, and teams treat them as a compliance exercise. Small, frequent updates keep the analysis connected to real changes.

**Example.** When the checkout added saved payment methods, the Payment team spent ninety minutes on a data-flow diagram of the change. STRIDE prompts produced eleven threats, including a customer retrieving another customer’s saved card by changing an identifier, and replay of a tokenization callback from the provider. Mitigations became acceptance criteria: ownership checks on every saved-card operation and signed, time-limited callbacks verified on receipt. The model is stored in the Payment repository and updated whenever a flow changes.

<a id="sec_18_1_4"></a>

### 18.1.4 Abuse Cases and Security Requirements in the Backlog

**Definition.** An abuse case describes how an actor could misuse a feature to cause harm — the security counterpart of a user story. Security requirements in the backlog are the acceptance criteria and tasks derived from abuse cases and threat models, planned and tested like any other requirement.

**Purpose.** Threat models are only useful if their findings reach the work that developers actually do. Expressing threats as abuse cases and acceptance criteria puts security into refinement, estimation and testing, instead of leaving it in a separate document reviewed once.

**What it includes.** For each feature that changes a trust boundary or handles sensitive data, one or more abuse cases written from the attacker’s point of view — “as a logged-in customer, I change the identifier in the request to read another customer’s saved cards”. Acceptance criteria that state the expected defence and how it is tested — “the request returns not found, the attempt is logged, and an automated test covers it”. Non-functional security requirements drawn from a verification standard at the chosen level, attached to the stories they affect rather than listed separately (<a href="#sec_18_7_2">Section 18.7.2</a>). A definition of done that includes the security tests and an update of the threat model where the design changed. And a review of abuse cases with someone who did not design the feature, because designers tend to imagine only the misuse their design already prevents.

**Why it is needed.** Security work that is not in the backlog competes with features informally and usually loses. Features are then accepted on their functional criteria alone, and the defences that the threat model called for are added late, if at all. Abuse cases make the security behaviour part of what “done” means.

**Example.** The saved-payment-methods feature had four abuse cases: reading another customer’s methods by identifier, replaying a removed method’s token, enumerating customers through error messages and triggering mass provider calls to incur fees. Each became acceptance criteria with tests; the second led to a design change in which removed tokens are deleted at the provider, not only locally.

> [!WARNING]
>
> ### Common Pitfall
>
> Threat modeling as a gate at the end. A security team reviews the design a week before release, finds a structural flaw, and the release either slips or ships with an accepted risk nobody likes. Model threats during design, with the team that will build the change.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how threat modeling is organized.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Lightweight, by the team, per significant change | Default for most product teams | Continuous and owned; depends on team skills and coaching |
> | Facilitated by security specialists | High-risk systems or new teams | Deeper analysis; specialist capacity becomes a constraint |
> | Periodic whole-system review | Regulated systems or major redesigns | Broad coverage; quickly out of date without continuous updates |

<a id="sec-secure-design-principles"></a>

## 18.2 Secure Design Principles in Code

Many vulnerabilities disappear when the domain model is designed so that invalid or dangerous states cannot be represented. Secure design principles apply the ideas of earlier chapters, such as value objects and invariants, with security in mind. <a href="#fig-18-2">Figure 18.2</a> shows how they protect a domain core.



<a id="fig-18-2"></a>

![Secure design principles protecting a domain core](../../assets/diagrams/rendered/ch18-principles.png)

*Figure 18.2: Secure design principles protecting a domain core*



<a id="sec_18_2_1"></a>

### 18.2.1 Secure by Design

**Definition.** Secure by design is an approach in which security emerges from good design decisions, especially in the domain model, rather than from security features added separately (Johnsson, Deogun and Sawano).

**Purpose.** It lets developers who are not security specialists produce secure software by focusing on design quality they already value.

**What it includes.** Domain primitives: value objects that validate their invariants on construction, such as a `Quantity` that is always between 1 and 99 or an `EmailAddress` that is always well formed (<a href="ch09-tactical-domain-modeling.md#sec-entities-value-objects">Section 9.2</a>); entities that protect their invariants and expose no setters for state that must change only through business operations; read-once objects for sensitive values such as passwords, which can be consumed only once and are excluded from logs; immutability where possible; and a deliberate design of what each component exposes.

**Why it is needed.** Validation scattered across controllers is easy to forget in one path. When the type itself cannot hold an invalid value, every path that uses the type is protected, including paths added later.

<a id="sec_18_2_2"></a>

### 18.2.2 Least Privilege, Defense in Depth and Fail Securely

**Definition.** Least privilege grants each component and user only the permissions needed for their task. Defense in depth layers independent controls so that the failure of one does not expose the system. Failing securely means that errors leave the system in a safe state.

**Purpose.** These classic principles limit the damage when, not if, a control fails or a component is compromised.

**What it includes.** Database accounts per component with only the statements and tables it needs; separate credentials for read and write paths where useful; short-lived, narrowly scoped tokens for calls between components; validation both at the boundary and in the domain; authorization checks that default to deny; exceptions that roll back state and return generic errors to callers; and avoidance of fallbacks that grant access when an authorization service is unavailable (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>).

**Why it is needed.** Single controls fail: a gateway rule is misconfigured, a library has a defect, a developer forgets a check. Layered, minimal and fail-safe designs turn such failures into incidents rather than breaches.

<a id="sec_18_2_3"></a>

### 18.2.3 Attack Surface and Secure Defaults

**Definition.** The attack surface is the set of points where an attacker can try to enter data into or extract data from a system. Secure defaults are configurations that are safe without further action.

**Purpose.** Reducing the attack surface and making defaults safe removes opportunities for attack before any specific defense is needed.

**What it includes.** An inventory of endpoints, message handlers, file uploads, administrative interfaces and debug features; removal of unused endpoints, features and dependencies; administrative functions separated from public ones; frameworks configured with safe defaults, such as output encoding, strict transport security and restrictive cross-origin policies (<a href="ch13-front-end-architecture.md#sec-front-end-architecture">Chapter 13</a>); feature flags and debug modes that are off in production by default; and reviews that treat every new entry point as a design decision.

**Why it is needed.** Every endpoint, parameter and dependency is something that must be secured and kept secure. Code that does not exist cannot be exploited, and defaults that are safe protect teams who never read the documentation.

**Example.** The Order service uses domain primitives for quantities, prices, currency codes, order identifiers and customer references; a request with a quantity of minus three fails when the `Quantity` is constructed, before reaching any business logic. The service’s database account can read and write only Ordering’s schema and cannot alter it; migrations run under a separate account at deployment. A debug endpoint that dumped order state was removed after an attack-surface review.

> [!WARNING]
>
> ### Common Pitfall
>
> Strings everywhere. Identifiers, amounts and email addresses are passed as plain strings and numbers, validated in some controllers and not others. A new message handler skips validation and becomes the way in. Model domain values as types that validate themselves.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where validation of domain values lives.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Domain primitives validating on construction | Core domain values used across paths | Validation cannot be bypassed; more types to design |
> | Boundary validation only | Simple components with one entry point | Simple; every new entry point must repeat it |
> | Both boundary and domain | Sensitive domains and many entry points | Defense in depth; some duplicated rules |

<a id="sec-input-handling"></a>

## 18.3 Input Handling and Injection Defenses

Injection remains one of the most damaging classes of vulnerability: untrusted data is interpreted as code or commands by a database, a shell, a browser or a parser. <a href="#fig-18-3">Figure 18.3</a> shows the stages through which input passes and where each defense applies.



<a id="fig-18-3"></a>

![Input handling stages and injection defenses](../../assets/diagrams/rendered/ch18-input.png)

*Figure 18.3: Input handling stages and injection defenses*



<a id="sec_18_3_1"></a>

### 18.3.1 Validation of Untrusted Input

**Definition.** Input validation checks that data received from outside a trust boundary conforms to what the application expects before it is used.

**Purpose.** It rejects malformed and malicious data early, and reduces the variety of input that later stages must handle safely.

**What it includes.** Treating all data from users, other components, files, messages and third parties as untrusted; a validation order of origin, size, lexical content, syntax and semantics, rejecting cheap checks first (Johnsson, Deogun and Sawano); allow-lists of acceptable values and formats rather than deny-lists of dangerous ones; limits on lengths, counts and nesting to prevent resource exhaustion; canonicalization before validation, so that encoded variants cannot bypass checks; and validation of business rules, such as whether a referenced order belongs to the caller, as part of authorization (<a href="#sec-authn-authz">Section 18.4</a>).

**Why it is needed.** Validation does not prevent injection by itself, since valid input may still contain characters that are dangerous to an interpreter, but it removes many attacks and denial-of-service vectors cheaply and makes the remaining defenses simpler.

<a id="sec_18_3_2"></a>

### 18.3.2 Parameterization and Output Encoding

**Definition.** Parameterization passes data to an interpreter separately from code, so that it is never parsed as code. Output encoding transforms data for the context in which it is rendered, so that it is displayed rather than executed.

**Purpose.** These are the primary defenses against injection, because they address the root cause: mixing data and code in one string.

**What it includes.** Parameterized queries or safe query builders for databases, never string concatenation; object-relational mappers used without raw query fragments built from input (<a href="ch10-data-design.md#sec-persistence-orm">Section 10.2</a>); avoidance of shell execution with user input, or argument arrays without a shell when unavoidable; context-aware output encoding for HTML, attributes, JavaScript and URLs, provided by templating frameworks by default; safe parsers configured to reject external entities and dangerous features; and avoidance of dynamic code evaluation and unsafe deserialization of untrusted data.

**Why it is needed.** Injection flaws allow attackers to read or change any data the component can reach, or to run code in users’ browsers. Parameterization and encoding remove whole classes of them, provided they are used consistently.

<a id="sec_18_3_3"></a>

### 18.3.3 Files, Uploads and Server-Side Requests

**Definition.** File and request handling covers features that accept files or that make outbound requests to addresses influenced by users.

**Purpose.** It controls two frequent paths of attack: malicious files and server-side request forgery, where an attacker makes the server call internal resources.

**What it includes.** Limits on file size and type, verified by content rather than by name; storage of uploads outside the application’s executable paths, under generated names; scanning of uploads where the risk justifies it; serving user content from a separate origin; for outbound requests, allow-lists of destinations, rejection of internal and metadata addresses, no automatic following of redirects to other hosts, and network policies that restrict where components can connect (<a href="ch12-api-design.md#sec-api-security">Section 12.6</a> and the *Solutions Architecture Handbook*, [Section 13.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_4)).

**Why it is needed.** Features such as “import from URL” or “upload an invoice” look harmless and are often added quickly. They are among the most common routes from an application into internal networks.

**Example.** All of Ordering’s data access goes through a query builder that parameterizes values; a static-analysis rule fails the build if raw query strings are built by concatenation (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>). The storefront’s templating framework encodes output by default, and the one place that renders merchant-supplied rich text uses a sanitizer with an allow-list of tags. The invoice upload accepts only PDF files under five megabytes, checks their content type and stores them in object storage under generated names.

<a id="sec_18_3_4"></a>

### 18.3.4 Safe Parsing and Deserialization

**Definition.** Safe parsing and deserialization means converting untrusted bytes — request bodies, messages, files, tokens — into objects in a way that cannot execute code, exhaust resources or produce objects that bypass the domain’s validity rules.

**Purpose.** Parsing is the first code that touches attacker-controlled data, and general-purpose deserializers are powerful enough to instantiate arbitrary types or build huge structures. Constraining parsing removes whole classes of vulnerabilities before validation even begins.

**What it includes.** Data-only formats and parsers configured to produce plain data structures, never arbitrary types named in the input; polymorphic deserialization disabled or restricted to an explicit allow-list of types. Limits on input size, nesting depth, collection length and string length, enforced before or during parsing, so that a small request cannot expand into a large structure. Parsing directly into domain types with their own validation — “parse, don’t validate” — so that an invalid value cannot exist as a domain object (<a href="ch09-tactical-domain-modeling.md#sec_9_2_4">Section 9.2.4</a>). Rejection of unknown or duplicate fields where they could change meaning, and tolerant reading only where compatibility requires it (<a href="ch14-messaging-events.md#sec_14_5_2">Section 14.5.2</a>). Safe defaults in XML and similar parsers, with external entity resolution disabled. And fuzz tests for parsers of custom formats, run in the pipeline.

**Why it is needed.** Insecure deserialization has led to remote code execution in widely used frameworks, and resource-exhaustion attacks through deeply nested or very large inputs remain common. Because parsing is usually handled by libraries and configuration, these risks are easy to overlook in code review.

**Example.** The Order API’s HTTP adapter limits request bodies to 64 kilobytes and nesting to ten levels, uses a parser configured without polymorphic type handling and maps the body directly into command objects whose constructors validate amounts, quantities and identifiers. The bulk endpoint has its own limit of 500 items, checked while streaming, before the items are materialized.

> [!WARNING]
>
> ### Common Pitfall
>
> Escaping by hand. Developers write their own functions to escape quotes before building queries or HTML. The functions miss an encoding or a context, and the application is injectable. Use parameterized interfaces and framework encoding, and forbid string-built queries with automated rules.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a component accepts rich or unusual input.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Strict structured input only | Most fields and APIs | Smallest attack surface; less flexible for users |
> | Restricted markup with an allow-list sanitizer | Users need formatting | Usable; sanitizer configuration must be maintained |
> | Isolated processing of risky content | Files or content from untrusted parties | Contains damage; separate infrastructure to run |

<a id="sec-authn-authz"></a>

## 18.4 Authentication and Authorization in the Application

Identity providers and gateways authenticate users, but most access decisions depend on application data: which orders a customer owns, which store a clerk works in. Those decisions belong in the application. <a href="#fig-18-4">Figure 18.4</a> shows where identity is established and where access is decided.



<a id="fig-18-4"></a>

![Authentication at the edge and authorization in the application](../../assets/diagrams/rendered/ch18-authz.png)

*Figure 18.4: Authentication at the edge and authorization in the application*



Authentication and authorization in the application rely on identity services that the enterprise usually provides once for every system: the directory, identity providers and the lifecycle of accounts and roles. The *Enterprise Architecture Handbook* treats identity as an enterprise capability in [Section 15.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch15-enterprise-security-architecture-and-risk.md#sec-identity-capability).

<a id="sec_18_4_1"></a>

### 18.4.1 Consuming Identity in the Application

**Definition.** Consuming identity is the way an application receives, verifies and uses the identity established by an identity provider, typically through tokens.

**Purpose.** It lets applications rely on a central identity provider while still making trustworthy decisions about who is calling.

**What it includes.** Delegating authentication to a standards-based identity provider rather than building login (the *Solutions Architecture Handbook*, [Section 13.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_2)); validating every token’s signature, issuer, audience, expiry and algorithm, using maintained libraries; mapping token claims to an application principal at the boundary, so that domain code depends on the principal and not on token formats; propagating identity between components with tokens issued for each audience rather than forwarding the user’s token everywhere (Madden; Siriwardena and Dias); and session management that sets secure cookie attributes, rotates identifiers and expires idle sessions (<a href="ch13-front-end-architecture.md#sec-front-end-architecture">Chapter 13</a>).

**Why it is needed.** Applications that accept tokens without full validation, or that trust an identity header from any caller, can be impersonated with little effort. Verified identity is the foundation for every authorization decision.

<a id="sec_18_4_2"></a>

### 18.4.2 Authorization Models and Enforcement Points

**Definition.** An authorization model defines how permissions are expressed, such as roles, attributes, relationships or ownership. An enforcement point is the place in the code where a request is allowed or denied.

**Purpose.** A clear model and consistent enforcement make access rules understandable, testable and hard to bypass.

**What it includes.** Role-based access for coarse functions; attribute-based or relationship-based access for decisions that depend on data, such as ownership or membership; enforcement in the application layer for every use case, not only in the user interface or gateway; object-level checks for every operation on a specific resource, the defense against broken object level authorization (<a href="ch12-api-design.md#sec-api-security">Section 12.6</a>); deny by default; and the option of an externalized policy engine for complex, shared rules, with the domain still responsible for loading the data the decision needs. Authorization at system level is covered in the *Solutions Architecture Handbook*, [Section 13.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_3).

**Why it is needed.** Broken access control is the most common serious weakness in web applications and APIs. It arises not from complex attacks but from a single forgotten check in one path.

<a id="sec_18_4_3"></a>

### 18.4.3 Testing and Auditing Access Control

**Definition.** Testing access control verifies that each operation allows authorized callers and denies all others. Auditing records who did what, for later investigation.

**Purpose.** It makes access control a verified property rather than an assumption, and provides evidence after an incident.

**What it includes.** Automated tests for each use case with callers of each role and with callers who do not own the resource; a matrix of operations and roles maintained as test data; tests that fail when a new endpoint lacks an authorization rule; audit records for security-relevant actions, such as changes of permissions, access to sensitive data and administrative operations, with the principal, time and object; protection of audit records from tampering; and exclusion of secrets and unnecessary personal data from those records (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a>).

**Why it is needed.** Positive tests, which show that allowed users can act, are written naturally. Negative tests, which show that others cannot, are the ones that catch vulnerabilities, and they are rarely written unless required.

The authorization models differ in what a permission depends on.

<a id="tbl-18-1"></a>



Table 18.1: Authorization models compared

| Model | Permission depends on | Strength | Weakness |
|:---|:---|:---|:---|
| Role-based | The roles of the caller | Simple to understand and audit | Role explosion for fine-grained rules |
| Attribute-based | Attributes of caller, resource and context | Fine-grained and contextual | Policies harder to test and explain |
| Relationship-based | Relationships between caller and resource | Natural for sharing and hierarchies | Needs a relationship store kept current |
| Ownership checks | Whether the caller owns the resource | Closes the most common object-level flaws | Covers only one kind of rule |



**Example.** The checkout’s identity provider issues tokens to the storefront; the web BFF exchanges them for tokens scoped to each API. Ordering maps claims to a `Customer` principal at the adapter, and every application service receives it. `GetOrder` loads the order and denies access unless the principal owns it or holds the support role for the order’s market. A generated test suite calls every operation as an anonymous caller, as another customer and as each role, and fails the build if any unexpected call succeeds.

> [!WARNING]
>
> ### Common Pitfall
>
> Authorization in the user interface. The storefront hides the “cancel” button for orders a user does not own, but the API accepts the cancellation from anyone who knows the identifier. Enforce every rule on the server, for every request, and treat the interface as a convenience.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where authorization decisions are made.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | In application services, in code | Rules are specific to one component | Close to the data; rules spread across components |
> | Externalized policy engine | Rules are shared, complex or audited centrally | Consistent and auditable; extra dependency and latency |
> | Gateway only | Coarse, data-independent rules | Simple; cannot enforce ownership or object-level rules |

<a id="sec-secrets-crypto"></a>

## 18.5 Secrets, Cryptography and Data Protection in Code

Applications handle credentials, keys and sensitive data, and mistakes in handling them are costly and hard to reverse. <a href="#fig-18-5">Figure 18.5</a> shows how secrets and sensitive data flow through a component.



<a id="fig-18-5"></a>

![Secrets, keys and sensitive data in an application component](../../assets/diagrams/rendered/ch18-secrets.png)

*Figure 18.5: Secrets, keys and sensitive data in an application component*



<a id="sec_18_5_1"></a>

### 18.5.1 Managing Secrets

**Definition.** Secret management is the handling of credentials, keys and tokens that grant access, from creation through storage, distribution, use, rotation and revocation.

**Purpose.** It keeps secrets out of places where they can leak, such as source code, images and logs, and limits the damage when one does leak.

**What it includes.** No secrets in source code, configuration files in repositories or container images; a secret store from which components obtain secrets at runtime, preferably with workload identity rather than a bootstrap secret; short-lived, automatically rotated credentials where the platform supports them; secret scanning in repositories and pipelines (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); separation of secrets per environment and per component; and a tested procedure for revoking and rotating a leaked secret (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>).

**Why it is needed.** Secrets committed to repositories are found by automated scanners within minutes of being pushed to public locations, and they remain in history after deletion. Applications designed to obtain secrets at runtime avoid the problem entirely.

<a id="sec_18_5_2"></a>

### 18.5.2 Using Cryptography Correctly

**Definition.** Using cryptography correctly means choosing vetted algorithms, libraries and protocols, and applying them in ways that preserve their guarantees.

**Purpose.** It ensures that confidentiality, integrity and authenticity claims are true rather than apparent.

**What it includes.** Never implementing cryptographic algorithms or protocols in-house; high-level libraries that choose safe modes and parameters; authenticated encryption for data; password storage with slow, salted password-hashing functions designed for the purpose, not general hash functions; secure random number generators for tokens and keys; transport encryption for all traffic, including internal traffic between components (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a> and the *Solutions Architecture Handbook*, [Section 13.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_4)); keys held in a key management service and rotated; and crypto-agility, the ability to change algorithms through configuration as recommendations change (Stallings).

**Why it is needed.** Cryptographic failures are silent. Data encrypted with a weak mode or a hard-coded key looks protected until it is not. Delegating choices to vetted libraries and services removes most of the opportunities for error.

<a id="sec_18_5_3"></a>

### 18.5.3 Protecting Sensitive Data in Code

**Definition.** Data protection in code is the set of design and coding practices that minimize, isolate and control the processing of personal and other sensitive data.

**Purpose.** It reduces the impact of breaches and supports privacy obligations that apply to the system.

**What it includes.** Data minimization, collecting and keeping only what a feature needs; classification of fields, recorded in schemas and code; field-level encryption or tokenization for the most sensitive values, such as payment data handed to a provider’s vault; masking in user interfaces and redaction in logs, traces and error messages (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a>); limits on sensitive data in events (<a href="ch14-messaging-events.md#sec-messages-commands-events">Section 14.1</a>); retention and deletion implemented in code and tested; and support for data-subject requests through well-defined access paths. Privacy engineering at system level is covered in the *Solutions Architecture Handbook*, [Section 13.9](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_9).

**Why it is needed.** Data that was never collected cannot leak, and data that is tokenized or encrypted at field level is useless to most attackers. Logs and events are the most common places where sensitive data escapes the controls applied to the database.

**Example.** Ordering obtains its database credentials from a secret store using its workload identity; the credentials are valid for one hour and rotated automatically. Card numbers never enter the checkout’s components: the storefront sends them directly to the payment provider, and Payment stores only the provider’s token. Customer addresses in order events are limited to what Fulfilment needs, and a logging filter redacts email addresses and tokens from all log records.

> [!WARNING]
>
> ### Common Pitfall
>
> Secrets in configuration “just for development”. A developer commits a test database password, which turns out to be shared with a staging environment holding copies of production data. Use the secret store in every environment, and scan every commit for secrets.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how sensitive fields are protected in a component’s data.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Storage-level encryption only | Data is moderately sensitive | Transparent; no protection against application-level access |
> | Field-level encryption or tokenization | Highly sensitive fields with limited use | Strong protection; more complex queries and key management |
> | Do not store; delegate to a specialized provider | Payment cards and similar regulated data | Smallest scope; dependency on the provider |

<a id="sec-supply-chain"></a>

## 18.6 Dependencies and Software Supply Chain

A typical application contains far more third-party code than code its team wrote, and its build pipeline can change what reaches production. Both are part of the attack surface. <a href="#fig-18-6">Figure 18.6</a> shows the stages of the software supply chain and their controls.



<a id="fig-18-6"></a>

![Software supply chain stages from source to deployment and their controls](../../assets/diagrams/rendered/ch18-supply-chain.png)

*Figure 18.6: Software supply chain stages from source to deployment and their controls*



<a id="sec_18_6_1"></a>

### 18.6.1 Managing Third-Party Dependencies

**Definition.** Dependency management for security is the selection, pinning, monitoring and updating of third-party libraries and components so that known vulnerabilities are found and fixed promptly.

**Purpose.** It keeps the code a team did not write from becoming the easiest way in.

**What it includes.** Selection criteria for new dependencies, such as maintenance activity, adoption, licence and the size of the code pulled in; pinned versions with lock files; automated scanning against vulnerability databases in the pipeline and continuously for deployed versions; automated update proposals, merged regularly so that updates stay small; removal of unused dependencies; and a policy for response times by severity. Vulnerability management across the organization is covered in the *Solutions Architecture Handbook*, [Section 13.6](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_6).

Models and datasets are dependencies too. A component that runs an open-weight model or calls a hosted one records the model’s source, version and licence and the evaluation that approved it, pins the version in the release manifest (<a href="ch25-ai-in-software-architecture.md#sec_25_2_4">Section 25.2.4</a>) and follows the provider’s deprecation and security notices as it follows package advisories. <span data-source="nist-2024-secure-software-development">NIST SP 800-218A</span>, the community profile of the Secure Software Development Framework for generative AI and dual-use foundation models, lists the additional practices for teams that train, fine-tune or adapt models.

**Why it is needed.** Most known exploited vulnerabilities in applications are in dependencies. Teams that update rarely face large, risky upgrades when a critical vulnerability is announced; teams that update continuously apply the fix like any other change.

<a id="sec_18_6_2"></a>

### 18.6.2 Securing the Build and Its Artifacts

**Definition.** Build integrity is the assurance that the artifact deployed to production was built from the reviewed source code by the defined pipeline, without tampering.

**Purpose.** It protects against attacks that insert malicious code between the repository and production.

**What it includes.** Protected branches and required reviews, so that code reaches the main branch only through review (<a href="ch17-code-quality.md#sec-code-review">Section 17.3</a>); builds on managed, ephemeral infrastructure from version-controlled definitions; dependency retrieval from trusted registries or internal mirrors, with protection against dependency confusion; signed artifacts and verification of signatures at deployment; provenance attestations recording how each artifact was built, as described by frameworks such as <span data-source="slsa-spec">SLSA</span> (a labelled example); and minimal permissions for pipeline credentials (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>).

**Why it is needed.** Supply-chain attacks target the build because one compromised pipeline or package reaches every system that uses it. Verifiable integrity turns “we think this is what we built” into evidence.

<a id="sec_18_6_3"></a>

### 18.6.3 Software Bills of Materials and Response

**Definition.** A software bill of materials (SBOM) is a machine-readable inventory of the components and versions included in an artifact.

**Purpose.** It lets a team answer within minutes whether a newly announced vulnerability affects any deployed system, and supports customers and regulators who ask for that information.

**What it includes.** Generation of an SBOM for every artifact in the build, in a standard format (SPDX and CycloneDX are labelled examples); storage alongside the artifact and its provenance; continuous matching of SBOMs for deployed artifacts against new vulnerability reports; a response procedure that identifies affected services, owners and fixes; and practice runs of that procedure. Third-party and supplier security beyond the software itself is covered in the *Solutions Architecture Handbook*, [Section 13.8](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_8).

**Why it is needed.** When a critical vulnerability in a widely used library is announced, organizations without inventories spend days searching repositories and servers. Those with SBOMs know the answer at once and spend their time on fixes.

**Example.** The checkout’s pipelines resolve dependencies only from an internal mirror, scan them on every build and daily for deployed versions, and open automated update requests that teams merge weekly. Every container image is signed, carries a provenance attestation and an SBOM, and the deployment platform rejects unsigned images. When a vulnerability in a logging library was announced, a query over stored SBOMs identified the four affected services within ten minutes, and all were patched the same day.

> [!WARNING]
>
> ### Common Pitfall
>
> Update avoidance. A team freezes dependencies “for stability” and falls three major versions behind. When a critical vulnerability is announced, the fix requires an upgrade that breaks the build in forty places. Update continuously in small steps, so that an urgent update is a routine one.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how dependencies are kept current.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Continuous automated updates | Good test coverage and fast pipelines | Small, frequent changes; constant flow of update work |
> | Scheduled update cycles | Limited automation or regulated release processes | Predictable effort; exposure between cycles |
> | Update only on vulnerability | Rarely changed or frozen systems | Low effort until a crisis; large, risky upgrades |

<a id="sec-verification-standards"></a>

## 18.7 Verification Standards

Security requirements are easier to meet, test and evidence when they come from a recognized standard rather than being invented per project. <a href="#fig-18-7">Figure 18.7</a> shows how a verification standard connects requirements, design, testing and evidence.



<a id="fig-18-7"></a>

![Using a verification standard across requirements, design, testing and evidence](../../assets/diagrams/rendered/ch18-verification.png)

*Figure 18.7: Using a verification standard across requirements, design, testing and evidence*



Verification standards produce evidence for controls that the enterprise has mapped to regulations and frameworks. Naming the control a check satisfies lets the same evidence serve an audit. The *Enterprise Architecture Handbook* covers control frameworks and compliance mapping in [Section 15.5](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch15-enterprise-security-architecture-and-risk.md#sec-control-frameworks).

<a id="sec_18_7_1"></a>

### 18.7.1 Application Security Verification Standards

**Definition.** An application security verification standard is a catalogue of testable security requirements for applications, organized by area and by level of assurance. The OWASP Application Security Verification Standard (<span data-source="owasp-2025-application-security-verification">ASVS</span>), version 5.0.0, is the most widely used open example.

**Purpose.** It gives teams a shared, detailed definition of “secure enough” that can be used for requirements, design checklists, testing and assessment.

**What it includes.** Requirements grouped into chapters covering areas such as encoding and sanitization, validation and business logic, authentication, session management, authorization, cryptography, data protection, secure coding and architecture, and security logging and error handling; three levels, from a baseline suitable for all applications to the highest level for the most critical ones; and requirement identifiers that can be referenced in work items, tests and evidence (OWASP ASVS 5.0.0).

**Why it is needed.** Without a standard, each team decides what security means, and coverage depends on who is on the team. A standard makes expectations explicit and comparable across systems.

<a id="sec_18_7_2"></a>

### 18.7.2 Choosing a Level and Tailoring Requirements

**Definition.** Tailoring is the selection of a verification level for a system and the adaptation of the standard’s requirements to its technology and risk.

**Purpose.** It keeps the effort proportionate: enough assurance for the risk, without requirements that do not apply.

**What it includes.** A level chosen from the system’s data and exposure, recorded as an architecture decision; requirements marked not applicable with a reason, such as a requirement for browser sessions in a service without browser clients; additional requirements from the threat model or from regulation; mapping of each applicable requirement to where it is met, such as a library, a framework setting, a platform control or a component’s code; and a review of the tailoring when the system’s exposure changes.

**Why it is needed.** Applying every requirement at the highest level to every system wastes effort and breeds resentment; applying the lowest level to a payment system is negligent. Tailoring makes the choice deliberate and visible.

<a id="sec_18_7_3"></a>

### 18.7.3 Verification in the Delivery Pipeline

**Definition.** Security verification in the pipeline is the automation of checks that provide evidence of conformance, complemented by manual testing where automation cannot reach.

**Purpose.** It makes security evidence a by-product of delivery rather than a separate audit project.

**What it includes.** Static analysis for insecure patterns (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); dependency and secret scanning (<a href="#sec-supply-chain">Section 18.6</a> and <a href="#sec-secrets-crypto">Section 18.5</a>); unit and component tests for security requirements, such as access-control matrices and input validation (<a href="#sec-authn-authz">Section 18.4</a>); dynamic application security testing of running components in test environments, authenticated so that the scanner reaches the screens and operations behind the login; periodic manual testing and penetration testing for business-logic flaws and chained attacks, guided by references such as the <span data-source="owasp-wstg-4-2">OWASP Web Security Testing Guide</span>; and traceability from requirement identifiers to tests and their results. Security testing across systems is covered in the *Solutions Architecture Handbook*, [Section 13.5](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md#sec_13_5).

**Why it is needed.** Point-in-time assessments are out of date after the next release. Evidence generated by every build stays current and costs little to produce once the checks exist.

**Example.** The checkout’s architecture decisions record <span data-source="owasp-2025-application-security-verification">ASVS</span> level 2 for all customer-facing components and level 3 for Payment. Each component’s repository contains a tailoring file listing applicable requirements and where each is met. About sixty percent of the applicable requirements are verified by automated tests or pipeline checks, with requirement identifiers in test names; the remainder are covered by an annual penetration test and by design review checklists.

<a id="sec_18_7_4"></a>

### 18.7.4 Secure Coding Standards and Developer Training

**Definition.** A secure coding standard is a named, versioned set of rules for writing code that resists known classes of attack, and developer training is the planned, recorded preparation of every developer to apply it.

**Purpose.** They make secure code the normal output of the team rather than the result of a later audit, and they give customers and auditors evidence that the people writing the code know how to avoid the common weaknesses.

**What it includes.** A standard chosen per language and kind of system and stated in the repository, such as the <span data-source="sei-cert-coding-standards">SEI CERT coding standards</span> for languages like C, C++ and Java, or the OWASP Top 10 and the OWASP <span data-source="owasp-2025-application-security-verification">Application Security Verification Standard</span> for web applications and APIs, tailored to what the team actually builds. Rules of the standard turned into linter and static-analysis rules wherever possible (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>), with the remaining rules in the review checklist. Onboarding training before a developer’s first change to a security-relevant component, covering the standard, the team’s threat model and its secure libraries. Yearly refresher training based on the team’s own findings, incidents and penetration-test results rather than generic material. A record of who completed which training and when, kept where it can be shown to an auditor. Security champions, one per team, who receive deeper training and act as the first reviewer for security-relevant changes.

**Why it is needed.** Most vulnerabilities found in applications belong to a few well-known classes, such as injection, broken access control and unsafe deserialization, that a trained developer avoids at almost no cost. Customer contracts and security questionnaires increasingly require developers to be qualified in secure development and to follow a named standard; without a stated standard and training records, a team cannot show either, however good its code is.

**Example.** The checkout’s teams adopted the <span data-source="owasp-top-10-2025">OWASP Top 10</span> and the ASVS as their web standard and mapped each Top 10 category to the linter rules, library choices and review questions that address it. Every new developer completes a half-day course built from the checkout’s own threat models before their first change to Payment or the Order API, and the payment team’s security champion reviews every change to the saved-methods feature (<a href="#sec-security-worked-example">Section 18.8</a>). Training completion is recorded in the developer portal next to code ownership, and the yearly refresher in the second year used three real findings from the penetration test as its exercises.

<a id="sec_18_7_5"></a>

### 18.7.5 Vulnerability Handling and Customer Disclosure

**Definition.** Vulnerability handling is the process that receives, rates, fixes and discloses security weaknesses found in a component, whether by its own tests, by a scanner, by a researcher or in a dependency.

**Purpose.** It turns a found weakness into a fix within an agreed time and keeps the customers who depend on the component informed of their exposure, as security agreements commonly require.

**What it includes.** One intake for every source: pipeline findings from static analysis, software composition analysis and authenticated dynamic scans; penetration-test reports; dependency advisories matched against the SBOM (<a href="#sec_18_6_3">Section 18.6.3</a>); and a published security contact for external reporters. A severity rating for each confirmed finding using the Common Vulnerability Scoring System (<span data-source="cvss-4-0">CVSS</span>), with the version used recorded and the score adjusted for the component’s real exposure. Remediation targets per severity, such as days for critical and weeks for medium findings, tracked like any other objective. A disclosure step that informs affected customers promptly, or publishes the vulnerability with its CVSS rating in a place they can reach, stating the affected versions, the risk, the workaround and the fixed version. And a record linking each finding to its fix, its test and its disclosure.

**Why it is needed.** A vulnerability that is found but not rated sits in a backlog behind features; one that is fixed silently leaves customers unable to judge whether they were exposed. Contracts with business customers often require immediate notification of vulnerabilities in software that processes their data, and a team without a defined process cannot meet that obligation within hours of a finding.

**Example.** The checkout’s teams route every finding into one security queue owned by the security champions. A finding is confirmed within one working day and rated with CVSS; critical findings must be fixed or mitigated within seven days and high ones within thirty. When a dependency advisory affected the provider SDK, the SBOM showed within minutes which images contained it; the payment team rated it 7.5 under CVSS, shipped an updated image the next day, and the security advisory page that business partners subscribe to listed the issue, its rating and the fixed version on the same day.

**Mapping a contractual clause.** Business customers often state their application-security requirements as a contract clause, and suppliers must show where each obligation is met. <a href="#tbl-18-2">Table 18.2</a> maps the obligations of a typical clause to the practices of this chapter and to the evidence that a team can provide for each.

<a id="tbl-18-2"></a>



Table 18.2: Mapping an application-security clause to practices and evidence

| Obligation in the clause | Practice | Where covered | Evidence |
|:---|:---|:---|:---|
| Developers are qualified and trained in secure development | Role-based training, refreshed and based on real findings; security champions | <a href="#sec_18_7_4">18.7.4</a> | Training records per developer; champion roster |
| Secure coding practices are always applied, such as the <span data-source="owasp-top-10-2025">OWASP Top 10</span> or SEI CERT | Adopted secure coding standard, enforced by rules and review | <a href="#sec-secure-design-principles">18.2</a>, <a href="#sec-input-handling">18.3</a>, <a href="#sec_18_7_4">18.7.4</a> | Coding standard in the repository; analyser rule set; review checklist |
| Threat modeling is applied to applications and systems | Component threat models updated with each change that affects trust boundaries | <a href="#sec-threat-modeling">18.1</a> | Threat models in the repository; abuse cases with tests |
| Static source code analysis is performed | Static analysis in every pipeline run, with blocking rules | <a href="ch17-code-quality.md#sec-static-analysis">17.4</a>, <a href="#sec_18_7_3">18.7.3</a> | Pipeline results per build; open findings with owners |
| Penetration tests are performed | Periodic manual testing by people independent of the team | <a href="#sec_18_7_3">18.7.3</a> | Penetration-test reports and remediation records |
| Third-party software composition analysis is performed | Dependency scanning against advisories, with an SBOM per build | <a href="#sec_18_6_1">18.6.1</a>, <a href="#sec_18_6_3">18.6.3</a> | Composition-analysis results; SBOMs per release |
| Authenticated dynamic web application security scanning is performed | Dynamic scans with test accounts for each role, in pre-production | <a href="#sec_18_7_3">18.7.3</a>, <a href="ch16-testable-architecture.md#sec_16_8_3">16.8.3</a> | Scan reports per release |
| Vulnerabilities are reported immediately, or published with their CVSS rating | Vulnerability handling with CVSS rating, remediation targets and customer disclosure | <a href="#sec_18_7_5">18.7.5</a> | Advisory page or notifications; finding-to-fix records |



> [!WARNING]
>
> ### Common Pitfall
>
> Compliance spreadsheets disconnected from code. A team fills in a spreadsheet of requirements once a year from memory, and nobody can show where each control is implemented. Map requirements to code, tests and configuration in the repository, so that evidence updates with every change.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how security conformance is evidenced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Automated checks traced to requirements | Most applicable requirements | Current evidence per build; initial effort to build the traceability |
> | Periodic manual assessment | Business-logic and chained risks | Finds what tools miss; point-in-time only |
> | Self-assessment without traceability | Low-risk internal tools | Cheap; weak evidence and unknown coverage |

<a id="sec-security-worked-example"></a>

## 18.8 Worked Example — Securing Saved Payment Methods

*In practice:* Customers asked to save payment methods for faster checkout. A previous attempt in the old system had stored partial card data in the order database, logged provider responses in full, and checked ownership only in the storefront; a penetration test found that any logged-in customer could list another customer’s saved cards by changing an identifier.

**Design.** <a href="#tbl-18-3">Table 18.3</a> records the security design of the new feature.

<a id="tbl-18-3"></a>



Table 18.3: Security design for saved payment methods

| Concern | Decision |
|:---|:---|
| Threat model | Data-flow diagram of the change; eleven threats with mitigations as acceptance criteria |
| Domain design | Domain primitives for card tokens, customer identifiers and expiry dates |
| Input | Strict structured input; callbacks from the provider signed, time-limited and verified |
| Authorization | Ownership check in every saved-card use case; deny by default; generated negative tests |
| Data protection | No card data in the system; provider tokens only; redaction of tokens in logs and traces |
| Secrets | Provider credentials from the secret store via workload identity, rotated automatically |
| Supply chain | Provider SDK pinned, scanned and covered by SBOM; signed images |
| Verification | <span data-source="owasp-2025-application-security-verification">ASVS</span> level 3 for Payment; requirement identifiers in tests; penetration test before launch |



**Backlog and parsing.** The threat model’s findings entered the backlog as four abuse cases with acceptance criteria and automated tests, reviewed by a developer from another team (<a href="#sec_18_1_4">Section 18.1.4</a>). The token-replay abuse case changed the design: removing a saved method now deletes the token at the provider as well as locally. The new endpoints use the shared parsing configuration — size and depth limits, no polymorphic deserialization, parsing into validated command objects — so that the feature added no new parsing code of its own (<a href="#sec_18_3_4">Section 18.3.4</a>).

**Verification.** The pipeline ran the generated access-control suite, static analysis and dependency scanning on every change. A penetration test before launch, which specifically targeted the previous vulnerability, found no way to access another customer’s saved methods; it reported two low-severity findings in response headers, fixed before release.

**Data flow and trust boundaries.** The threat model began with a data-flow diagram of the feature. The customer’s browser talks to the web backend for frontend across the internet boundary; the backend for frontend calls the Order API and the Payment component inside the service boundary; Payment calls the provider across the external boundary, and the provider calls back to a dedicated callback endpoint. The provider’s hosted fields collect the card number in the browser and return a token, so the card number never crosses into the retailer’s systems. The data stores are Payment’s saved-method table, holding the provider token, the last four digits for display and the expiry date, and the audit log of every add, use and removal.

**Threats by category.** The eleven threats were classified with STRIDE per element, and the main ones show the reasoning. Spoofing: a forged provider callback could mark a method as verified, mitigated by signed callbacks with a timestamp and a replay window of five minutes. Tampering: a customer could change the method identifier in a request, mitigated by the ownership check in every use case. Repudiation: a customer could deny adding a method, mitigated by the audit log with the session and device. Information disclosure: tokens in logs and traces, mitigated by redaction tested in the pipeline. Denial of service: repeated verification attempts could exhaust the provider’s rate limit, mitigated by a limit per customer. Elevation of privilege: the support screen could list any customer’s methods, mitigated by a separate support role with audited, time-limited access.

**Alternatives considered.** Two designs were rejected. Storing encrypted card numbers in the retailer’s own vault would have allowed switching provider without asking customers to re-enter their cards, but it would have brought the whole Payment component into the scope of card-data obligations, with audits, network segmentation and key-management duties that far exceeded the benefit. Letting the browser call the provider and the Payment component directly, without the backend for frontend, would have removed one hop but exposed the customer’s token in the browser and spread authorization across clients, the condition that had caused the earlier vulnerability.

**Result.** The feature launched on schedule. Payment remained out of scope for card-data storage obligations because no card data enters the system, and the threat model has since been updated twice for new provider features without design changes.

> [!NOTE]
>
> ### Review Checklist — Secure Software Design
>
> - Significant changes are threat-modeled by the team, with threats and mitigations kept with the code.
> - Domain values are types that validate themselves; least privilege and secure defaults apply.
> - All input is untrusted; queries are parameterized and output is encoded by default.
> - Tokens are fully validated, and authorization is enforced in the application for every object.
> - Negative access-control tests cover every operation, and security-relevant actions are audited.
> - Secrets come from a secret store; cryptography uses vetted libraries and managed keys.
> - Sensitive data is minimized, tokenized where possible and redacted from logs and events.
> - Dependencies are updated continuously; artifacts are signed, with provenance and an SBOM.
> - A verification standard and level are chosen, tailored and traced to tests and evidence.
> - Threats become abuse cases with acceptance criteria and tests in the backlog.
> - A named secure coding standard is enforced through tools and reviews, and developers’ secure-development training is recorded.
> - Static analysis, software composition analysis and authenticated dynamic scans run in the pipeline, with periodic penetration tests.
> - Vulnerabilities are rated with <span data-source="cvss-4-0">CVSS</span>, fixed within targets per severity and disclosed to affected customers.
> - Untrusted input is parsed into validated types with size and depth limits and no polymorphic deserialization.

<a id="sec_18_9"></a>

## 18.9 Chapter Review

<a id="sec_18_9_1"></a>

### 18.9.1 Key Takeaways

- Threat modeling at component level is a short, regular activity of the owning team; its findings enter the backlog as abuse cases with tests.
- Many vulnerabilities disappear when the domain model makes invalid and dangerous states unrepresentable; apply least privilege, defense in depth, secure defaults and fail securely.
- Treat all input as untrusted: validate it, parameterize queries, encode output and parse files and serialized data defensively.
- Identity is established at the edge, but most authorization decisions depend on application data and belong in the application.
- Keep secrets out of code, use cryptography through well-reviewed libraries, and minimize the sensitive data a component stores; often the best protection is not to store it.
- Third-party code and the build pipeline are part of the attack surface; keep dependencies current, sign artifacts and use a verification standard to evidence conformance.

<a id="sec_18_9_2"></a>

### 18.9.2 Review Questions

1.  Which questions does threat modeling answer, and how can it stay continuous rather than a one-off review (<a href="#sec-threat-modeling">Section 18.1</a>)?
2.  How do domain primitives that validate on construction complement validation at the boundary (<a href="#sec-secure-design-principles">Section 18.2</a>)?
3.  Why does ownership of an order have to be checked in the application rather than only in the storefront or at the gateway (<a href="#sec-authn-authz">Section 18.4</a> and <a href="#sec-security-worked-example">Section 18.8</a>)?
4.  What does a software bill of materials make possible when a new vulnerability is published in a dependency (<a href="#sec-supply-chain">Section 18.6</a>)?
5.  Why did the saved-payment-methods design keep card data out of the system entirely, and what did it give up by not running its own vault (<a href="#sec-security-worked-example">Section 18.8</a>)?

<a id="sec_18_10"></a>

## 18.10 Further Reading

<!-- library:further-reading ch18 -->

- Johnsson, D. B., Deogun, D. and Sawano, D. *Secure by Design*. Manning, 2019. Domain primitives, secure entities and validation order.
- Tarandach, I. and Coles, M. J. *Threat Modeling: A Practical Guide for Development Teams*. O’Reilly, 2020. System modeling, threat identification methods and continuous threat modeling.
- OWASP. *Application Security Verification Standard*, version 5.0. 2025. Verification requirements and levels.
- Madden, N. *API Security in Action*. Manning, 2020. Tokens, authorization and securing service-to-service calls.
- Siriwardena, P. and Dias, N. *Microservices Security in Action*. Manning, 2020. Identity propagation and securing communication between services.
- Janca, T. *Alice and Bob Learn Application Security*. Wiley, 2020. Secure coding and secure development practices.
- Stallings, W. *Cryptography and Network Security: Principles and Practice*, 8th ed. Pearson, 2023. Cryptographic algorithms and protocols.
- OWASP Foundation. *OWASP Web Security Testing Guide*, version 4.2. OWASP, 2020. Testing techniques for web applications.
- OWASP Foundation. *OWASP Top 10:2025*. OWASP, 2025. The current list of the most critical web application security risks, used as review prompts in Section 18.1.
- Siriwardena, P. *OpenID Connect in Action*. Manning, 2023. Tokens, flows and claims that an application consumes from an identity provider.
- Richer, J. and Sanso, A. *OAuth 2 in Action*. Manning, 2017. Delegated authorization, scopes and token handling from the client and resource-server side.
- Regulation (EU) 2024/2847 on horizontal cybersecurity requirements for products with digital elements (Cyber Resilience Act). Essential requirements for products with digital elements, including secure by default configuration and vulnerability handling.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 13](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md): security architecture across systems, including identity, trust boundaries, vulnerability management and privacy engineering.
- This chapter in the security trilogy: *Security Architecture Handbook*, [Section 1.2, Security at Enterprise, Solution and Software Level](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch01-security-architecture-foundations.md#sec-security-three-levels).
- Section 18.1 in the security trilogy: *Secure Software Delivery Handbook*, [Section 1.4, Secure by Design and by Default](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch01-secure-software-delivery-foundations.md#sec-secure-by-design-default).
- Section 18.2 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 5, Secure Coding Practices](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch05-secure-coding-practices.md#sec-secure-coding-practices).
- Section 18.3 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 5, Secure Coding Practices](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch05-secure-coding-practices.md#sec-secure-coding-practices) and [Chapter 7, Static and Composition Analysis](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch07-static-and-composition-analysis.md#sec-static-composition-analysis).
- Section 18.4 in the security trilogy: *Security Architecture Handbook*, [Chapter 6, Identity Architecture](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch06-identity-architecture.md#sec-identity-architecture) and [Chapter 7, Authorization and Access Governance](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch07-authorization-and-access-governance.md#sec-authorization-access-governance).
- Section 18.5 in the security trilogy: *Security Architecture Handbook*, [Chapter 9, Workload and Machine Identity](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch09-workload-and-machine-identity.md#sec-workload-machine-identity) and [Chapter 15, Cryptography and Key Management](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch15-cryptography-and-key-management.md#sec-cryptography-key-management).
- Section 18.6 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 11, Software Supply Chain Threats](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch11-software-supply-chain-threats.md#sec-supply-chain-threats), [Chapter 12, Dependency Management](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch12-dependency-management.md#sec-dependency-management) and [Chapter 14, SBOM, VEX and Transparency](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch14-sbom-vex-and-transparency.md#sec-sbom-vex-transparency).
- Section 18.7 in the security trilogy: *Secure Software Delivery Handbook*, [Section 3.2, Requirements in the Backlog and the Definition of Done](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch03-security-requirements-and-abuse-cases.md#sec-requirements-backlog), [Chapter 20, Vulnerability Management for Software](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch20-vulnerability-management-for-software.md#sec-vulnerability-management) and [Chapter 21, Product Security Incident Response and Disclosure](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch21-product-security-incident-response-and-disclosure.md#sec-psirt-disclosure).
- Section 18.5 in the data trilogy: *Data Engineering Handbook*, [Section 17.2, Envelope Encryption with Key Services](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch17-encryption-and-secrets-in-data-code.md#sec-envelope-encryption).

---

← [17. Code Quality and Craftsmanship](ch17-code-quality.md) · [Contents](../../README.md) · [19. Performance and Concurrency by Design](ch19-performance-concurrency.md) →
