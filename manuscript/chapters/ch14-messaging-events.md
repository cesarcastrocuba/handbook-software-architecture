← [13. Client and Front-End Architecture](ch13-front-end-architecture.md) · [Contents](../../README.md) · [15. Distributed Workflows and Resilience](ch15-distributed-workflows-resilience.md) →

<a id="sec-messaging-events"></a>

# 14. Messaging and Event-Driven Design

Messaging lets components communicate without waiting for each other. It decouples them in time and, when designed well, in knowledge: a publisher need not know who reacts to what it publishes. It also brings its own design problems: what a message should mean and contain, how it travels, in what order it arrives, how many times, and how its format changes over years. This chapter covers messages, commands and events, the core messaging patterns, the forms of event-driven communication, event streams and stream processing, schemas and their evolution, and delivery semantics with idempotent consumers. <a href="ch04-architectural-styles.md#sec-event-driven-space-based">Section 4.5</a> introduced the event-driven style; the *Solutions Architecture Handbook* covers integration across systems in its [Chapter 10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch10-integration-architecture.md). This chapter covers the design of messages and their producers and consumers inside and between a system’s components.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A component will publish or consume messages for the first time, and the team is choosing their form.
> - Consumers process messages twice, out of order or not at all, and the causes are unclear.
> - Event schemas change and break consumers.
> - The team is considering event streams or stream processing for a new capability.

> [!TIP]
>
> ### Key Takeaway
>
> Decide what each message means before deciding how it travels: a command asks, an event tells. Design events as facts in the publisher’s published language, choose between notification and state transfer deliberately, assume at-least-once delivery and make every consumer idempotent, and evolve schemas compatibly with a registry that checks every change.

<a id="sec-messages-commands-events"></a>

## 14.1 Messages, Commands and Events

Not all messages mean the same thing. The intent of a message decides who owns its schema, how many receivers it has and how coupled the sender is to them. <a href="#fig-14-1">Figure 14.1</a> contrasts commands, events and queries.



<a id="fig-14-1"></a>

![Commands, events and queries: intent, direction and ownership](../../assets/diagrams/rendered/ch14-message-kinds.png)

*Figure 14.1: Commands, events and queries: intent, direction and ownership*



<a id="sec_14_1_1"></a>

### 14.1.1 Kinds of Message

**Definition.** A message is a unit of data sent through a messaging channel. By intent, a command asks a specific receiver to do something; an event announces that something has happened; a query asks for information and expects a reply (Hohpe and Woolf).

**Purpose.** Distinguishing the kinds makes the coupling between sender and receiver explicit and guides naming, schema ownership and error handling.

**What it includes.** Commands, named in the imperative, such as `ReserveStock`, sent to one logical receiver that owns the schema and may reject the request. Events, named in the past tense, such as `OrderConfirmed`, published by the owner of the fact to any number of subscribers, who cannot reject what has already happened. Queries, used asynchronously only when the reply can arrive later, otherwise better served by a synchronous API. Each message has an envelope with identifiers, timestamps, correlation and causation identifiers, type and version, and a body.

**Why it is needed.** Messages with unclear intent cause confusion about who must act, who owns the format and what happens on failure. A disguised command published as an event couples the publisher to a consumer it claims not to know.

<a id="sec_14_1_2"></a>

### 14.1.2 Choosing Between Commands and Events

**Definition.** Choosing between commands and events means deciding, for an interaction, whether the sender should tell a specific receiver what to do or announce a fact and let receivers decide.

**Purpose.** It sets the direction of dependency and therefore which side changes when the other evolves.

**What it includes.** Commands when the sender owns the decision and needs a specific outcome from a specific receiver, such as an orchestrator asking Payment to authorize; events when the sender does not need to know who reacts, such as Ordering announcing a confirmed order to Fulfilment, Notification and Loyalty; and replies or result events for commands that complete asynchronously. In orchestrated workflows commands dominate; in choreographed workflows events dominate (<a href="ch04-architectural-styles.md#sec-event-driven-space-based">Section 4.5</a> and <a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>).

**Why it is needed.** Using events where commands are meant hides responsibility: if nobody subscribes, the action silently never happens. Using commands where events are meant forces the sender to know and call every interested receiver.

<a id="sec_14_1_3"></a>

### 14.1.3 Message Metadata and Tracing

**Definition.** Message metadata is the information carried with each message about its identity, origin, timing, type and relationship to other messages.

**Purpose.** It makes messages traceable, deduplicable and interpretable without opening the body, and it lets operators follow a business flow across asynchronous hops.

**What it includes.** A unique message identifier, used for deduplication; the time the fact occurred and the time it was published; the source component; type and schema version; a correlation identifier shared by all messages in one business flow; a causation identifier naming the message that caused this one; tracing context propagated in a standard format so that distributed traces continue across the broker (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a>); and, where needed, a partition key. Metadata conventions are part of the organization’s messaging style guide, like the API style guide of <a href="ch12-api-design.md#sec-resource-modeling">Section 12.2</a>.

**Why it is needed.** Without consistent metadata, duplicate detection is impossible, and an incident that spans several asynchronous steps cannot be reconstructed. Operators then guess at causes in a system designed to be loosely coupled.

<a id="sec_14_1_4"></a>

### 14.1.4 Message Size and Payload Design

**Definition.** Payload design is the choice of how much data a message carries, how it is structured and whether large content travels inside the message or is referenced from it.

**Purpose.** It balances self-sufficiency of consumers against broker limits, network cost and the exposure of data that consumers should not see.

**What it includes.** A small envelope with metadata and a body shaped for the consumer’s needs rather than mirroring the producer’s tables; references to large objects, such as documents or images, stored elsewhere and fetched on demand (the claim check pattern of Hohpe and Woolf); explicit decisions about personal and sensitive data, which may need to be minimized, tokenized or encrypted at field level (<a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a>); limits on message size agreed with the platform team; and compression where volumes justify it. Payload shape is a contract, so it follows the same review as an API resource (<a href="ch12-api-design.md#sec-resource-modeling">Section 12.2</a>).

