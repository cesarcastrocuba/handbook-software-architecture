← [19. Performance and Concurrency by Design](ch19-performance-concurrency.md) · [Contents](../../README.md) · [21. Designing for Deployment](ch21-designing-for-deployment.md) →

<a id="sec-observability-operability"></a>

# 20. Observability and Operability by Design

A component that cannot be understood in production cannot be run with confidence, however well it is designed. Observability is often bolted on after the first incident, when the questions that need answering are already known to be unanswerable. It is cheaper to design in: the events a component emits, the context they carry, the objectives it is measured against and the hooks it offers to the people who operate it are decisions made in the code. This chapter covers instrumentation with logs, metrics and traces; health, diagnostics and operability hooks; service-level objectives at component level; diagnosing behaviour in production; and observability in the development lifecycle. <a href="ch19-performance-concurrency.md#sec-performance-concurrency">Chapter 19</a> covers performance and concurrency, which observability makes visible, and <a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a> covers resilience; the *Solutions Architecture Handbook* covers telemetry architecture, service-level management, incident response and reliability engineering across systems in its [Chapter 14](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md). This chapter covers what the code and internal design of one component contribute.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Incidents take hours to diagnose because logs, metrics and traces do not answer the questions asked.
> - A new component needs instrumentation, health signals and alerts before release.
> - Alerts are noisy, or fire on causes rather than on what users experience.
> - The team wants objectives and error budgets for a component, not only for the whole system.

> [!TIP]
>
> ### Key Takeaway
>
> Instrument code with structured events, metrics and traces that share context, through a vendor-neutral standard. Build health signals, diagnostics and runtime controls into every component, and measure it against objectives that describe what its users experience. Treat telemetry as part of the component’s contract: designed with the code, reviewed and tested like it, and kept within a budget.

<a id="sec-instrumentation"></a>

## 20.1 Instrumentation: Logs, Metrics and Traces

Observability is the ability to understand a system’s internal state from its outputs, including in situations nobody anticipated (Majors, Fong-Jones and Miranda). It depends on instrumentation designed into the code. <a href="#fig-20-1">Figure 20.1</a> shows the signals and how shared context connects them.



<a id="fig-20-1"></a>

![Logs, metrics and traces connected by shared context](../../assets/diagrams/rendered/ch20-telemetry.png)

*Figure 20.1: Logs, metrics and traces connected by shared context*



<a id="sec_20_1_1"></a>

### 20.1.1 Structured Events and Logs

**Definition.** Structured logging records events as machine-readable key–value data rather than free-form text. A wide event records many attributes of one unit of work in one record.

**Purpose.** Structured events can be queried, filtered and aggregated by any attribute, which allows questions to be answered that were not anticipated when the code was written.

**What it includes.** A consistent schema for common fields, such as timestamp, service, version, environment, trace and correlation identifiers; business attributes, such as order identifier, market and payment method, where they aid diagnosis; one wide event per request or message in addition to, or instead of, many small log lines (Majors, Fong-Jones and Miranda); log levels used consistently; redaction of secrets and personal data (<a href="ch18-secure-software-design.md#sec-secrets-crypto">Section 18.5</a>); and sampling or retention policies that balance cost and detail (Riedesel).

**Why it is needed.** Free-text logs can be searched but not analysed, and they rarely contain the attributes needed to separate one customer’s problem from everyone’s. Structured, attribute-rich events make high-cardinality questions, such as “which merchant is affected?”, answerable.

<a id="sec_20_1_2"></a>

### 20.1.2 Metrics

**Definition.** Metrics are numeric measurements aggregated over time, such as counters, gauges and histograms, recorded with a small set of labels.

**Purpose.** They are cheap to store and query, which makes them suitable for dashboards, alerts and long-term trends.

**What it includes.** The request rate, errors and duration of each operation, known as the RED method, for request-driven components; utilization, saturation and errors for resources, the USE method; histograms for latency so that percentiles can be computed; business metrics, such as orders placed per minute; label sets kept small, because each label combination is a separate series; and naming conventions shared across components (Brazil, for one metrics system as a labelled example).

**Why it is needed.** Metrics show that something is wrong and how widely; they rarely show why. Designed with standard methods, they give every component a consistent baseline for alerting, while events and traces provide the detail.

<a id="sec_20_1_3"></a>

### 20.1.3 Distributed Tracing

**Definition.** Distributed tracing records the path of a request through components as a tree of spans, each span representing an operation with its timing and attributes, linked by a propagated context.

**Purpose.** It shows where time is spent and where errors occur across component boundaries, including asynchronous hops.

**What it includes.** Context propagation in a standard format across HTTP calls and messages (<a href="ch14-messaging-events.md#sec-messages-commands-events">Section 14.1</a>); spans for incoming requests, outgoing calls, database queries and significant internal steps; attributes on spans for business identifiers; links between spans for asynchronous work, such as a message consumed long after it was published; sampling strategies, such as tail-based sampling that keeps slow and failed traces; and connection of traces to logs and metrics through shared identifiers.

