← [11. Decomposition and Service Granularity](ch11-decomposition.md) · [Contents](../../README.md) · [13. Client and Front-End Architecture](ch13-front-end-architecture.md) →

<a id="sec-api-design"></a>

# 12. API and Interface Design

An API is the part of a component that others are allowed to depend on. Once published, it is hard to change, because every consumer has built on it. Good API design therefore pays off over the life of a system: it makes the component easy to use correctly, hard to use wrongly, and possible to evolve without breaking its consumers. This chapter covers the choice of API style, the modeling of resources and operations, errors, pagination and idempotency, evolution and versioning, specifications and developer experience, and the security design of an API. The *Solutions Architecture Handbook* covers integration contracts across systems in its [Section 10.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch10-integration-architecture.md#sec_10_2); this chapter is about designing the interface of one component well.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A component is about to expose a new API to other teams, partners or clients.
> - An existing API is hard to use, generates support questions or breaks consumers on change.
> - The team is choosing between resource-oriented, RPC, query or asynchronous interfaces.
> - An API is being reviewed for security before external exposure.

> [!TIP]
>
> ### Key Takeaway
>
> Design the API from the consumer’s goals, not from the provider’s tables. Choose the style that fits the interaction, make errors, pagination and retries predictable, evolve by addition, write the contract down in a machine-readable specification, and secure every operation at the object level. An API is a product; treat its consumers as its users.

<a id="sec-api-styles"></a>

## 12.1 API Styles: Resource, RPC, Query and Asynchronous

API styles differ in what the interface exposes, how operations are expressed and how consumers and providers are coupled. <a href="#fig-12-1">Figure 12.1</a> places the main styles against the interactions they suit.



<a id="fig-12-1"></a>

![API styles and the interactions they suit](../../assets/diagrams/rendered/ch12-api-styles.png)

*Figure 12.1: API styles and the interactions they suit*



<a id="sec_12_1_1"></a>

### 12.1.1 Resource-Oriented APIs

**Definition.** A resource-oriented API, often called a REST-style API, exposes resources identified by URLs and manipulates them through a uniform set of operations, typically the HTTP methods, with representations exchanged in formats such as JSON.

**Purpose.** It gives consumers a predictable, discoverable interface that works with standard HTTP infrastructure such as caches, proxies and gateways, and that most developers already understand.

**What it includes.** Resources named as nouns, such as `/orders/{id}`; standard methods with standard semantics: `GET` safe and cacheable, `PUT` and `DELETE` idempotent, `POST` for creation and for actions that fit no other method; status codes used for their defined meaning; content negotiation; and caching headers for read operations. Hypermedia links in responses, the original REST constraint, are used where they help consumers navigate state transitions, but most practical APIs rely on documented URL patterns instead.

**Why it is needed.** A uniform, well-understood style reduces the learning effort for every consumer and lets the API benefit from decades of HTTP tooling. It is the default for public and cross-team synchronous APIs.

<a id="sec_12_1_2"></a>

### 12.1.2 RPC and Query APIs

**Definition.** An RPC-style API exposes operations as named procedures with typed inputs and outputs, often over a binary protocol with generated client code; a query API lets the consumer specify, in a query language, exactly which data it wants from a typed graph of objects.

**Purpose.** RPC suits internal, high-performance, action-oriented interactions between services; query APIs suit clients that need flexible, varied views of data, such as front ends with many screens.

**What it includes.** For RPC: a schema of services and messages, code generation for clients and servers, efficient serialization, streaming where needed, and versioning through schema evolution rules. For query APIs: a typed schema of objects and relationships, resolvers that fetch each field, limits on query depth and cost, batching to avoid one fetch per item, and caching that works at the field or query level rather than at the URL. Both styles need the same care for errors, authorization and evolution as resource-oriented APIs.

**Why it is needed.** Not every interaction fits resources. Commands such as “recalculate prices” or “authorize payment” are more natural as operations, and screens that need data from many resources are more efficient with a query. Choosing the style per interaction avoids forcing everything into one shape.

<a id="sec_12_1_3"></a>

### 12.1.3 Asynchronous APIs

**Definition.** An asynchronous API exposes messages or events that a component publishes or consumes through a broker, or a request whose result is delivered later through a callback, a webhook or polling.

**Purpose.** It decouples consumers from the provider’s availability and response time, and it suits long-running operations and notifications of change.

**What it includes.** Channels or topics and the messages on them, with schemas; the semantics of each message, such as event or command (<a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>); delivery guarantees and ordering; for long-running requests, an accepted response with an operation resource that the consumer can poll, or a callback; webhooks with signed payloads and retries; and a machine-readable description of the channels, in a specification format for asynchronous APIs, alongside the synchronous one.

**Why it is needed.** Synchronous APIs for slow or unreliable work force consumers to hold connections and handle timeouts with unknown outcomes. Asynchronous interfaces make the delay part of the contract.

<a id="sec_12_1_4"></a>

### 12.1.4 Public, Partner and Internal APIs

**Definition.** API audience is the group of consumers an API serves: the public, contracted partners, or other teams and components inside the organization.

**Purpose.** The audience determines how stable, documented, secured and supported the API must be, and therefore how much design and governance it needs.

**What it includes.** Public APIs: the strictest stability, long deprecation periods, full developer experience, strong abuse protection and often a product owner. Partner APIs: contractual stability, onboarding and credentials per partner, usage reporting and agreed change windows. Internal APIs: faster evolution, consumer-driven contract tests instead of long notice periods, and lighter documentation, but the same design discipline for errors, idempotency and authorization. An API’s audience is recorded, because an internal API that is quietly exposed to partners inherits obligations it was not designed for.

**Why it is needed.** Treating every API as public slows internal change; treating a public API as internal breaks external consumers. Making the audience explicit sets the right level of care.

The four API styles suit different consumers and interactions.

<a id="tbl-12-1"></a>



Table 12.1: API styles compared

| Style | Interaction | Contract | Fits best when |
|:---|:---|:---|:---|
| Resource-oriented | Synchronous, uniform HTTP methods | <span data-source="openapi-initiative-openapi-specification">OpenAPI</span> description | Public and partner APIs over business resources |
| RPC | Synchronous, named operations | Interface definition with generated clients | Internal, high-volume calls between services |
| Query | Synchronous, consumer-shaped queries | Typed schema | Front ends that need varied views of a graph of data |
| Asynchronous | Messages and events through a broker | <span data-source="asyncapi-spec">AsyncAPI</span> description | Reactions to business events and long-running work |



**Example.** The Order service offers a resource-oriented API to the storefront and partners: `POST /orders` to place, `GET /orders/{id}` to read, `POST /orders/{id}/cancellation` to cancel. Payment authorization, which may take several seconds, returns `202 Accepted` with a link to the payment attempt, and the storefront polls or receives a push notification. Internally, Ordering calls Pricing through an RPC interface for low latency. Order events are published as an asynchronous API with documented schemas. A query API serves the mobile app’s account screens.

> [!WARNING]
>
> ### Common Pitfall
>
> One style for everything by policy. An organization mandates a single style for all interfaces, and teams expose long-running work as synchronous calls or model commands as awkward resource updates. Set a default style, and allow others where the interaction clearly fits them better.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the style of a component’s main API.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Resource-oriented | Public or cross-team APIs over business entities | Widely understood, cacheable; actions can be awkward |
> | RPC | Internal, high-performance, action-oriented calls | Efficient and typed; tighter coupling through generated code |
> | Query | Clients with many varied views of related data | Flexible, fewer round trips; caching, cost control and authorization are harder |

<a id="sec-resource-modeling"></a>

## 12.2 Resource and Operation Modeling

The structure of an API should reflect what consumers want to achieve, expressed in the domain’s language. <a href="#fig-12-2">Figure 12.2</a> shows how consumer goals become resources and operations.



<a id="fig-12-2"></a>

![From a consumer goal to resources: shipped orders for partners](../../assets/diagrams/rendered/ch12-modeling.png)

*Figure 12.2: From a consumer goal to resources: shipped orders for partners*



<a id="sec_12_2_1"></a>

### 12.2.1 Designing from Consumer Goals

**Definition.** Designing from consumer goals means identifying what each type of consumer needs to achieve, and shaping the API so that each goal is met with few, clear calls (Lauret).

**Purpose.** It produces an API that is easy to use and stable, because consumer goals change more slowly than the provider’s internal structure.

**What it includes.** A list of consumers and their goals, such as “a storefront places an order and shows its status” or “a partner retrieves all orders shipped yesterday”; for each goal, the inputs the consumer has, the outputs it needs and the steps involved; mapping goals to resources and operations; and checking that no goal requires knowledge of the provider’s internals, such as database identifiers or internal state codes. The API is reviewed by walking through each goal with a representative consumer.

**Why it is needed.** APIs designed from the provider’s data model expose tables as resources and force consumers to understand and orchestrate internal structure. They change whenever the internals change, and they generate more support questions than features.

<a id="sec_12_2_2"></a>

### 12.2.2 Resources, Representations and Actions

**Definition.** Resource modeling decides which concepts become resources, how they are identified and related, what representation each returns, and how actions that are not simple updates are expressed.

**Purpose.** It gives the API a coherent structure that consumers can predict once they have learned part of it.

**What it includes.** Resources for domain concepts consumers care about, named in the ubiquitous language; collection and item resources; sub-resources for strong containment, such as order lines; links or identifiers for weaker relationships; representations shaped for consumers, often different from the stored model; and actions expressed either as state changes on a resource, such as setting a status, or as action resources, such as `POST /orders/{id}/cancellation`, which can carry their own data and outcome. Partial updates, filtering, sorting and field selection follow one convention across the API.

**Why it is needed.** Inconsistent modeling forces consumers to learn each endpoint separately and leads to mistakes. Business actions modeled as generic field updates hide their rules and their effects.

<a id="sec_12_2_3"></a>

### 12.2.3 Consistency Through Style Guides

**Definition.** An API style guide is a documented set of conventions for naming, structure, representations, errors, pagination and versioning that all of an organization’s APIs follow.

**Purpose.** It makes APIs from different teams feel like one product, so that a consumer who has used one can use the next with little effort.

**What it includes.** Naming rules for resources and fields, such as plural nouns and one casing convention; date, time, money and identifier formats; standard query parameters; the error format; the pagination model; versioning rules; required headers such as correlation identifiers; and automated checks, with linters run against API specifications in the build. The style guide is short, example-based and versioned; exceptions are recorded.

**Why it is needed.** Without a shared style, every API invents its own conventions. Consumers who integrate with several APIs spend their effort on translation, and gateways and tooling cannot treat APIs uniformly.

<a id="sec_12_2_4"></a>

### 12.2.4 Designing for Network Efficiency

**Definition.** Designing for network efficiency means shaping operations and representations so that consumers achieve their goals with few round trips and reasonable payloads, especially over slow or mobile networks.

**Purpose.** It keeps consumer latency low and reduces load on the provider, without exposing internal structure or creating one endpoint per screen.

**What it includes.** Representations that embed closely related data consumers almost always need, such as order lines within an order; optional expansion of related resources through a parameter; field selection for large representations; batch operations for consumers that must act on many items; compression; caching headers on read operations; and, where several clients need very different shapes, a backend for frontend that composes provider APIs for one client (<a href="ch13-front-end-architecture.md#sec-bff">Section 13.3</a>) rather than bending the provider API toward each screen.

**Why it is needed.** An API that requires many small calls for a common goal is slow on real networks, and the latency compounds in mobile clients. An API that returns everything is wasteful. Deliberate shaping finds the balance.

**Example.** The partner team’s goal was “retrieve orders shipped since a given time, with lines and tracking numbers”. The first draft exposed `/orders`, `/order-lines` and `/shipments` separately, which required three calls per order. The redesigned API offers `GET /shipped-orders?since=...` returning orders with lines and tracking in one representation, paged by cursor. The style guide’s linter flagged two field names in snake case and one date in local time, which were fixed before release.

<a id="sec_12_2_5"></a>

### 12.2.5 Bulk and Batch Operations

**Definition.** A bulk operation applies one request to many items — creating, updating or retrieving a set of resources in a single call. A batch operation groups several independent requests into one call. Both trade per-item simplicity for fewer round trips.

**Purpose.** Some consumers, typically partners and back-office tools, work with hundreds or thousands of items at a time. Without bulk operations, they issue one call per item, multiplying latency, load and the number of partial failures that must be handled.

**What it includes.** A decision on atomicity: either the whole request succeeds or fails, which is simple for the consumer but limits size, or each item succeeds or fails independently, which scales but requires a per-item result in the response. A per-item result format that reports success, the created identifier or a problem-details error for each item, in the order received (<a href="#sec_12_3_1">Section 12.3.1</a>). Limits on request size and item count, published in the specification and enforced at the adapter. Idempotency for the request as a whole and, where items can be retried individually, per item (<a href="#sec_12_3_3">Section 12.3.3</a>). Asynchronous processing for large sets, returning a job resource whose status and results can be retrieved later (<a href="#sec_12_3_5">Section 12.3.5</a>). And authorization checked per item, because a bulk request can mix objects the caller may and may not access (<a href="#sec_12_6_1">Section 12.6.1</a>).

**Why it is needed.** Partners who must loop over single-item calls generate load spikes, hit rate limits and implement their own fragile retry logic. A bulk operation designed into the API lets the provider control the cost and gives consumers clear, item-level outcomes.

**Example.** Logistics partners update shipment tracking for thousands of orders each evening. The Order API offers `POST /v1/shipments:bulk-update`, accepting up to 500 items, applying each independently and returning a per-item status. Larger uploads create a job resource processed asynchronously. Before the bulk operation, one partner’s nightly loop produced 40,000 single calls and regularly triggered rate limiting.

> [!WARNING]
>
> ### Common Pitfall
>
> The database as an API. Endpoints mirror tables one to one, with internal column names and status codes. Consumers must join resources on the client and understand internal states, and every schema change breaks them. Design representations for consumers and map internally.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a business action is exposed in a resource-oriented API.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Action resource (`POST /orders/{id}/cancellation`) | Action has its own data, rules or outcome | Explicit and auditable; more resources |
> | State change on the resource (`PATCH` status) | Simple transitions with no extra data | Compact; business rules less visible |
> | RPC-style operation alongside resources | Complex commands that fit no resource | Natural for commands; mixes styles in one API |

<a id="sec-api-errors-idempotency"></a>

## 12.3 Errors, Pagination and Idempotency

Most consumer problems arise not from the main path but from errors, large results and retries. These need consistent, documented behavior. <a href="#fig-12-3">Figure 12.3</a> shows an idempotent request with a retry.



<a id="fig-12-3"></a>

![An idempotent create request retried after a timeout](../../assets/diagrams/rendered/ch12-idempotency.png)

*Figure 12.3: An idempotent create request retried after a timeout*



<a id="sec_12_3_1"></a>

### 12.3.1 Errors

**Definition.** API error design defines how failures are reported to consumers: which status codes are used, what the error body contains and which errors consumers are expected to handle.

**Purpose.** It lets consumers react correctly: retry transient failures, correct invalid requests, show meaningful messages to users and escalate the rest.

**What it includes.** Status codes used for their meaning, distinguishing client errors (`4xx`) from server errors (`5xx`) and specific cases such as conflict (`409`), validation failure (`422` or `400`) and rate limiting (`429`); a standard machine-readable error body, such as the problem details format defined in <span data-source="rfc-9457">RFC 9457</span>, with a type, a title, a detail and field-level errors; stable error types that consumers can test against; retry guidance for transient errors, including a `Retry-After` header where useful; and no internal details, such as stack traces or SQL, in responses.

**Why it is needed.** Inconsistent errors force consumers to parse messages and guess at causes. Leaking internal details helps attackers. Clear, typed errors reduce support load and make client code robust.

<a id="sec_12_3_2"></a>

### 12.3.2 Pagination and Large Results

**Definition.** Pagination returns large collections in pages, with a mechanism for the consumer to request the next page; related techniques include filtering, field selection and bulk or asynchronous export.

**Purpose.** It protects the provider and consumers from unbounded responses, and gives consumers stable ways to traverse data that changes while they read it.

**What it includes.** Cursor-based pagination, where an opaque token marks the position, which is stable when data is inserted and efficient on large tables; offset-based pagination, simpler but slow and inconsistent on large or changing data; a maximum page size; consistent parameter and response names across the API; filters that narrow results on indexed fields; and, for very large extracts, an asynchronous export that produces a file. Total counts are offered only where they are cheap to compute.

**Why it is needed.** An unpaged collection works in testing and fails in production as data grows. Offset pagination on changing data skips or repeats items. Consistent, cursor-based paging avoids both.

<a id="sec_12_3_3"></a>

### 12.3.3 Idempotency and Retries

**Definition.** An idempotent operation produces the same result whether it is executed once or several times; an idempotency key is a client-provided identifier that lets the server recognize a repeated request for an operation that is not naturally idempotent.

**Purpose.** It makes retries safe, which is essential because a consumer that times out cannot know whether its request was processed.

**What it includes.** Naturally idempotent methods (`GET`, `PUT`, `DELETE`) implemented so that they are; an idempotency key header for creating and action requests, stored with the result so that a repeated key returns the original outcome; a defined retention period for keys; rejection of a repeated key with a different request body; and documentation that tells consumers which operations they may retry and how. The same principle applies to asynchronous consumers (<a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>).

**Why it is needed.** Networks fail between the server’s commit and the client’s receipt of the response. Without idempotency, a retry creates a second order or a second charge. With it, retries become a safe, routine recovery mechanism.

<a id="sec_12_3_4"></a>

### 12.3.4 Concurrency Control in APIs

**Definition.** API concurrency control prevents two consumers from overwriting each other’s changes to the same resource, typically through conditional requests that carry the version the consumer last read.

**Purpose.** It extends the optimistic concurrency of the domain model (<a href="ch09-tactical-domain-modeling.md#sec-aggregates">Section 9.3</a>) to consumers who read a resource, change it and send it back, possibly minutes later.

**What it includes.** An entity tag (`ETag`) or version field in each representation; conditional updates using `If-Match` or a version in the body, rejected with `412 Precondition Failed` or `409 Conflict` when the resource has changed; guidance for consumers on how to reload and reapply their change; conditional reads with `If-None-Match` to save bandwidth; and consistent behavior across all updatable resources. For action resources, the domain’s own rules usually decide whether a late action is still valid.

**Why it is needed.** Without conditional requests, the last writer wins silently. A support agent and a customer editing the same delivery address overwrite each other, and neither is told.

**Example.** `POST /orders` requires an `Idempotency-Key` header; the Order service stores the key with the created order’s identifier for twenty-four hours. When the storefront times out and retries, it receives the same order. Errors use the problem details format with types such as `/errors/insufficient-stock`, which the storefront maps to a user message. Order lists use cursor pagination with a maximum of one hundred items per page.

<a id="sec_12_3_5"></a>

### 12.3.5 Long-Running Operations

**Definition.** A long-running operation is a request whose work takes longer than a client can reasonably wait on one connection. The API accepts the request, returns a reference to the work in progress and lets the client retrieve the outcome later by polling, by callback or by subscribing to an event.

**Purpose.** It keeps request latency bounded and resources free while slow work — payment authorization, document generation, imports — completes in the background, and it gives the client an explicit, queryable state instead of a timeout with an unknown outcome.

**What it includes.** An initial response of `202 Accepted` with a `Location` that points to either the target resource in a pending state or a dedicated operation resource (<a href="#sec_12_1_3">Section 12.1.3</a>). A status model with clear terminal states — succeeded, failed with a problem-details error, cancelled — and non-terminal states that the client can display. Guidance on polling, such as a `Retry-After` value, so that clients do not poll aggressively, and optional callbacks or events for consumers that prefer push. Idempotency of the initial request, so that a client that lost the `202` response can resubmit safely (<a href="#sec_12_3_3">Section 12.3.3</a>). Retention rules for operation resources, and cancellation where the business allows it. And consistency between the operation’s status and the target resource’s state, so that the two never disagree.

**Why it is needed.** Long-running work exposed as a synchronous call ties up threads and connections, fails at gateway timeouts and leaves clients unable to tell whether the work happened. Modeling the work as a resource turns an ambiguous failure into a state the client can query.

**Example.** `POST /v1/orders` returns `202 Accepted` with the order resource in `ACCEPTED`, a `Location` header and `Retry-After: 2`. The storefront polls with backoff; the mobile app subscribes to order status pushes through its backend for frontend. Both read the same order status, which moves to `PAYMENT_PENDING` while the payment is authorized and to `CONFIRMED` or `REJECTED` when the saga completes (<a href="ch15-distributed-workflows-resilience.md#sec-resilience-worked-example">Section 15.7</a>).

> [!WARNING]
>
> ### Common Pitfall
>
> Returning `200 OK` with an error in the body. The API reports failures inside successful responses, so gateways, monitors and client libraries treat failures as successes. Use status codes for their meaning and a standard error body.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a collection is paged.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Cursor-based | Large or frequently changing collections | Stable and efficient; no direct jump to page N |
> | Offset-based | Small, stable collections or user interfaces needing page numbers | Simple; slow and inconsistent at scale |
> | Asynchronous export | Very large extracts | Protects the API; consumers wait for a file |

<a id="sec-api-evolution"></a>

## 12.4 Evolution and Versioning

Every successful API changes. The goal is to change it without forcing consumers to change at the same time. <a href="#fig-12-4">Figure 12.4</a> shows the lifecycle of an API version.



<a id="fig-12-4"></a>

![API evolution: additive change, deprecation and retirement](../../assets/diagrams/rendered/ch12-evolution.png)

*Figure 12.4: API evolution: additive change, deprecation and retirement*



How an API evolves depends partly on whether it is managed as a product for other teams and partners. Product APIs carry longer deprecation periods and stricter compatibility promises than internal ones. The *Enterprise Architecture Handbook* covers API strategy and API products in [Section 12.3](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch12-enterprise-integration-and-api-strategy.md#sec-api-strategy).

<a id="sec_12_4_1"></a>

### 12.4.1 Compatible Change

**Definition.** A compatible change is a change to an API that existing consumers can ignore without failing.

**Purpose.** It lets the provider evolve the API continuously, without coordinating releases with consumers.

**What it includes.** Compatible changes: adding optional request fields, adding response fields, adding resources and operations, adding values to enumerations only where consumers were told to tolerate unknown values, and relaxing validation. Breaking changes: removing or renaming fields, changing types or formats, making optional fields required, changing semantics or default behavior, and tightening validation. Consumers are asked to be tolerant readers, ignoring unknown fields. Automated comparison of specifications in the build flags breaking changes before release.

**Why it is needed.** Most API changes can be compatible if designed that way. Teams that do not distinguish the two ship breaking changes accidentally and lose consumers’ trust.

<a id="sec_12_4_2"></a>

### 12.4.2 Versioning Strategies

**Definition.** Versioning is the mechanism by which an API offers more than one incompatible contract at the same time, so that consumers can migrate at their own pace.

**Purpose.** It makes unavoidable breaking changes manageable, by keeping the old contract available for a defined period.

**What it includes.** Version identification in the URL path, in a header or in the media type; major versions only for breaking changes, with compatible changes made within a version; a support policy stating how long each version is maintained; and implementation that keeps one internal model with adapters per version, rather than parallel copies of the whole component. Date-based or release-based versions are alternatives used by some public APIs.

**Why it is needed.** Without versioning, a breaking change forces all consumers to upgrade at once, which is impossible for external consumers. Without a policy, old versions accumulate indefinitely.

<a id="sec_12_4_3"></a>

### 12.4.3 Deprecation and Retirement

**Definition.** Deprecation announces that an API, version or element will be removed; retirement removes it after a notice period.

**Purpose.** It gives consumers time and information to migrate, and lets the provider eventually remove the cost of supporting old contracts.

**What it includes.** Announcement in documentation and in responses, for example through deprecation and sunset headers; usage measurement per consumer and per element, so that the provider knows who is affected; direct contact with significant consumers; migration guides; a notice period proportionate to the consumers’ ability to change, typically longer for external partners; and removal only when usage has reached zero or the notice has expired.

**Why it is needed.** APIs without a retirement path accumulate versions until maintaining them consumes the team. Retiring without measurement and notice breaks consumers and damages trust.

<a id="sec_12_4_4"></a>

### 12.4.4 Consumer-Driven Contract Testing

**Definition.** Consumer-driven contract testing verifies that a provider still satisfies the expectations its consumers have recorded, by running the consumers’ contracts against the provider in the provider’s build.

**Purpose.** It detects breaking changes before release, including changes that are compatible in theory but break a specific consumer’s assumptions.

**What it includes.** Each consumer records the requests it makes and the parts of the responses it relies on; contracts are published to a shared broker or repository; the provider’s pipeline verifies all current consumer contracts and fails on a violation; a compatibility matrix shows which versions of consumers and provider work together; and deployment checks that the version about to be released satisfies the consumers in production. Contracts complement specification diffing: the specification shows what changed, contracts show whom it affects.

**Why it is needed.** End-to-end test environments that bring all services together are slow and fragile, and still miss consumer-specific assumptions. Contract tests give each team fast, independent evidence that it will not break its consumers.

**Example.** The Order API added `estimatedDeliveryDate` to order representations as a compatible change within version 1. Splitting the single `address` field into structured fields was breaking, so version 2 was introduced, with version 1 mapped through an adapter. Usage metrics showed three partners on version 1; they were contacted, given six months’ notice, and the version was retired when the last partner migrated.

> [!WARNING]
>
> ### Common Pitfall
>
> A new major version for every change. The team increments the version for additive changes, and consumers face constant migrations for no reason. Make compatible changes within a version, and reserve new versions for breaking changes that cannot be avoided.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a breaking change is introduced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | New major version alongside the old | External or many consumers | Consumers migrate at their pace; two contracts to support |
> | Expand and contract within one version | Change can be staged as add, migrate, remove | No version proliferation; consumers must follow each step |
> | Coordinated change | Single internal consumer owned by the same team | Fast; only viable with very few, close consumers |

<a id="sec-api-specifications"></a>

## 12.5 Specifications and Developer Experience

An API is used through its documentation, tools and support as much as through its endpoints. <a href="#fig-12-5">Figure 12.5</a> shows a specification at the centre of the API lifecycle.



<a id="fig-12-5"></a>

![The API specification as the source for documentation, tests and code](../../assets/diagrams/rendered/ch12-specification.png)

*Figure 12.5: The API specification as the source for documentation, tests and code*



<a id="sec_12_5_1"></a>

### 12.5.1 Machine-Readable Specifications

**Definition.** A machine-readable API specification describes an API’s operations, messages, schemas, errors and security in a standard format, such as <span data-source="openapi-initiative-openapi-specification">OpenAPI</span> for HTTP APIs, <span data-source="asyncapi-spec">AsyncAPI</span> for asynchronous APIs, or the schema languages of RPC and query frameworks.

**Purpose.** It makes the contract explicit and usable by tools: for documentation, client generation, mock servers, validation, linting, compatibility checks and tests.

**What it includes.** A specification stored in version control with the code; a choice between design-first, where the specification is written and reviewed before implementation, and code-first, where it is generated from code; validation that the implementation matches the specification, through generated server stubs or contract tests; linting against the style guide; and breaking-change detection between versions.

A machine-readable specification also serves consumers that are programs driven by language models. When an operation is offered to a model as a tool, its description, parameters and error responses become part of the prompt, so they must state precisely what the operation does and what it refuses. Tool descriptions published through open protocols, such as the <span data-source="agentic-ai-foundation-2026-model-context-protocol">Model Context Protocol</span> (a labelled example), are then generated from or checked against the same specification rather than written by hand, and the authorization of each call stays in the API, never in the description (Sections <a href="#sec_12_6_1">12.6.1</a> and 25.1.4).

<a id="tbl-12-2"></a>



Table 12.2: API specification formats and current versions (December 2026)

| Format | Describes | Current version |
|:---|:---|:---|
| <span data-source="openapi-initiative-openapi-specification">OpenAPI</span> | HTTP APIs | 3.2, published in September 2025 |
| <span data-source="asyncapi-spec">AsyncAPI</span> | Message-driven and event APIs | 3.1 |
| <span data-source="arazzo-1-1">Arazzo</span> | Sequences of calls across OpenAPI and AsyncAPI descriptions | 1.1, published in May 2026 |
| GraphQL schema definition language | Query APIs | Part of the GraphQL specification |
| Protocol Buffers with gRPC service definitions | RPC APIs and messages | Editions in recent versions |
| JSON Schema | Data structures, used inside OpenAPI and AsyncAPI | Draft 2020-12 |
| TypeSpec, Smithy | Higher-level languages that generate OpenAPI and other formats | Open source |



The formats are standards, not products, and most organizations use several. OpenAPI covers request-response APIs over HTTP; AsyncAPI does the same for channels and messages (<a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a>). Arazzo describes workflows across several operations, which helps both human developers and agents that must call APIs in the right order. GraphQL and Protocol Buffers carry their own schema languages. TypeSpec and Smithy let teams write a compact description once and generate the others. The choice follows the API style of <a href="#sec-api-styles">Section 12.1</a>, and the specification lives in the repository with linting and breaking-change checks in the pipeline.

**Why it is needed.** Without a specification, the contract exists only in code and in consumers’ assumptions. Differences between documentation and behavior are found by consumers in production.

<a id="sec_12_5_2"></a>

### 12.5.2 Developer Experience

**Definition.** Developer experience is the ease with which a developer can discover, understand, try, integrate and operate against an API.

**Purpose.** It reduces the time to first successful call and the cost of support, and it determines whether consumers adopt the API at all.

**What it includes.** Reference documentation generated from the specification; guides for the main consumer goals; working examples in requests and responses; a sandbox environment with test data; a quick way to obtain credentials; client libraries or generated clients where they help; changelogs and deprecation notices; status pages; and a support channel. Measures include time to first call, support tickets per consumer and the share of consumers on current versions.

**Why it is needed.** An API that is hard to start with loses consumers to alternatives or generates support work that consumes the provider team. Developer experience is part of the design, not marketing.

<a id="sec_12_5_3"></a>

### 12.5.3 Design Reviews and Consumer Feedback

**Definition.** API design review is a structured review of a proposed API or change by peers and representative consumers, before implementation.

**Purpose.** It catches usability, consistency and evolvability problems while they are cheap to fix, and it involves consumers in the contract that will bind them.

**What it includes.** Review of the specification against consumer goals, the style guide, error and pagination conventions, security requirements and evolution rules; a mock server so that consumers can try the design; a short feedback period; and recording of decisions and open questions. Reviews are lightweight for internal APIs and more formal for public ones.

**Why it is needed.** API mistakes become permanent once consumers depend on them. A few hours of review before implementation avoids years of supporting an awkward contract.

**Example.** The Order API is designed first in an <span data-source="openapi-initiative-openapi-specification">OpenAPI</span> specification reviewed with the storefront and partner teams against a mock server. The build lints it, checks for breaking changes against the published version and runs contract tests. The developer portal publishes the reference, three guides and a sandbox with seeded orders. Time to first successful partner call fell from two days to under an hour after the sandbox was introduced.

> [!WARNING]
>
> ### Common Pitfall
>
> Documentation written after the fact. The API is built, then documented by hand, and the documentation drifts with every change. Generate the reference from a specification that is validated against the implementation in every build.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how the specification and the implementation are kept in step.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Design-first, implementation validated against it | Public or cross-team APIs; consumer review matters | Reviewed contract before code; tooling to validate |
> | Code-first, specification generated | Internal APIs; fast iteration | Little duplication; design shaped by code |
> | Hand-written documentation | Never as the only source | Drifts from reality |

<a id="sec-api-security"></a>

## 12.6 API Security Design

APIs are the main attack surface of modern systems. Their security must be designed into each operation, not added at the perimeter. <a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a> covers secure design in general; the *Solutions Architecture Handbook* covers identity and trust across systems in its [Chapter 13](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md). <a href="#fig-12-6">Figure 12.6</a> shows the security controls along an API request.



<a id="fig-12-6"></a>

![Security controls along an API request](../../assets/diagrams/rendered/ch12-security.png)

*Figure 12.6: Security controls along an API request*



<a id="sec_12_6_1"></a>

### 12.6.1 Authentication and Authorization

**Definition.** API authentication establishes who is calling; API authorization decides whether that caller may perform this operation on this specific object.

**Purpose.** It ensures that each request acts only on data and operations the caller is entitled to, which is the most frequently violated property in API security.

**What it includes.** Token-based authentication for users and services, using standard protocols for delegated authorization; validation of tokens at the API, including signature, issuer, audience and expiry; scopes or roles for coarse permissions; object-level authorization in the component that owns the data, checking that the caller may access the specific order or account requested; function-level authorization for administrative operations; and propagation of the caller’s identity to downstream calls where needed (Madden). Broken object-level authorization, where an attacker changes an identifier in the URL to access another user’s data, leads the <span data-source="owasp-api-security-top-10-2023">OWASP API Security Top 10</span> list.

**Why it is needed.** Gateway-level checks confirm that a caller is authenticated, not that it may access order 12345. Object-level checks in the component are the only reliable defense.

<a id="sec_12_6_2"></a>

### 12.6.2 Input, Output and Resource Protection

**Definition.** Input, output and resource protection limit what an API accepts, what it reveals and how much it can be made to consume.

**Purpose.** It defends against injection, data exposure and abuse that exhausts resources or exploits business flows.

**What it includes.** Schema validation of requests, rejecting unknown or malformed fields; protection against mass assignment by mapping only allowed fields from requests to the model; responses that contain only fields the caller may see, rather than filtering on the client; limits on request size, page size and query complexity; rate limits and quotas per caller; protection of sensitive business flows, such as checkout or account creation, against automated abuse; and transport encryption everywhere.

**Why it is needed.** Many API breaches expose data that the API returned and the client merely did not display, or accept fields the developer did not intend to be writable. Explicit allow-lists and limits close these gaps.

<a id="sec_12_6_3"></a>

### 12.6.3 Monitoring and Inventory

**Definition.** API monitoring records and analyzes API usage for security and reliability; API inventory is the up-to-date list of all APIs, versions and endpoints exposed.

**Purpose.** It detects abuse and anomalies, and it prevents forgotten endpoints from remaining exposed and unpatched.

**What it includes.** Structured access logs with caller identity, operation, object identifiers and outcome, protected and retained according to policy; alerts on unusual patterns, such as many authorization failures or enumeration of identifiers; an inventory generated from specifications and gateway configuration, with owners; and removal of deprecated and test endpoints from production. Improper inventory management is itself one of the OWASP API risks.

**Why it is needed.** Attacks on APIs often look like normal traffic until patterns are analyzed. Old, undocumented endpoints are a frequent entry point because nobody remembers to protect them.

<a id="sec_12_6_4"></a>

### 12.6.4 Service-to-Service Authentication

**Definition.** Service-to-service authentication establishes the identity of a calling component, as opposed to the user on whose behalf it may act.

**Purpose.** It ensures that only known components can call internal APIs, and it allows authorization rules that combine the calling service and the end user.

**What it includes.** Workload identities issued by the platform, rather than shared static keys; mutual TLS or signed tokens for each call; short-lived credentials rotated automatically; propagation of the end user’s identity, or a token exchanged for a narrower one, when the downstream decision depends on the user; and authorization policies that state which services may call which operations. Secrets are never stored in code or images (<a href="ch03-quality-attribute-tactics.md#sec-security-tactics">Section 3.5</a>).

**Why it is needed.** Internal networks are not trusted boundaries: a single compromised component can reach every internal API that relies on network location alone. Service identity turns every call into an authenticated, authorizable request.

**Example.** The Order API validates tokens at the adapter, then the `GetOrder` use case checks that the order belongs to the caller’s customer identifier or that the caller has a support role. Requests are validated against the specification; unknown fields are rejected. Responses use separate representations for customers and support staff. Rate limits apply per customer and per partner. Alerts fire when one caller receives more than fifty authorization failures in a minute, which detected and blocked an enumeration attempt in the first month.

> [!WARNING]
>
> ### Common Pitfall
>
> Trusting identifiers from the client. The API returns any order whose identifier appears in the URL, because “the user can only see their own orders in the app”. Attackers do not use the app. Check object-level authorization on every request.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where API security controls are enforced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Gateway for coarse controls, component for object-level | Default for most APIs | Defense in depth; two places to configure |
> | Component only | Internal APIs without a gateway | Complete control; each component implements common controls |
> | Gateway only | Never for data-owning operations | Simple; object-level access unprotected |

<a id="sec-api-worked-example"></a>

## 12.7 Worked Example — Designing the Order API

*In practice:* The rebuild of the checkout required a new Order API for the web storefront, the mobile app and three logistics partners. The old API had grown endpoint by endpoint over eight years.

**Consumer goals.** Workshops with each consumer produced nine goals, including “place an order and know its outcome”, “show a customer’s order history”, “cancel before shipment” and “retrieve shipped orders since a time”. Each goal was mapped to operations, with the number of calls it required.

**Design.** <a href="#tbl-12-3">Table 12.3</a> summarizes the main design decisions.

<a id="tbl-12-3"></a>



Table 12.3: Design decisions for the Order API

| Concern | Decision |
|:---|:---|
| Style | Resource-oriented for storefront and partners; query API for mobile account screens; events for changes |
| Actions | Action resources for cancellation and for retrying a payment that failed for a technical reason; a decline is final |
| Errors | Problem details with stable types; no internal codes |
| Pagination | Cursor-based, maximum 100 items |
| Idempotency | `Idempotency-Key` required on all `POST` requests; stored 24 hours |
| Versioning | Major version in path; compatible changes within a version; six-month notice for retirement |
| Specification | Design-first <span data-source="openapi-initiative-openapi-specification">OpenAPI</span>, linted and diffed in the build; contract tests per consumer |
| Security | Token validation at adapter; object-level checks in use cases; per-caller rate limits |



**Asynchronous and bulk work.** Two consumer goals needed more than single synchronous calls. “Place an order and know its outcome” became a long-running operation: order creation returns `202 Accepted` with the order in a pending state and a polling hint, and the mobile app receives status pushes (<a href="#sec_12_3_5">Section 12.3.5</a>). “Update tracking for many shipments” became a bulk operation of up to 500 items with per-item results and an asynchronous job for larger uploads (<a href="#sec_12_2_5">Section 12.2.5</a>); the partner whose nightly loop had made 40,000 calls now makes about eighty.

**Validation.** Each consumer team built a prototype against the mock server before implementation. The partner team found that tracking numbers were missing from the shipped-orders representation, which was added before any code was written.

**Operation.** After launch, the team monitored usage per consumer and per operation. The mobile app’s query API showed a few expensive queries that fetched order history with all lines for two years; the team added a cost limit and a default date range, communicated in the changelog, which cut the query’s database load by an order of magnitude without breaking the app.

**One call in detail.** The team wrote out the main exchange in the specification’s examples, so that every consumer saw the same shape. The storefront’s backend for frontend sends `POST /v1/orders` with the cart identifier, the delivery address and the payment-method token, an `Idempotency-Key` header and the customer’s token. The API answers `202 Accepted` with a `Location` header pointing to `/v1/orders/{orderId}`, a body containing the order identifier, the customer-facing order number, the status `ACCEPTED` and a `Retry-After` hint of two seconds. A repeated request with the same key returns the same response without creating a second order; the same key with a different body returns `422` with a problem details type for a key conflict. When the stock for a line is no longer available, the API returns `409` with a problem type for out-of-stock items and the affected line identifiers, so that the client can offer the customer a choice.

**Alternatives considered.** Three styles were evaluated for the API as a whole. A single query API for all consumers was attractive for the storefront team, but partners needed stable, cacheable resources and simple authorization per operation, and the team did not want query cost limits on the order-placement path. A remote-procedure style with operations such as `placeOrder` and `cancelOrder` matched the use cases closely but gave partners no standard way to page or cache, and made the API harder to evolve without versions. The chosen design is resource-oriented for the shared contract, with a query API only for the mobile account screens, where screens vary often and the team owns the client.

**Service levels.** The API’s published objectives were set from the reference scenario: order placement answers within 2 seconds for 99 percent of requests at 500 per second, and reads of a single order within 300 milliseconds. Each partner has a rate limit of 50 requests per second, and the bulk tracking operation counts as one request. The objectives, limits and retirement notice are part of the specification, so that a consumer can read in one place what the API promises and what it expects in return.

**Result.** All nine goals required at most two calls, compared with up to six in the old API. In the first year, the API received eleven compatible changes and no breaking change. Support tickets about the API fell by two thirds.

> [!NOTE]
>
> ### Review Checklist — API Design
>
> - The API style fits each interaction, and the choice is recorded.
> - Resources and operations are derived from consumer goals and named in the domain language.
> - Errors use standard status codes and a machine-readable body with stable types.
> - Collections are paged with stable cursors, and creating operations are idempotent.
> - Changes are compatible by default; breaking changes get a new version and a retirement plan.
> - A machine-readable specification is the source of documentation and is validated in the build.
> - Every operation checks authentication, function-level and object-level authorization in the owning component.
> - Long-running work returns a queryable resource with clear terminal states, and bulk operations report per-item results.

*Developed as a case:* [The Order API and its events](https://cesarcastrocuba.github.io/docforge-software-architecture/site/order-api/index.html).

<a id="sec_12_8"></a>

## 12.8 Chapter Review

<a id="sec_12_8_1"></a>

### 12.8.1 Key Takeaways

- Choose the API style from the interactions it must serve: resources for stable, cacheable access; RPC for actions; queries for flexible reads; asynchronous APIs for events and long work.
- Design operations from consumer goals in the domain’s language, and keep a style guide so that every API in the system behaves the same way.
- Most consumer problems come from errors, large results and retries; standardize error formats, page with cursors and make unsafe operations idempotent.
- Evolve an API without forcing consumers to change at the same time: prefer compatible change, version only for breaking change, and retire old versions on a published schedule.
- A machine-readable specification sits at the centre of the API lifecycle; consumer-driven contract tests keep the implementation honest.
- Design security into each operation: coarse controls at the gateway, object-level authorization in the component that owns the data.

<a id="sec_12_8_2"></a>

### 12.8.2 Review Questions

1.  Why should an API be designed from consumer goals rather than from the provider’s data model (<a href="#sec-resource-modeling">Section 12.2</a>)?
2.  How does an idempotency key make a retried order creation safe, and what must the provider store to honour it (<a href="#sec-api-errors-idempotency">Section 12.3</a>)?
3.  When would you introduce a new major version, and when is expand and contract within one version enough (<a href="#sec-api-evolution">Section 12.4</a>)?
4.  Why does object-level authorization belong in the owning component rather than only at the gateway (<a href="#sec-api-security">Section 12.6</a>)?
5.  In <a href="#sec-api-worked-example">Section 12.7</a>, how was “place an order and know its outcome” designed as a long-running operation, and what did consumer prototypes against the mock server reveal before any code was written?

<a id="sec_12_9"></a>

## 12.9 Further Reading

<!-- library:further-reading ch12 -->

- Lauret, A. *The Design of Web APIs*, 2nd ed. Manning, 2025. Designing APIs from consumer goals, resource modeling, errors and evolution.
- Madden, N. *API Security in Action*. Manning, 2020. Authentication, authorization, tokens and capability-based security for APIs.
- OWASP Foundation. *OWASP API Security Top 10 2023*. OWASP, 2023. The most critical API security risks.
- Jacobson, D., Brail, G. and Woods, D. *APIs: A Strategy Guide*. O’Reilly, 2011. APIs as products and their business context.
- IETF. RFC 9457, *Problem Details for HTTP APIs*, 2023. A standard error format.
- Zimmermann, O., Stocker, M., Lübke, D., Zdun, U. and Pautasso, C. *Patterns for API Design: Simplifying Integration with Loosely Coupled Message Exchanges*. Addison-Wesley, 2023. A pattern language for API roles, message structure, quality and evolution.
- OpenAPI Initiative. *OpenAPI Specification 3.2.0*. September 2025.
- OpenAPI Initiative. *Arazzo Specification 1.1.0*. 2026.

<!-- /library -->

- *Solutions Architecture Handbook*, [Section 10.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch10-integration-architecture.md#sec_10_2) and [Chapter 13](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch13-security-architecture.md): integration contracts and security across systems.
- Section 12.6 in the security trilogy: *Security Architecture Handbook*, [Chapter 17, Application and API Security Architecture](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch17-application-and-api-security.md#sec-application-api-security).

---

← [11. Decomposition and Service Granularity](ch11-decomposition.md) · [Contents](../../README.md) · [13. Client and Front-End Architecture](ch13-front-end-architecture.md) →