**Why it is needed.** Oversized messages slow brokers and fail at limits nobody remembered, while thin messages push every consumer into synchronous callbacks. Sensitive data copied into a widely consumed event spreads to every subscriber and every retained log segment, where it is hard to erase.

**Example.** In the checkout, the payment orchestrator in Ordering sends the command `AuthorizePayment` to Payment, which replies with the event `PaymentAuthorized` or `PaymentFailed`. Ordering publishes `OrderConfirmed` as an event for any subscriber. Every message carries a message identifier, correlation identifier set when the customer clicked “place order”, causation identifier and trace context, so a single trace shows the order’s whole journey across six components.

<a id="sec_14_1_5"></a>

### 14.1.5 Testing Message-Driven Code

**Definition.** Testing message-driven code means verifying producers, consumers and the flows between them at the right levels: the handler’s logic in isolation, its integration with the real broker client, the message contract between producer and consumer, and a few asynchronous flows end to end.

**Purpose.** Asynchronous code is hard to test with the techniques used for request–response code, because outcomes appear later, in another component, and failure modes such as duplicates, reordering and poison messages rarely occur in a happy-path test. A deliberate test structure makes those behaviours testable and fast.

**What it includes.** Handlers written as plain functions or use cases that receive a message object, so that their logic is unit-tested without a broker. Adapter tests that publish and consume through a real broker started in a container, checking serialization, headers, acknowledgement and retry configuration (<a href="ch16-testable-architecture.md#sec_16_4_1">Section 16.4.1</a>). Contract tests between producer and consumers on the message schema, run in both builds (<a href="#sec_14_5_4">Section 14.5.4</a>). Tests that deliver the same message twice, deliver messages out of order and deliver a malformed message, asserting idempotency, ordering rules and dead-lettering (<a href="#sec-delivery-semantics">Section 14.6</a>). For flows across components, tests that wait on an observable outcome — a database state, an emitted event — with a bounded polling assertion rather than a fixed sleep. And trace identifiers in test messages, so that a failing asynchronous test can be followed through logs.

**Why it is needed.** Message-driven systems are often tested only end to end, with fixed waits that make suites slow and flaky. The failures that matter most in production — duplicates and reordering — are then never exercised, because the test environment delivers each message exactly once and in order.

**Example.** Loyalty’s `OrderConfirmed` handler has unit tests for points calculation, an adapter test against a containerized broker, a contract test against Ordering’s published schema and a shared fixture that delivers every message twice and in reverse order. The fixture found the duplicate-notification defect described in <a href="../appendices/appendix-a-worked-cases.md#sec_a_4">Appendix A.4</a> when it was later applied to Notification.

> [!WARNING]
>
> ### Common Pitfall
>
> Commands disguised as events. A service publishes `SendWelcomeEmail` to a topic “so that anyone can listen”. In practice one consumer must act, the publisher depends on it, and nobody notices when it stops subscribing. Send commands to an owning receiver, and publish events only for facts.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the intent of an asynchronous interaction.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Command to an owning receiver | Sender needs a specific action and outcome | Clear responsibility; sender coupled to the receiver’s interface |
> | Event to any subscribers | Sender announces a fact; reactions vary and grow | Loose coupling; nobody is obliged to react |
> | Synchronous request instead | Sender needs the answer to proceed now | Simple flow; temporal coupling |

<a id="sec-messaging-patterns"></a>

## 14.2 Messaging Patterns

Messaging systems are built from a small set of channel and endpoint patterns, catalogued by Hohpe and Woolf in *Enterprise Integration Patterns*. <a href="#fig-14-2">Figure 14.2</a> shows the patterns most used inside a system.



<a id="fig-14-2"></a>

![Core messaging patterns: channels, routing and endpoints](../../assets/diagrams/rendered/ch14-patterns.png)

*Figure 14.2: Core messaging patterns: channels, routing and endpoints*



<a id="sec_14_2_1"></a>

### 14.2.1 Channels: Point-to-Point and Publish–Subscribe

**Definition.** A point-to-point channel delivers each message to exactly one of its consumers; a publish–subscribe channel delivers each message to every subscriber.

**Purpose.** The channel type expresses whether work is to be done once or a fact is to be known by many.

**What it includes.** Queues as point-to-point channels for commands and work distribution, where several competing consumers share the load; topics as publish–subscribe channels for events, where each subscribing component receives its own copy, usually through its own subscription or consumer group; dead-letter channels for messages that cannot be processed; and naming conventions that show the owner and the message type, such as `ordering.order-events` or `payment.commands`.

**Why it is needed.** Using a queue for an event means only one interested component receives it; using a topic for a command means it may be executed several times. The channel type must match the intent.

<a id="sec_14_2_2"></a>

### 14.2.2 Routing, Transformation and Aggregation

**Definition.** Routing patterns decide where a message goes; transformation patterns change its format or content; aggregation patterns combine several messages into one.

**Purpose.** They let components exchange messages without agreeing on every detail, and let flows be assembled from simple steps.

**What it includes.** Content-based routers that direct messages by their content; message filters that drop messages a consumer does not need; translators that convert between formats, as in an anti-corruption layer (<a href="ch09-tactical-domain-modeling.md#sec-anti-corruption">Section 9.6</a>); content enrichers that add data from another source; splitters that turn one message into several; aggregators that collect related messages until a completion condition; and the decision whether such logic lives in the broker, in a dedicated integration component, or in the consuming service. Keeping business rules out of the broker is the usual rule (“smart endpoints, dumb pipes”).

**Why it is needed.** Without these patterns, every producer adapts its messages to every consumer, or every consumer contains translation code for every producer. Named patterns place that work deliberately.

<a id="sec_14_2_3"></a>

### 14.2.3 Messaging Endpoints and Error Handling

**Definition.** Messaging endpoints connect application code to channels: producers through messaging gateways, consumers through polling or event-driven consumers and service activators (<a href="ch07-design-patterns.md#sec-distribution-patterns">Section 7.5</a>). Error handling defines what happens when a message cannot be processed.