**Why it is needed.** In a distributed system, a slow request may be slow in any of ten components. Without traces, teams argue about whose component is responsible; with them, the slow span is visible.

<a id="sec_20_1_4"></a>

### 20.1.4 Vendor-Neutral Instrumentation

**Definition.** Vendor-neutral instrumentation uses open standards and libraries for producing telemetry, so that the choice of backend for storing and analysing it can change without re-instrumenting code.

**Purpose.** It protects the investment in instrumentation and allows telemetry to be routed to different tools for different purposes.

**What it includes.** An open telemetry standard providing APIs, software development kits and a common data model for traces, metrics and logs (<span data-source="opentelemetry-specification">OpenTelemetry</span> is the main labelled example); automatic instrumentation for common frameworks and libraries, complemented by manual instrumentation for business operations; a collector that receives, processes, samples and exports telemetry; semantic conventions for attribute names; and configuration of resource attributes such as service name and version (Flanders). Telemetry architecture across systems is covered in the *Solutions Architecture Handbook*, [Section 14.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md#sec_14_1).

**Why it is needed.** Instrumentation written against one vendor’s agent locks the codebase to that vendor and differs between components. A common standard makes instrumentation consistent and portable.

The three signals answer different questions and have different costs.

<a id="tbl-20-1"></a>



Table 20.1: The three telemetry signals compared

| Signal | Answers | Cost driver | Typical use |
|:---|:---|:---|:---|
| Structured events and logs | What happened in this operation, in detail? | Volume | Investigating one request or error |
| Metrics | How much, how often, how fast, over time? | Number of label combinations | Dashboards, objectives and alerts |
| Traces | Where did this request spend its time, across components? | Sampling rate and span count | Latency and dependency analysis |



**Example.** Every component of the checkout uses the same open instrumentation libraries with automatic instrumentation for HTTP, messaging and database calls. Ordering adds manual spans for saga steps and a wide event per order placement with about forty attributes, including market, payment method, basket size and the outcome of each step. A collector samples all failed and slow traces and one percent of the rest. During an incident, a query over wide events showed that failures were limited to one payment method in one market within minutes.

<a id="sec_20_1_5"></a>

### 20.1.5 Telemetry Cost and Cardinality

**Definition.** Telemetry cost is the computing, network and storage cost of producing and keeping logs, metrics and traces. Cardinality is the number of distinct label combinations a metric has; each combination becomes a separate time series.

**Purpose.** Observability that is too expensive gets cut, usually during the incident when it is needed most or at budget time without regard to its value. Designing telemetry with its cost in mind keeps the signals that matter affordable at peak load.

**What it includes.** Metric labels limited to bounded sets — operation, status class, region — and never unbounded values such as user, order or session identifiers, which belong in logs and traces. Sampling of traces: head-based sampling at a fixed rate for routine traffic, and tail-based or rule-based sampling that keeps all slow and failed requests. Log levels and volumes reviewed against use: debug logging off by default and switchable at run time (<a href="#sec_20_2_2">Section 20.2.2</a>), high-volume success logs replaced by metrics. Retention set per signal: high-resolution metrics for days, aggregated metrics for months, detailed traces for days. Budgets for telemetry volume per service, with alerts on sudden growth, which often reveals a logging loop or a new high-cardinality label. And instrumentation overhead measured in performance tests, since synchronous logging and exporting can themselves become a bottleneck.

**Why it is needed.** Telemetry volume grows with traffic, so its cost grows fastest exactly at peak. A single label added with a customer identifier can multiply a metric’s series by millions and overload the monitoring system; unbounded debug logging can fill disks during an incident. These problems appear suddenly and at the worst time.

**Example.** Before the sale, a review found that a metric for order placement carried a `promotion_code` label with thousands of values. The label was removed from the metric and kept as a trace attribute. Traces were sampled at five percent, with every request slower than one second or ending in an error kept in full, which reduced trace volume by ninety percent without losing any trace needed during the sale.

> [!WARNING]
>
> ### Common Pitfall
>
> Logging everything, understanding nothing. Components write thousands of unstructured lines per request, storage costs soar, and nobody can find the line that matters. Emit structured, attribute-rich events at meaningful points, and connect them to traces with shared identifiers.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the primary signal for investigating production behaviour.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Wide structured events with traces | Complex systems with unpredictable questions | Answers new questions; higher data volume and tooling needs |
> | Metrics with logs | Simpler systems and known failure modes | Cheap and familiar; limited for high-cardinality questions |
> | Traces with sampled detail | Many components and latency questions | Shows where time goes; sampling may miss rare cases |

<a id="sec-operability-hooks"></a>

## 20.2 Health, Diagnostics and Operability Hooks

Operability is the ease with which a component can be run, observed, diagnosed and changed in production. It depends on hooks that developers build into the component. <a href="#fig-20-2">Figure 20.2</a> shows the hooks a component exposes to operators and the platform.



<a id="fig-20-2"></a>

![Operability hooks exposed by a component](../../assets/diagrams/rendered/ch20-operability.png)

*Figure 20.2: Operability hooks exposed by a component*



<a id="sec_20_2_1"></a>

### 20.2.1 Health and Readiness Signals

**Definition.** Health and readiness signals are the endpoints and events through which a component tells the platform whether it is alive and able to serve traffic (<a href="ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">Section 15.5</a>).

**Purpose.** They let the platform route, restart and scale instances correctly.

**What it includes.** The liveness, readiness and startup checks of <a href="ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">Section 15.5</a>; dependency status reported separately from liveness, for dashboards rather than restarts; version and build information exposed for verification after deployment; readiness that reflects warm-up of caches and connections; and graceful shutdown that drains in-flight work and stops consumers before the process exits.

**Why it is needed.** The platform’s decisions are only as good as the signals it receives. Accurate signals make deployments, scaling and recovery automatic; inaccurate ones cause restarts at the worst moment.

<a id="sec_20_2_2"></a>

### 20.2.2 Diagnostic Endpoints and Runtime Controls

**Definition.** Diagnostic hooks are controlled facilities that let operators inspect and adjust a running component, such as changing log levels, capturing profiles or dumping internal state.

**Purpose.** They allow problems to be investigated in production without redeploying or restarting.

**What it includes.** Dynamic log levels per module, with automatic reversion after a period; on-demand and continuous profiling of CPU, memory and locks; inspection of pools, queues, caches and circuit-breaker states; feature flags and kill switches for risky features (<a href="ch21-designing-for-deployment.md#sec-designing-for-deployment">Chapter 21</a>); administrative operations such as replaying a dead-letter message (<a href="ch14-messaging-events.md#sec-delivery-semantics">Section 14.6</a>); and strict access control and auditing for all of them, since diagnostic endpoints are powerful (<a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a>).

**Why it is needed.** Many production problems cannot be reproduced elsewhere. A component that can be examined while the problem is happening is diagnosed in minutes rather than days.

<a id="sec_20_2_3"></a>

### 20.2.3 Errors, Alerts and Runbooks

**Definition.** Operational error design is the way a component reports failures to operators: error classification, alerts on symptoms, and runbooks that explain what to do.

**Purpose.** It ensures that the people on call are told about problems that matter and know how to act.

**What it includes.** Errors classified by cause, such as client error, dependency failure or internal defect, and recorded with context; alerts on symptoms users experience, such as error rates and latency against objectives, rather than on every internal cause (the *Solutions Architecture Handbook*, [Section 14.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md#sec_14_2)); alerts that link to dashboards and runbooks; runbooks kept in the repository and updated after each incident; and error messages that tell operators what failed and what was being attempted.

**Why it is needed.** Alerts on every cause create noise that teaches people to ignore them. Alerts on symptoms, with runbooks, wake people only when users are affected and tell them where to start.

<a id="sec_20_2_4"></a>

### 20.2.4 Designing for Operability from the Start

**Definition.** Designing for operability means treating the needs of operating a component as requirements alongside functional ones, from its first version.

**Purpose.** It avoids components that work in development but are opaque and fragile in production.

**What it includes.** Operability requirements in the definition of done for new components: telemetry, health checks, dashboards, alerts and runbooks; production-readiness reviews before first release (the *Solutions Architecture Handbook*, [Section 15.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_3)); the same templates and libraries across components, so that every component is operated the same way (<a href="ch17-code-quality.md#sec-code-quality">Chapter 17</a>); developers participating in on-call for the components they build; and post-incident reviews that feed improvements back into design.

**Why it is needed.** Operability added after the first incident is shaped by that incident alone. Designed from the start, it covers the failure modes the team can foresee and provides the tools for those it cannot.

**Example.** Each checkout component exposes liveness, readiness and build information, and a protected administrative interface for log levels, profiling and pool inspection, all audited. Ordering’s alerts fire on order placement error rate and p99 latency against its objectives, each linking to a dashboard and a runbook. During a slowdown, an engineer captured a lock profile from one instance through the administrative interface and found contention on a cache lock, fixed the same day.

> [!WARNING]
>
> ### Common Pitfall
>
> Alerting on causes. A team alerts on CPU above 70 %, every retry and every dependency error. On-call engineers receive fifty alerts a night and miss the one that mattered. Alert on user-visible symptoms against objectives, and use cause metrics for diagnosis.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how production diagnostics are made available.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Built-in diagnostic endpoints, access-controlled | Most components | Fast investigation; must be secured and audited |
> | Continuous profiling in the platform | Many components with performance sensitivity | Always available; overhead and cost |
> | Reproduce in other environments only | Low-risk components | Simple; many issues cannot be reproduced |

<a id="sec-component-slos"></a>

## 20.3 Service-Level Objectives for Components

Objectives turn observability into decisions: whether a component is healthy, whether an alert is worth waking someone for and whether the team can spend effort on features or must spend it on reliability. They belong to components as much as to whole systems, because each component has its own users, even when those users are other components. <a href="#fig-20-3">Figure 20.3</a> shows how indicators, objectives and error budgets connect the code to alerts and to planning.



<a id="fig-20-3"></a>

![From service-level indicators in code to objectives, error budgets, alerts and planning](../../assets/diagrams/rendered/ch20-slo.png)

*Figure 20.3: From service-level indicators in code to objectives, error budgets, alerts and planning*



Component objectives should support the impact tolerances that the enterprise sets for its important business services, so that a component’s error budget is consistent with what the business can tolerate. The *Enterprise Architecture Handbook* covers operational resilience and continuity in [Section 15.6](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch15-enterprise-security-architecture-and-risk.md#sec-operational-resilience).

<a id="sec_20_3_1"></a>

### 20.3.1 Service-Level Indicators from the Code

**Definition.** A service-level indicator is a measure of the service a component provides, expressed as the proportion of good events among valid events, such as the share of order placements answered successfully within two seconds.

**Purpose.** Indicators define, in data the code produces, what “working” means for the component’s users, so that health is measured from their point of view rather than from resource graphs.

**What it includes.** Indicators chosen per kind of component: availability and latency for request-driven operations; freshness and correctness for pipelines and read models, such as the age of the newest event a projection has applied; throughput and completion for queues and jobs, such as the share of messages processed within a time limit. A definition of good and valid events precise enough to compute, for example excluding requests rejected for invalid input. Measurement at the point closest to the user that the team controls, usually the component’s entry point or its backend for frontend. And the code that emits the events or histogram buckets the indicator needs, written with the feature rather than added later (<a href="#sec-instrumentation">Section 20.1</a>).

**Why it is needed.** Indicators that are not designed into the code are approximated from whatever telemetry exists, such as server CPU or error logs, which correlate poorly with what users experience. When an indicator cannot be computed, every discussion about reliability becomes a matter of opinion.

<a id="sec_20_3_2"></a>

### 20.3.2 Objectives and Error Budgets

**Definition.** A service-level objective is a target for an indicator over a time window, such as 99.9 percent of valid order placements succeeding within two seconds over 28 days. The error budget is the amount of failure the objective allows: here, one placement in a thousand.

**Purpose.** Objectives make reliability a stated, negotiated property of the component, and the error budget turns it into a planning tool: while budget remains, the team can take risks; when it is spent, reliability work comes first.

**What it includes.** Objectives set from users’ needs and the component’s dependencies, not from current performance alone; a small number per component, one or two for each critical journey; windows long enough to smooth noise, typically 28 or 30 days; objectives for internal components that are tighter than those of the components that depend on them, because failures compound along a call path; an agreed policy for what happens when the budget is exhausted, such as pausing risky releases; and a regular review that adjusts objectives that are always met by a wide margin or never met (Majors, Fong-Jones and Miranda).

**Why it is needed.** Without objectives, every error looks equally urgent and every outage leads to an argument about whether it mattered. A component aiming at perfect reliability spends its effort where users cannot notice the difference, and one with no target degrades until users complain.

<a id="sec_20_3_3"></a>

### 20.3.3 Alerting on Objectives

**Definition.** Objective-based alerting raises an alert when the error budget is being consumed fast enough to threaten the objective, measured as a burn rate over one or more windows.

**Purpose.** It pages people for problems users feel and that will not resolve themselves, and stays quiet for brief, harmless noise.

**What it includes.** Burn-rate alerts with two windows, a short one that confirms the problem is still happening and a long one that confirms it is significant, such as fourteen times the sustainable rate over one hour; a slower, ticket-level alert for gradual consumption over days; alerts that name the objective, the current burn rate and the link to the runbook (<a href="#sec_20_2_3">Section 20.2.3</a>); cause metrics, such as pool saturation or dependency errors, kept on dashboards for diagnosis rather than used to page; and tests of the alert rules against recorded incidents before they are switched on.

**Why it is needed.** Threshold alerts on individual metrics are either too sensitive, waking people for spikes that pass in a minute, or too lax, missing a slow degradation that exhausts the month’s budget in a week. Burn-rate alerts tie urgency to the objective that users care about.

**Example.** The Order service defines two indicators for placement: the share of valid requests answered without a server error, and the share answered within two seconds. Both objectives are 99.9 percent over 28 days, which allows about forty minutes of complete failure a month. A burn-rate alert pages the ordering team’s on-call engineer when the budget burns fourteen times faster than sustainable over an hour, confirmed over five minutes; a slower alert opens a ticket when it burns twice as fast over three days. The confirmation flow has a freshness objective of its own: 99 percent of orders confirmed within one minute of authorization. When the payment provider’s slowdown in the second campaign consumed sixty percent of the latency budget in a day, the team paused a planned refactoring release and spent the rest of the week on the timeout configuration.

> [!WARNING]
>
> ### Common Pitfall
>
> Objectives copied from the system level. A team gives every internal component the system’s 99.9 percent objective. A request that crosses five such components can then fail far more often than the system objective allows. Derive each component’s objective from its position on the call path and the objectives of what depends on it.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide what a component’s alerts are based on.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Burn-rate alerts on objectives | Components with defined users and objectives | Pages on user impact; needs indicators designed into the code |
> | Static thresholds on symptoms | New components without enough history | Simple; tuned by trial and prone to noise |
> | Cause-based alerts | Rarely, for known failure precursors with no symptom yet | Early warning; high noise if overused |

<a id="sec-production-diagnosis"></a>

## 20.4 Diagnosing Behaviour in Production

Some failures appear only in production: a combination of data, load and timing that no test reproduced. Diagnosing them depends on what the component recorded before the problem was noticed and on what can be safely inspected while it is happening. <a href="#fig-20-4">Figure 20.4</a> shows the path from a symptom to a cause through the signals and tools a component provides.



<a id="fig-20-4"></a>

![From a symptom to a cause: objectives, wide events, traces, profiles and runtime controls](../../assets/diagrams/rendered/ch20-diagnosis.png)

*Figure 20.4: From a symptom to a cause: objectives, wide events, traces, profiles and runtime controls*



<a id="sec_20_4_1"></a>

### 20.4.1 Exploring High-Cardinality Data

**Definition.** High-cardinality exploration is the practice of slicing telemetry by attributes with many distinct values, such as customer, order, market, version or feature flag, to find what the failing requests have in common.

**Purpose.** It answers questions nobody anticipated when the dashboards were built, such as “are the slow orders all from one market, one version and one payment method?”, which is how most production problems are explained.

**What it includes.** Wide events with business and technical attributes for each unit of work (<a href="#sec_20_1_1">Section 20.1.1</a>); a store and query tool that can group and filter by any attribute without predefined indexes; comparison of a failing population with a healthy one, attribute by attribute, to find the dimensions that differ most; links from metrics to example traces, known as exemplars, so that a spike on a dashboard leads to individual requests; and conventions for attribute names shared across components, so that one query works along the whole path.

**Why it is needed.** Metrics with a few labels can show that something is wrong but rarely why, because the explaining attribute, such as one customer’s unusual basket, was never a label. Searching logs line by line for patterns is slow and depends on knowing what to look for.

<a id="sec_20_4_2"></a>

### 20.4.2 Profiling and Inspecting Running Components

**Definition.** Production profiling records where a running component spends CPU time, allocates memory and waits on locks, either continuously at low overhead or on demand for a short period.

**Purpose.** It connects a symptom, such as rising latency, to the exact code responsible, which no amount of logging can do once the cause is in a hot loop or a lock.

**What it includes.** Continuous sampling profilers with low overhead, tagged with service, version and instance, so that a profile can be compared before and after a deployment; on-demand captures of CPU, allocation, lock and thread state through the protected diagnostic interface (<a href="#sec_20_2_2">Section 20.2.2</a>); heap and thread dumps with personal data handled according to the data-protection rules (<a href="ch18-secure-software-design.md#sec-secrets-crypto">Section 18.5</a>); comparison of profiles between a slow and a healthy instance; and the profiling workflow of <a href="ch19-performance-concurrency.md#sec-profiling-optimization">Section 19.5</a>, which applies the same tools in development.

**Why it is needed.** Many performance incidents are caused by code paths that only become hot under production data, such as a serialization of an unusually large order or a lock taken more often by a new feature. Without production profiles, teams guess, change configuration and wait for the next occurrence.

<a id="sec_20_4_3"></a>

### 20.4.3 Safe Runtime Controls During an Incident

**Definition.** Runtime controls are switches a component exposes so that operators can change its behaviour during an incident without a deployment, such as raising the log level for one route, increasing trace sampling for one customer or turning off an optional feature.

**Purpose.** They let the people handling an incident gather more evidence or reduce load in minutes, with a change that is visible, audited and easy to undo.

**What it includes.** Dynamic log levels and sampling rates scoped to a route, tenant or request attribute and reverting automatically after a time limit; kill switches for optional features (<a href="ch21-designing-for-deployment.md#sec_21_5_5">Section 21.5.5</a>); limits that can be lowered under load, such as page sizes or batch sizes; access restricted to on-call roles, with every change audited and announced in the incident channel; and a runbook entry for each control that states its effect and its risk.

**Why it is needed.** Without controls, gathering more evidence means a deployment with extra logging, which takes time, changes the system being observed and may need to be reverted. Controls without limits create the opposite problem: debug logging left on for days that fills disks and leaks data.

**Example.** During a campaign, p99 latency for order placement rose for about two percent of requests. The burn-rate alert linked to the latency objective; comparing slow and fast wide events showed that the slow requests all carried more than forty lines and a specific promotion type. An exemplar trace showed the time inside the price quote, and an on-demand profile of one Pricing instance showed a rule evaluated once per line pair rather than once per line. The on-call engineer raised trace sampling for that promotion to 100 percent for thirty minutes to confirm the pattern, and the pricing team shipped a fix the same afternoon. The diagnosis took twenty-five minutes, against three hours for a comparable problem before the observability work.

> [!WARNING]
>
> ### Common Pitfall
>
> Debugging by redeployment. A team investigates every production problem by adding log lines and deploying again, two or three times per incident. Each cycle takes an hour and changes timing. Record wide events with enough attributes from the start, and provide scoped, time-limited runtime controls for the rest.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how much production detail is recorded by default.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Wide events for every unit of work, sampled by value | Most request-driven components | Answers unanticipated questions; storage cost managed by sampling |
> | Metrics and error logs only, detail on demand | Low-traffic or low-risk components | Cheap; problems must recur to be diagnosed |
> | Full detail for everything | Short investigations, scoped and time-limited | Complete evidence; high cost and data-protection risk |

<a id="sec-observability-lifecycle"></a>

## 20.5 Observability in the Development Lifecycle

Observability is easiest to get right when it is treated as part of each change rather than as a project of its own. The questions a feature will raise in production are best answered by the developer who writes it, while the code is open. <a href="#fig-20-5">Figure 20.5</a> shows where observability enters each step of delivery.



<a id="fig-20-5"></a>

![Observability in design, coding, review, testing and release](../../assets/diagrams/rendered/ch20-lifecycle.png)

*Figure 20.5: Observability in design, coding, review, testing and release*



<a id="sec_20_5_1"></a>

### 20.5.1 Observability-Driven Development

**Definition.** Observability-driven development is the practice of deciding, while designing a change, how its behaviour in production will be seen and verified, and writing the instrumentation with the code.

**Purpose.** It makes every change answerable in production from its first deployment, and it lets the developer confirm that the change does what was intended for real users rather than only in tests.

**What it includes.** A question asked at design time: “how will we know this works, and how will we know when it does not?”; the attributes added to the wide event and the indicators affected by the change, decided before coding; a feature flag name recorded in telemetry, so that the behaviour of flagged and unflagged requests can be compared (<a href="ch21-designing-for-deployment.md#sec-feature-flags">Section 21.5</a>); the developer watching the change’s telemetry after release as part of finishing the work; and instrumentation included in the definition of done (<a href="ch17-code-quality.md#sec-code-quality">Chapter 17</a>).

**Why it is needed.** Instrumentation added after an incident is shaped by that incident and misses the next one. A developer who never looks at their change in production learns about its behaviour from users or from on-call colleagues, too late and second-hand.

<a id="sec_20_5_2"></a>

### 20.5.2 Telemetry as a Tested Contract

**Definition.** Treating telemetry as a contract means that the events, metric names, attributes and span names a component emits are specified, reviewed and tested like an interface, because dashboards, alerts and other teams depend on them.

**Purpose.** It prevents a refactoring from silently breaking an alert or a dashboard, and it keeps telemetry consistent across components.

**What it includes.** Semantic conventions for names and attributes, preferably those of the open standard in use, extended with the organization’s business attributes (<a href="#sec_20_1_4">Section 20.1.4</a>); tests that run a use case and assert that the expected wide event, metric and span are produced with the right attributes, using an in-memory exporter; checks in the build that flag removed or renamed metrics used by alert rules; review of telemetry changes by the owners of the affected dashboards and alerts; and redaction tests that fail when a field marked as personal or secret appears in telemetry (<a href="ch18-secure-software-design.md#sec_18_5_3">Section 18.5.3</a>).

**Why it is needed.** Telemetry usually breaks without failing anything: a renamed attribute empties a dashboard, and the gap is noticed during the next incident, when the dashboard is needed. Personal data leaks into logs the same way, through an innocent change to an object’s string form.

<a id="sec_20_5_3"></a>

### 20.5.3 Operational Readiness of a Change

**Definition.** Operational readiness is the state in which a component or significant change can be run in production by the people on call: it is observable, has objectives and alerts, has runbooks, and has been seen to fail and recover safely.

**Purpose.** It moves operational concerns into the definition of done for the change, rather than discovering them after release.

**What it includes.** A short readiness checklist for new components and significant changes: indicators and objectives defined; dashboards for the critical journeys; burn-rate alerts with runbooks; health, readiness and diagnostic endpoints (<a href="#sec-operability-hooks">Section 20.2</a>); telemetry contract tests passing; a failure exercised in a pre-production environment, such as a dependency made unavailable; and the on-call team briefed. Lighter versions apply to small changes, where the question is only whether existing telemetry covers the new behaviour. Production readiness reviews across systems are described in the *Solutions Architecture Handbook*, [Section 15.3](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_3).

**Why it is needed.** Components often go live with telemetry designed for the happy path, and the first real failure shows that nobody can tell which requests are affected. A short check at the end of each change costs far less than an unexplained incident.

**Example.** When Payment was extracted into its own service (<a href="../appendices/appendix-a-worked-cases.md#sec_a_5">Appendix A.5</a>), the payment team wrote the readiness checklist into the extraction plan. Before any traffic moved, the new service had indicators for authorization success, latency and reconciliation backlog; burn-rate alerts with runbooks; and telemetry contract tests that asserted every authorization produced one wide event with the attempt identifier, provider, outcome and duration, and no card or token value. A pre-production exercise made the provider unavailable for ten minutes and confirmed that the alert fired, the runbook worked and pending payments were resolved afterwards. During the extraction’s dual-run period, the shared attribute names allowed the same query to compare authorizations through the old and new paths.

> [!WARNING]
>
> ### Common Pitfall
>
> Telemetry outside the review. Instrumentation is added in a separate change after the feature, by someone else, or not at all. Nobody reviews it, and nobody notices when a refactoring removes it. Review telemetry in the same pull request as the behaviour it describes, and test the parts that alerts depend on.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how operational readiness is checked.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Checklist in the definition of done, with tests for telemetry | Most teams and changes | Readiness built in; small cost on every change |
> | Formal readiness review before go-live | New components and high-risk changes | Thorough; slower and periodic |
> | Learn from incidents only | Prototypes and short-lived components | Cheap; operators discover gaps under pressure |

<a id="sec-observability-worked-example"></a>

## 20.6 Worked Example — Making Order Placement Observable

*In practice:* During the annual sale described in <a href="ch19-performance-concurrency.md#sec-performance-worked-example">Section 19.6</a>, the previous year’s diagnosis had taken three hours. Logs were free text, traces stopped at the message broker, alerts fired on CPU and on every dependency error, and nobody could see pool usage or which customers were affected. The on-call engineers received about forty alerts a week, most of which needed no action, and the team learned about two of the year’s five significant incidents from the contact centre.

**Design.** <a href="#tbl-20-2">Table 20.2</a> records the observability design adopted for the Order service and its consumers.

<a id="tbl-20-2"></a>



Table 20.2: Observability design for order placement

| Concern | Decision |
|:---|:---|
| Signals | One wide event per request and per message, with business attributes; RED metrics per operation; traces through the broker |
| Standard | Open-standard API and collector; shared semantic conventions with checkout attributes |
| Objectives | Placement availability and latency at 99.9 % over 28 days; confirmation freshness at 99 % within one minute |
| Alerts | Burn-rate alerts with runbooks; cause metrics on dashboards only |
| Health and diagnostics | Liveness, readiness and build information; protected profiling, pool inspection and dynamic log levels |
| Cost | High-cardinality labels kept out of metrics; traces sampled at five percent, keeping all slow and failed requests |
| Contract | Telemetry contract tests and redaction tests in every build; telemetry reviewed in the same pull request |
| Readiness | Checklist in the definition of done; failure exercise before each new component goes live |



**Alternatives considered.** The team weighed three approaches. Adding more log lines and better log search was the cheapest option, but it would not have connected a request across the broker or shown which attribute the failing requests shared. Buying a monitoring product’s automatic instrumentation was attractive because it needed little code, but it captured technical spans without the business attributes that explain checkout problems, and it tied the instrumentation to one vendor’s agent. Instrumenting the code through an open standard, with automatic instrumentation for frameworks and hand-written attributes for the domain, gave both coverage and meaning, and kept the choice of backend open.

**Migration.** The change was made in four steps over two months. The first added the shared context and trace propagation through the broker, which made traces end to end. The second introduced the wide event for order placement and for each message consumer, with the redaction tests. The third defined the objectives from four weeks of measured data and replaced the CPU and dependency alerts with burn-rate alerts. The fourth added the diagnostic interface and the runtime controls, with their runbook entries.

**Verification.** A game day before the sale injected three faults in pre-production without telling the on-call engineer which: a slow Pricing rule for one promotion, a broker partition that stopped consuming, and a pool exhausted by a slow database query. Each was detected by a burn-rate or freshness alert and diagnosed through wide events, traces and profiles in under twenty minutes. The telemetry contract tests caught two renamed attributes before merge in the first month.

**Result.** Alerts fell from about forty a week to three, and every alert in the following quarter needed action. The median time from alert to diagnosis fell from about two hours to fifteen minutes. During the sale, the slow stock partition described in <a href="ch19-performance-concurrency.md#sec-performance-worked-example">Section 19.6</a> was found in four minutes. The team has since learned about every significant incident from its own alerts rather than from customers, and telemetry costs stayed within the budget agreed with the platform team.

> [!NOTE]
>
> ### Review Checklist — Observability and Operability
>
> - Code emits structured events, metrics and traces with shared context through a vendor-neutral standard.
> - Wide events carry the business attributes needed to separate one population of requests from another.
> - Metric labels are bounded, traces are sampled to keep slow and failed requests, and telemetry volume has a budget.
> - Components expose health, readiness, diagnostics and runtime controls, secured, audited and time-limited.
> - Each component has indicators computed from its own telemetry and a small number of objectives.
> - Alerts are on objective burn rates or user-visible symptoms, each with a runbook; causes stay on dashboards.
> - Production profiles and exemplar traces are available to diagnose hot paths and contention.
> - Telemetry names and attributes follow shared conventions and are tested; redaction is tested.
> - Instrumentation and operational readiness are part of the definition of done for each change.

<a id="sec_20_7"></a>

## 20.7 Chapter Review

<a id="sec_20_7_1"></a>

### 20.7.1 Key Takeaways

- Observability, understanding a system’s state from its outputs, depends on instrumentation designed into the code: structured events, metrics and traces through vendor-neutral libraries.
- Telemetry has a cost; design for useful high-cardinality attributes while controlling volume through sampling.
- Operability hooks, such as health and readiness signals, access-controlled diagnostics and safe runtime controls, are built by developers, not added by operations.
- Service-level objectives turn signals into decisions: alert on the burn rate of an error budget, not on CPU or on every dependency error.
- Treat observability as part of every change: tested telemetry contracts and an operational readiness check in the definition of done.

<a id="sec_20_7_2"></a>

### 20.7.2 Review Questions

1.  Why are wide structured events with traces more useful than free-text logs when a failure was not anticipated (<a href="#sec-instrumentation">Section 20.1</a>)?
2.  What is the difference between a health signal and a readiness signal, and what can go wrong when they are confused (<a href="#sec-operability-hooks">Section 20.2</a>)?
3.  How does an error budget decide whether a team works on features or on reliability, and how do burn-rate alerts use it (<a href="#sec-component-slos">Section 20.3</a>)?
4.  In <a href="#sec-observability-worked-example">Section 20.6</a>, which changes reduced alerts from about forty a week to three and the time to diagnosis from two hours to fifteen minutes?

<a id="sec_20_8"></a>

## 20.8 Further Reading

<!-- library:further-reading ch20 -->

- Majors, C., Fong-Jones, L. and Miranda, G. *Observability Engineering*. O’Reilly, 2022. Observability, structured events, high-cardinality analysis and service-level objectives.
- Majors, C. et al. *Observability Engineering*, 2nd ed. O’Reilly, 2026. The revised edition, extended to AI-assisted development and AI systems in production.
- Flanders, S. *Mastering OpenTelemetry and Observability*. Wiley, 2025. Vendor-neutral instrumentation, collectors and semantic conventions.
- Riedesel, J. *Software Telemetry*. Manning, 2021. Designing, operating and governing telemetry pipelines.
- Hidalgo, A. *Implementing Service Level Objectives*. O’Reilly, 2020. Indicators, objectives, error budgets and burn-rate alerting.
- Blank-Edelman, D. N. *Becoming SRE*. O’Reilly, 2024. Introducing reliability practices, objectives and incident learning in a team.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 14](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch14-observability-reliability-and-sre.md): telemetry architecture, service-level management, incident response and reliability engineering across systems.
- Section 20.1 in the security trilogy: *Detection and Incident Response Handbook*, [Section 5.1, Log Sources and Coverage](https://github.com/cesarcastrocuba/handbook-detection-response/blob/read/manuscript/chapters/ch05-security-telemetry-architecture.md#sec-telemetry-sources-coverage) and [Chapter 9, Cloud and SaaS Detection](https://github.com/cesarcastrocuba/handbook-detection-response/blob/read/manuscript/chapters/ch09-cloud-saas-detection.md#sec-cloud-saas-detection).
- Section 20.4 in the security trilogy: *Detection and Incident Response Handbook*, [Chapter 6, Detection Engineering](https://github.com/cesarcastrocuba/handbook-detection-response/blob/read/manuscript/chapters/ch06-detection-engineering.md#sec-detection-engineering) and [Chapter 12, Triage, Investigation and Case Management](https://github.com/cesarcastrocuba/handbook-detection-response/blob/read/manuscript/chapters/ch12-triage-investigation-case-management.md#sec-triage-investigation-case-management).

---

← [19. Performance and Concurrency by Design](ch19-performance-concurrency.md) · [Contents](../../README.md) · [21. Designing for Deployment](ch21-designing-for-deployment.md) →