**Purpose.** Endpoints keep messaging technology out of the domain code; error handling keeps one bad message from blocking a channel or being silently lost.

**What it includes.** A messaging gateway port in the domain or application layer, with an adapter for the broker; consumers that deserialize, validate and dispatch to application services; retries with backoff for transient errors; a dead-letter channel after a bounded number of attempts, with alerting and a documented procedure for inspecting, fixing and replaying; poison-message detection; and consumer concurrency limits that protect downstream resources.

**Why it is needed.** Messaging failures are invisible by default: a consumer that fails repeatedly may block a partition or drop messages without anyone noticing. Explicit endpoints and error paths make failures visible and recoverable.

<a id="sec_14_2_4"></a>

### 14.2.4 Request–Reply over Messaging

**Definition.** Request–reply over messaging is a conversation in which a requester sends a message and expects a correlated reply on a reply channel, while remaining free to do other work in between.

**Purpose.** It gives asynchronous, buffered communication to interactions that still need an answer, such as a long-running pricing or scoring calculation.

**What it includes.** A reply channel named in the request, either per requester or shared and filtered by correlation identifier; a correlation identifier that the replier copies into the reply; a timeout after which the requester treats the request as failed or unknown; handling of late replies that arrive after the timeout; and state kept by the requester so that a reply can be matched to its context after a restart. The pattern is often wrapped behind a callback or a polling resource when the original caller is a synchronous client (<a href="ch12-api-design.md#sec-api-styles">Section 12.1</a>).

**Why it is needed.** Teams sometimes hide synchronous request–response behind a broker and believe they have decoupled the services. Unless timeouts, late replies and requester restarts are designed, the result has all the coupling of a remote call plus the opacity of a queue.

**Example.** Payment receives commands on the queue `payment.commands`, consumed by three competing instances. Ordering publishes order events on the topic `ordering.order-events`, to which Fulfilment, Notification, Loyalty and Analytics each subscribe with their own consumer group. Notification uses a message filter to ignore orders for business customers, which have their own channel. Messages that fail five times go to a dead-letter queue, which pages the owning team and can be replayed after a fix.

> [!WARNING]
>
> ### Common Pitfall
>
> Business logic in the broker. Routing rules, transformations and enrichment with business meaning are configured in the messaging infrastructure, where they are hard to test, version and find. Keep the broker for transport, and put business decisions in services with tests.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide what happens to a message that keeps failing.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Bounded retries, then dead-letter with alert | Default for business messages | Channel keeps flowing; failed messages need a replay procedure |
> | Retry until success, blocking the partition | Strict ordering where skipping breaks correctness | Order preserved; one bad message stops all behind it |
> | Log and discard | Messages with no business value if lost, such as some telemetry | Simple; data loss accepted |

<a id="sec-event-forms"></a>

## 14.3 Event Notification, State Transfer and Sourcing

Events can carry very different amounts of information, and that choice shapes how consumers depend on the publisher. <a href="#fig-14-3">Figure 14.3</a> compares the three main forms.



<a id="fig-14-3"></a>

![Event notification, event-carried state transfer and event sourcing](../../assets/diagrams/rendered/ch14-event-forms.png)

*Figure 14.3: Event notification, event-carried state transfer and event sourcing*



<a id="sec_14_3_1"></a>

### 14.3.1 Event Notification

**Definition.** An event notification tells consumers that something happened and identifies what, with little or no further data, so that consumers that need details ask the publisher.

**Purpose.** It keeps events small and stable, keeps data in its owner, and lets consumers fetch exactly what they need at the time they need it.

**What it includes.** An event with type, identifiers and a timestamp, such as “order 123 confirmed”; a query API on the publisher for consumers that need more; the consequence that consumers depend at run time on the publisher’s availability and that the data they fetch may have changed since the event; and load on the publisher proportional to the number of consumers that call back.

**Why it is needed.** Notifications are the simplest way to decouple the timing of reactions while keeping a single source of truth. They suit cases where few consumers need details or where details must be current at the time of use.

<a id="sec_14_3_2"></a>

### 14.3.2 Event-Carried State Transfer

**Definition.** Event-carried state transfer includes in each event the data consumers need, so that they can act, or maintain a local copy, without calling the publisher.

**Purpose.** It removes runtime dependencies between consumers and the publisher, improving availability and performance, at the cost of larger events and replicated data.

**What it includes.** Events with the relevant state, either the changed fields or a full snapshot of the entity; consumers that maintain local read models (<a href="ch10-data-design.md#sec-cqrs">Section 10.4</a>); a decision between delta events and snapshot events, where snapshots are simpler for consumers and tolerate lost or reordered events better; compacted streams that keep the latest snapshot per key; and care to include only data the publisher is willing to treat as a contract, excluding internal and sensitive fields.

**Why it is needed.** When many consumers call back after every notification, the publisher becomes a bottleneck and a single point of failure. Carrying state lets consumers stay available when the publisher is not.

<a id="sec_14_3_3"></a>

### 14.3.3 Event Sourcing and Integration Events

**Definition.** Event sourcing uses events as the system of record inside one context (<a href="ch10-data-design.md#sec-event-sourcing">Section 10.5</a>); integration events are the events a context publishes to others. The two are related but distinct.

**Purpose.** Keeping them distinct lets a context use fine-grained, internal events for its own persistence while publishing a stable, deliberate set of events to the outside.

**What it includes.** Internal events that may change with the model; a translation step that publishes selected integration events in the published language (<a href="ch09-tactical-domain-modeling.md#sec-domain-events">Section 9.5</a>); separate schemas, versioning and retention for the two; and the rule that consumers in other contexts never read another context’s event store directly. A context that is not event-sourced can still publish integration events through an outbox.

**Why it is needed.** Exposing an event store to other contexts makes every internal model change a breaking change for them, and gives them access to data they should not see. Separation protects both the model and the consumers.

<a id="sec_14_3_4"></a>

### 14.3.4 Domain Events Versus Integration Events

**Definition.** A domain event is a fact meaningful inside one bounded context, raised by its model (<a href="ch09-tactical-domain-modeling.md#sec-domain-events">Section 9.5</a>). An integration event is a fact deliberately published across context boundaries as part of a contract.

**Purpose.** Separating the two lets a context refactor its internal events freely while keeping the events other teams depend on stable.

**What it includes.** Internal domain events handled in process or within the context’s own messaging; a translation step that maps selected domain events into integration events, often in the same transaction through an outbox (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>); integration events expressed in the published language of the context (<a href="ch08-strategic-ddd.md#sec-context-mapping">Section 8.4</a>), free of internal identifiers and enumerations; and ownership of integration event schemas by the producing team, reviewed like any public contract.

**Why it is needed.** Publishing every internal event externally freezes the domain model, because each rename breaks a consumer somewhere. Publishing nothing forces consumers to call back for every change. A small, curated set of integration events gives both autonomy and integration.

The three forms of event differ in what they carry and in the coupling they create.

<a id="tbl-14-1"></a>



Table 14.1: Forms of event compared

| Form | Content | Consumer needs the publisher? | Coupling | Main risk |
|:---|:---|:---|:---|:---|
| Event notification | That something happened, with an identifier | Yes, to fetch details | Low on schema, high at run time | Bursts of callbacks to the publisher |
| Event-carried state transfer | The data consumers need | No | Higher on schema | Large events and stale copies |
| Event sourcing | Every change, as the system of record | Not applicable: internal to one context | Internal only | Leaking internal events as integration events |



**Example.** Ordering publishes `order.confirmed.v1` as event-carried state transfer, with lines, totals and delivery address, because Fulfilment, Notification and Loyalty each need those details and must keep working if Ordering is briefly unavailable. Catalogue publishes `product.changed.v1` as a snapshot of the public product data on a compacted stream, so that new consumers can build their copy from the stream alone. Payment’s internal event-sourced ledger is never exposed; it publishes only `payment.authorized.v1` and `payment.rejected.v1`.

> [!WARNING]
>
> ### Common Pitfall
>
> Fat events with everything. Events carry the whole internal entity, including internal flags and personal data that no consumer needs. Every internal change becomes a contract change, and personal data spreads to every consumer. Include what consumers need, defined as a contract, and nothing more.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how much state an event carries.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Notification only | Few consumers need details, or details must be current | Small, stable events; consumers call back and depend on the publisher |
> | Delta state | Consumers apply changes to their own copies | Compact; consumers must handle order and gaps |
> | Full snapshot | Many consumers maintain copies; resilience matters | Simple, robust consumers; larger events and more data shared |

<a id="sec-event-streams"></a>

## 14.4 Event Streams and Stream Processing

Some messaging systems are queues that delete messages once consumed; others are logs that retain events for replay. Logs enable stream processing: continuous computation over events as they arrive. <a href="#fig-14-4">Figure 14.4</a> shows a stream with consumers at different positions.



<a id="fig-14-4"></a>

![A partitioned event log with consumers at independent positions](../../assets/diagrams/rendered/ch14-streams.png)

*Figure 14.4: A partitioned event log with consumers at independent positions*



An event stream published by one system often joins a shared enterprise backbone, with its own rules for topic ownership, retention and access. The *Enterprise Architecture Handbook* covers the event and streaming backbone in [Section 12.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch12-enterprise-integration-and-api-strategy.md#sec-event-backbone).

<a id="sec_14_4_1"></a>

### 14.4.1 Logs, Partitions and Retention

**Definition.** An event stream, or log, is an append-only, ordered, durable sequence of events that consumers read at their own pace by tracking their position, or offset; partitions divide a stream for parallelism, with order guaranteed only within a partition (Kreps).

**Purpose.** It lets many consumers read the same events independently, lets new consumers start from the beginning, and lets existing consumers replay after a defect, which queues cannot do.

**What it includes.** A partition key that groups events that must stay in order, typically the entity identifier, such as the order identifier; a number of partitions that sets the maximum consumer parallelism; retention by time or size, or compaction that keeps the latest event per key; consumer groups that divide partitions among instances; and offset management, committed after processing to avoid loss.

<a id="tbl-14-2"></a>



Table 14.2: Market examples of message brokers and event streaming platforms (December 2026)

| Kind | Open source | Cloud services |
|:---|:---|:---|
| Queue brokers | <span data-product="activemq-artemis">Apache Artemis</span>, <span data-product="rabbitmq">RabbitMQ</span> | <span data-product="amazon-sqs">Amazon SQS</span> and <span data-product="amazon-sns">SNS</span>, <span data-product="azure-service-bus">Azure Service Bus</span>, <span data-product="google-pub-sub">Google Cloud Pub/Sub</span> |
| Log-based event streaming | <span data-product="apache-kafka">Apache Kafka</span>, <span data-product="apache-pulsar">Apache Pulsar</span>, <span data-product="redpanda">Redpanda</span> (source-available) | <span data-product="amazon-kinesis">Amazon Kinesis Data Streams</span>, <span data-product="amazon-msk">Amazon MSK</span>, <span data-product="azure-event-hubs">Azure Event Hubs</span>, <span data-product="confluent-cloud">Confluent Cloud</span>, <span data-product="google-managed-kafka">Google Cloud Managed Service for Apache Kafka</span> |
| Lightweight messaging with optional persistence | <span data-product="nats">NATS with JetStream</span> | Hosted NATS offerings |



Examples, not recommendations; names and offers change, so check the provider’s current documentation.

The kinds follow the distinction of this section. Queue brokers deliver each message to one consumer and delete it after acknowledgement; they offer routing, priorities, delayed delivery and dead-letter queues, and suit commands and work distribution (<a href="#sec-messaging-patterns">Section 14.2</a>). Log-based platforms keep events for a retention period, let many consumer groups read at their own pace and allow replay; they suit integration events, stream processing and history (<a href="#sec_14_4_2">Section 14.4.2</a>). Kafka set the model for this kind, and several services offer its protocol. Pulsar separates storage from brokers and combines queue and stream semantics. NATS is small and fast for request and publish-subscribe traffic, and JetStream adds persistence and replay. Cloud services remove operations at the price of provider-specific limits on message size, retention and ordering. The choice follows the needs of the messages, not the popularity of the tool: replay and many readers point to a log, per-message routing and dead letters to a queue.

**Why it is needed.** Treating a log as a queue wastes its main benefits: replay, independent consumers and history. Treating a queue as a log loses messages that a new consumer would need. The choice of infrastructure follows from these needs.

<a id="sec_14_4_2"></a>

### 14.4.2 Stream Processing

**Definition.** Stream processing is continuous computation over unbounded event streams, producing results such as transformed streams, aggregates, joins or alerts as events arrive.

**Purpose.** It lets a system react to and summarize events in near real time, for example counting orders per minute, detecting fraud patterns or keeping a materialized view current.

**What it includes.** Stateless operations, such as filtering and mapping; stateful operations, such as aggregation, joins and deduplication, with state stored and recovered on failure; windows by time, count or session; the distinction between event time, when something happened, and processing time, when it is processed; watermarks that estimate when all events for a window have arrived; handling of late events; and exactly-once processing guarantees offered by some frameworks within their own boundary (Akidau, Chernyak and Lax).

**Why it is needed.** Batch jobs answer questions hours late. Many business questions, such as “is this account placing an unusual number of orders right now?”, need answers in seconds. Stream processing provides them, if its time semantics are understood.

<a id="sec_14_4_3"></a>

### 14.4.3 When to Use Streams

**Definition.** Deciding when to use streams means choosing between a queue, a log and a stream processor for a given flow, based on its consumers, replay needs and computation.

**Purpose.** It avoids both the over-engineering of a streaming platform for simple work distribution and the under-engineering of queues where history and replay are needed.

**What it includes.** Queues for commands and work distribution where each message is processed once and then discarded; logs for events with several independent consumers, for replay and for building read models; stream processing for continuous aggregation, joins and pattern detection; and simple consumers on a log when no windowing or stateful computation is needed. Operational cost, team skills and the platform’s managed offerings weigh heavily, because streaming platforms are demanding to run.

**Why it is needed.** Streaming technology is powerful and fashionable, and teams adopt it for work that a queue would handle with a fraction of the effort. Matching the tool to the flow keeps the system operable.

**Example.** Order events are published to a log partitioned by order identifier, retained for thirty days, so that a new analytics consumer could build its history and a defective Loyalty consumer could replay a week of events after a fix. A stream processor counts orders per account in five-minute event-time windows and emits an alert above a threshold, which feeds the throttling described in <a href="ch03-quality-attribute-tactics.md#sec-security-tactics">Section 3.5</a>. Payment commands use a simple queue.

<a id="sec_14_4_4"></a>

### 14.4.4 Replay, Reprocessing and Backfills

**Definition.** Replay is the re-delivery of past events from a retained log to a consumer. Reprocessing uses replay to rebuild a consumer’s state after a defect or a change in logic. A backfill feeds historical data to a new consumer that did not exist when the events were published.

**Purpose.** A retained, ordered log makes the past available again. Used deliberately, replay fixes data after a consumer defect, builds new read models and analytics from history and verifies a new version of a consumer against real traffic.

**What it includes.** Consumers designed to be replay-safe: idempotent effects, no external side effects such as emails or payments triggered during reprocessing, or a mode that suppresses them (<a href="#sec_14_6_3">Section 14.6.3</a>). Retention set from the replay needs — how far back a rebuild must reach — together with compaction or snapshots for data that must be kept longer than the log retains it. A procedure to reset a consumer group to a point in time or an offset, with a separate consumer group or target store for the rebuilt state so that the live consumer keeps running until the switch. Throttling of replay so that it does not starve live processing or overload downstream stores. Schema handling for old events, which must still be readable by the new consumer version (<a href="#sec_14_5_2">Section 14.5.2</a>). And a verification step that compares the rebuilt state with the previous one or with a reference such as a financial report.

**Why it is needed.** Without a replay procedure, a consumer defect that corrupted data for a week is repaired by hand-written scripts against production, and a new read model can only show data from the day it was deployed. With one, both become routine operations.

**Example.** A defect in Loyalty’s handler awarded points on cancelled orders for five days. The team fixed the handler, replayed the five days of `OrderConfirmed` and `OrderCancelled` events into a new consumer group writing to a shadow table, compared the result with the live table and switched over. No emails were sent during reprocessing because the handler’s notification side effect is disabled in replay mode.

> [!WARNING]
>
> ### Common Pitfall
>
> A partition key that breaks ordering. Order events are partitioned randomly for load balancing, and an order’s `OrderCancelled` is processed before its `OrderConfirmed` by another instance. Partition by the entity whose events must stay in order, and size partitions for the expected parallelism.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide which messaging infrastructure carries a flow.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Queue | Commands and work processed once | Simple; no replay or independent consumers |
> | Log | Events with several consumers, replay or history | Replay and independence; partitions and retention to manage |
> | Log with stream processing | Continuous aggregation, joins or detection | Near-real-time results; stateful processing and time semantics to master |

<a id="sec-event-schemas"></a>

## 14.5 Event Schemas and Evolution

Events are contracts that outlive the code that produces them, especially in logs that retain them. Their schemas need the same discipline as APIs, and more. <a href="#fig-14-5">Figure 14.5</a> shows the role of a schema registry.



<a id="fig-14-5"></a>

![Schema registry checking compatibility between producers and consumers](../../assets/diagrams/rendered/ch14-schemas.png)

*Figure 14.5: Schema registry checking compatibility between producers and consumers*



Event schemas shared beyond one team are subject to integration governance: registration, review of breaking changes and ownership of each event. The *Enterprise Architecture Handbook* covers integration governance and enablement in [Section 12.5](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch12-enterprise-integration-and-api-strategy.md#sec-integration-governance).

<a id="sec_14_5_1"></a>

### 14.5.1 Schema Design

**Definition.** Event schema design defines the structure, types, meaning and constraints of each event type in a machine-readable form.

**Purpose.** It makes the contract explicit, lets producers and consumers be validated against it and allows tools to generate code and documentation.

**What it includes.** A schema per event type and version in a schema language such as JSON Schema, Avro or Protocol Buffers; names and meanings in the publisher’s published language; explicit units, currencies and time zones; identifiers rather than embedded foreign entities; optional fields with documented defaults; documentation of when the event is published and what it guarantees; and documentation in a format for asynchronous APIs alongside other API specifications (<a href="ch12-api-design.md#sec-api-specifications">Section 12.5</a>).

**Why it is needed.** Schemas that exist only in producer code are discovered by consumers through trial and error, and changed by producers without knowing who depends on them.

<a id="sec_14_5_2"></a>

### 14.5.2 Compatibility and Versioning

**Definition.** Schema compatibility defines which changes a new schema version may make while old and new producers and consumers continue to work together: backward, forward or full compatibility.

**Purpose.** It lets producers and consumers be deployed independently and lets old events in a log be read by new consumers.

**What it includes.** Backward compatibility, where new consumers can read old events, required for replay; forward compatibility, where old consumers can read new events, required when producers deploy first; full compatibility combining both; compatible changes such as adding optional fields with defaults; breaking changes such as renaming, removing required fields or changing meaning, which need a new event type or version published in parallel for a transition period; and tolerant consumers that ignore unknown fields.

**Why it is needed.** Unlike API requests, events in a log are read long after they were written, by consumers that did not exist when they were produced. Without compatibility rules, every schema change risks breaking replay or live consumers.

<a id="sec_14_5_3"></a>

### 14.5.3 Schema Registries and Governance

**Definition.** A schema registry stores the schemas of all event types and versions, and checks new versions against compatibility rules before producers can use them.

**Purpose.** It turns compatibility from a convention into an enforced rule, and gives consumers a single place to discover and understand events.

**What it includes.** Registration of schemas from the producer’s build; compatibility mode per event type; rejection of incompatible changes in the build, before deployment; serializers that reference schema versions in each message; ownership of each event type by the publishing team; discovery and documentation for consumers; and a deprecation process for old event types, mirroring that for APIs (<a href="ch12-api-design.md#sec-api-evolution">Section 12.4</a>).

**Why it is needed.** In a system with dozens of event types and consumers, manual compatibility review fails. A registry enforces the rules at the moment a change is made, when fixing it is cheapest.

<a id="sec_14_5_4"></a>

### 14.5.4 Contract Testing for Events

**Definition.** Contract testing for events checks that a producer’s messages satisfy the expectations of its consumers, and that consumers can process the messages the producer actually emits.

**Purpose.** It catches incompatible changes in the build, before a deployment silently breaks a consumer that reads a log days later.

**What it includes.** Consumer-defined expectations, stating which fields and values each consumer relies on; producer verification that generated sample messages satisfy every registered expectation; schema compatibility checks against the registry as a coarser complement; sample messages kept as test fixtures for consumers; and tests for replay of historical events, since a log may hold several schema versions at once. Testing strategy for contracts in general is covered in <a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a>.

**Why it is needed.** Schema compatibility proves that a message can be parsed, not that it still means what consumers expect. A field that keeps its type but changes its semantics, such as an amount that switches from gross to net, passes the registry and breaks billing. Consumer expectations catch it.

**Example.** Order events use Avro schemas registered from Ordering’s build with full compatibility. When the team added `estimatedDeliveryDate`, an optional field with a null default, the registry accepted it and older consumers ignored it. A later proposal to rename `total` to `grandTotal` was rejected by the registry; the team kept `total` and documented its meaning instead. A new `order.confirmed.v2` with structured addresses was published alongside `v1` for six months, while consumers migrated.

> [!WARNING]
>
> ### Common Pitfall
>
> Schemas checked only by convention. Teams agree to make compatible changes but nothing enforces it, and a renamed field breaks two consumers on a Friday evening. Register schemas and check compatibility in the producer’s build.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the compatibility mode of an event type.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Full compatibility | Long-retained events, many consumers, independent deployment | Safest; most restrictive on changes |
> | Backward compatibility | Consumers upgrade before producers; replay needed | Replay safe; old consumers may fail on new events |
> | Forward compatibility | Producers upgrade first; no replay of old events | Producers move freely; replay of old events may fail |

<a id="sec-delivery-semantics"></a>

## 14.6 Delivery Semantics, Ordering and Idempotent Consumers

Messaging systems do not deliver each message exactly once, in order, without fail. Designs that assume they do are incorrect under failure. <a href="#fig-14-6">Figure 14.6</a> shows an idempotent consumer handling a redelivery.



<a id="fig-14-6"></a>

![An idempotent consumer handling a redelivered message](../../assets/diagrams/rendered/ch14-idempotent-consumer.png)

*Figure 14.6: An idempotent consumer handling a redelivered message*



<a id="sec_14_6_1"></a>

### 14.6.1 Delivery Guarantees

**Definition.** A delivery guarantee states how many times a message may be delivered to a consumer: at most once, at least once, or effectively once within a defined boundary.

**Purpose.** Knowing the real guarantee tells the designer which failures the consumer must handle.

**What it includes.** At-most-once delivery, where messages may be lost but are never repeated, used only when loss is acceptable; at-least-once delivery, the common default, where messages are not lost but may be repeated after failures and timeouts; and exactly-once processing, which some platforms provide within their own boundary, for example from one log to another, but which does not extend to external side effects such as database writes in another system or emails. In practice, end-to-end correctness comes from at-least-once delivery combined with idempotent processing.

**Why it is needed.** Designs that assume exactly-once delivery charge customers twice, send duplicate emails or double-count metrics when a consumer crashes after acting but before acknowledging.

<a id="sec_14_6_2"></a>

### 14.6.2 Ordering

**Definition.** Ordering guarantees describe whether consumers see messages in the order they were produced, and within what scope: globally, per partition or key, or not at all.

**Purpose.** It tells the designer which sequences can be relied on and where the consumer must tolerate or repair disorder.

**What it includes.** Per-key ordering through partitioning, the most common and usually sufficient guarantee; loss of ordering when consumers process messages concurrently or retry failed ones later; sequence numbers or versions in events, so that consumers can detect and ignore stale updates; designs that make order irrelevant, such as snapshot events applied only if newer than the stored version; and avoiding global ordering, which limits throughput to a single partition.

**Why it is needed.** Consumers that assume global order apply an older update after a newer one and silently corrupt their data. Explicit ordering scope and version checks prevent it.

<a id="sec_14_6_3"></a>

### 14.6.3 Idempotent Consumers and the Inbox

**Definition.** An idempotent consumer produces the same outcome whether it processes a message once or several times; the inbox pattern records processed message identifiers in the consumer’s store, in the same transaction as the processing.

**Purpose.** It makes at-least-once delivery safe, so that redeliveries after failures do not cause duplicate effects.

**What it includes.** Natural idempotency, where processing sets state rather than incrementing it, such as “set order status to shipped”; deduplication by message identifier, stored in an inbox table updated in the same transaction as the business change, so that both commit or neither does; idempotency keys passed to external systems that support them, such as payment providers; version checks for state updates; and a retention period for deduplication records longer than the maximum redelivery window. <a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a> combines the inbox with the outbox for reliable flows.

**Why it is needed.** Every consumer in an at-least-once system will eventually receive a duplicate. Without idempotency, the effect is a defect that appears rarely, under failure, and is very hard to diagnose.

<a id="sec_14_6_4"></a>

### 14.6.4 Poison Messages, Retries and Dead Letters

**Definition.** A poison message is one that a consumer cannot process however often it retries, because of malformed content, an unexpected state or a defect in the consumer.

**Purpose.** Handling poison messages keeps one bad message from blocking a queue or a partition and from consuming resources indefinitely.

**What it includes.** Classification of failures into transient, such as a timeout, and permanent, such as a validation error; bounded retries with backoff for transient failures (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>); a dead-letter channel for messages that exhaust their retries, with the original metadata and the failure reason; alerts and an owner for each dead-letter channel; tooling to inspect, fix and replay dead-lettered messages; and, for ordered partitions, a decision on whether to stop the partition or park the message and continue, which trades ordering for availability.

**Why it is needed.** Without a dead-letter policy, a single poison message either blocks every message behind it or is retried forever. Dead letters without an owner are no better: they accumulate silently until a customer asks why an order never shipped.

**Example.** Loyalty consumes `order.confirmed.v1` and adds points. It records each processed message identifier in an inbox table in the same transaction that adds the points; a redelivery after a crash finds the identifier and is acknowledged without effect. Fulfilment applies order snapshots only when the event’s order version is newer than its stored version, so a delayed older event is ignored. Payment passes the `payment_attempt_id` to the provider as its idempotency key, extending idempotency beyond the system’s boundary.

> [!WARNING]
>
> ### Common Pitfall
>
> Deduplicating in memory. A consumer keeps processed identifiers in an in-memory set. After a restart or on another instance, duplicates are processed again. Store deduplication records durably, in the same transaction as the effect.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a consumer achieves idempotency.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Natural idempotency (set, not add) | Effects can be expressed as setting state | No extra storage; not possible for counters and side effects |
> | Inbox table in the same transaction | Effects in the consumer’s own database | Reliable deduplication; storage and cleanup |
> | Idempotency key passed downstream | Effects in external systems that support keys | Extends safety beyond the boundary; depends on the external system |

<a id="sec-messaging-worked-example"></a>

## 14.7 Worked Example — Event Design for Order Confirmation

*In practice:* In the old checkout, order confirmation triggered a synchronous chain: Ordering called Notification, Loyalty and the warehouse system in turn. A slow warehouse response delayed confirmations, and a Loyalty failure rolled back the order. The rebuild redesigned the flow around events.

**Design.** <a href="#tbl-14-3">Table 14.3</a> records the decisions for the confirmation flow.

<a id="tbl-14-3"></a>



Table 14.3: Messaging design decisions for order confirmation

| Concern | Decision |
|:---|:---|
| Intent | `AuthorizePayment` as a command to Payment; `OrderConfirmed` as an event to any subscriber |
| Form | Event-carried state transfer with lines, totals and address; no internal fields or payment data |
| Infrastructure | Log partitioned by order identifier, 30-day retention; commands on a queue |
| Publication | Transactional outbox in Ordering (<a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>) |
| Schema | Avro, full compatibility, registry check in the producer build |
| Delivery | At least once; inbox in Loyalty, version checks in Fulfilment, idempotency key to the provider |
| Errors | Five retries with backoff, then dead-letter with alert and replay procedure |
| Tracing | Correlation, causation and trace context on every message |



**Replay and testing.** The design also prepared for repair. Every consumer has a replay mode that suppresses external side effects, and the log’s thirty-day retention was chosen so that a defect found within a month can be repaired by reprocessing (<a href="#sec_14_4_4">Section 14.4.4</a>). Each consumer’s build includes the shared fixture that delivers messages twice and out of order (<a href="#sec_14_1_5">Section 14.1.5</a>).

**Verification.** A test environment injected duplicate and reordered messages and killed consumers mid-processing. No loyalty points were double-counted and no shipment reverted to an older state. A replay of a day of events into a new analytics consumer produced the same totals as the finance report.

**The event contract.** The `OrderConfirmed` schema was agreed with its four consumers before implementation. Each message carries an envelope and a body. The envelope holds the event identifier, used by inboxes for deduplication; the event type and schema version; the time the event occurred; the order identifier, which is also the partition key; and the correlation and causation identifiers. The body holds the customer reference, never the email address (<a href="ch03-quality-attribute-tactics.md#sec-tactics-worked-example">Section 3.8</a>); the customer-facing order number; each line’s product identifier, quantity, unit price and line total; the order total, tax and currency; the delivery address; and the confirmation time. Payment details are deliberately absent: consumers that need payment status ask Payment. Every field is documented in the generated event catalogue (<a href="ch22-architecture-as-code.md#sec-living-docs-worked-example">Section 22.6</a>), with the consumers that use it.

**Alternatives considered.** Two other designs were discussed. Thin notification events carrying only the order identifier, with consumers calling back the Order API for details, would have kept the event small and the contract narrow; they were rejected because four consumers calling back at peak would have added 2,000 reads per second to Ordering at the moment it is busiest, and because a consumer replaying a month of events would read today’s order instead of the order as it was confirmed. Choreography, with each consumer reacting to the previous one’s events, was considered for the whole flow from acceptance to fulfilment and rejected for payment, where the steps must be ordered and compensated, but kept for the reactions to confirmation, which are independent of each other.

**Figures.** At the design peak, the confirmation flow produces about 500 `OrderConfirmed` events per second, each about two kilobytes, and the order topic has twenty-four partitions, which keeps each consumer within its measured throughput with room for a doubling of load. Consumer lag is monitored per consumer group, with an alert when the oldest unprocessed confirmation is more than two minutes old, which the fulfilment team, owner of Notification, chose because customers expect a confirmation email within five.

**Result.** Order confirmation no longer waits for any downstream component; its p99 fell from 1.8 to 0.4 seconds. During a two-hour Loyalty outage, orders continued to be confirmed, and Loyalty processed the backlog in twelve minutes after recovery.

> [!NOTE]
>
> ### Review Checklist — Messaging and Event-Driven Design
>
> - Each message is a command, event or query, named for its intent, with a clear owner.
> - Channels match intent: queues for commands and work, publish–subscribe for events.
> - The amount of state in each event is chosen deliberately and limited to the contract.
> - Partition keys preserve the ordering consumers rely on, and events carry versions.
> - Schemas are registered, and compatibility is checked in the producer’s build.
> - Every consumer is idempotent, with durable deduplication where effects are not naturally idempotent.
> - Failed messages reach a dead-letter channel with alerting and a tested replay procedure.
> - Consumers can be replayed safely, and retention matches the reprocessing window.
> - Message handlers are tested for duplicates, reordering and malformed messages, not only the happy path.

<a id="sec_14_8"></a>

## 14.8 Chapter Review

<a id="sec_14_8_1"></a>

### 14.8.1 Key Takeaways

- The intent of a message decides its ownership: a command has one owning receiver, an event has any number of subscribers, and the schema belongs to whoever owns the intent.
- Build messaging from a few channel and endpoint patterns, and decide in advance what happens to a message that keeps failing: bounded retries, then a dead-letter channel with an alert.
- How much state an event carries, a notification, a delta or a full snapshot, decides how consumers depend on the publisher.
- Queues delete what they deliver; logs retain events for replay and stream processing, which makes repair by reprocessing possible.
- Event schemas are contracts that outlive their code; give them a compatibility mode, a registry and contract tests.
- Delivery is at least once and ordering is limited; consumers must be idempotent, for example through natural idempotency or an inbox table.

<a id="sec_14_8_2"></a>

### 14.8.2 Review Questions

1.  When should an asynchronous interaction be a command rather than an event, and who owns its schema in each case (<a href="#sec-messages-commands-events">Section 14.1</a>)?
2.  What are the trade-offs between thin notification events and event-carried state transfer (<a href="#sec-event-forms">Section 14.3</a> and <a href="#sec-messaging-worked-example">Section 14.7</a>)?
3.  Which compatibility mode would you choose for an event retained in a log for thirty days, and why (<a href="#sec-event-schemas">Section 14.5</a>)?
4.  How does an inbox table make a consumer idempotent, and why is exactly-once delivery not a safe assumption (<a href="#sec-delivery-semantics">Section 14.6</a>)?

<a id="sec_14_9"></a>

## 14.9 Further Reading

<!-- library:further-reading ch14 -->

- Hohpe, G. and Woolf, B. *Enterprise Integration Patterns*. Addison-Wesley, 2003. Messaging channels, routing, transformation and endpoints.
- Bellemare, A. *Building Event-Driven Microservices*. O’Reilly, 2020. Event streams, schemas, data contracts and event-driven service design.
- Bellemare, A. *Building Event-Driven Microservices*, 2nd ed. O’Reilly, 2025. The revised edition on event streams, data contracts and event-driven services.
- Kreps, J. *I Heart Logs: Event Data, Stream Processing, and Data Integration*. O’Reilly, 2015. The log as the unifying abstraction for data integration and stream processing.
- Akidau, T., Chernyak, S. and Lax, R. *Streaming Systems*. O’Reilly, 2018. Event time, windows, watermarks and exactly-once processing.
- Narkhede, N., Shapira, G. and Palino, T. *Kafka: The Definitive Guide*. O’Reilly, 2017. A log-based platform as a labelled example of partitions, consumer groups and retention.
- Akidau, T., Chernyak, S. and Lax, R. *Streaming Systems*. O’Reilly, 2018. Event time, windows, watermarks and the semantics of stream processing.
- Bellemare, A. *Building an Event-Driven Data Mesh*. O’Reilly, 2023. Event streams as data products, with schemas, ownership and governance.
- CloudEvents. *CloudEvents Specification*, version 1.0. Cloud Native Computing Foundation. A common envelope for event metadata across brokers and platforms.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 10](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch10-integration-architecture.md): integration architecture, reliable delivery and ordering across systems.
- Section 14.4 in the data trilogy: *Data Architecture Handbook*, [Section 14.4, Stream Processing Architecture](https://github.com/cesarcastrocuba/handbook-data-architecture/blob/read/manuscript/chapters/ch14-data-integration-streaming.md#sec-stream-processing-architecture); *Data Engineering Handbook*, [Section 8.3, Windows, Time and Watermarks](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch08-stream-processing.md#sec-windows-time-watermarks).
- Section 14.5 in the data trilogy: *Data Engineering Handbook*, [Section 2.5, Schemas and Registries](https://github.com/cesarcastrocuba/handbook-data-engineering/blob/read/manuscript/chapters/ch02-data-formats-serialization.md#sec-schemas-registries).

---

← [13. Client and Front-End Architecture](ch13-front-end-architecture.md) · [Contents](../../README.md) · [15. Distributed Workflows and Resilience](ch15-distributed-workflows-resilience.md) →
