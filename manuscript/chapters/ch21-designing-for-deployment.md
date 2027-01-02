← [20. Observability and Operability by Design](ch20-observability-operability.md) · [Contents](../../README.md) · [22. Architecture as Code and Living Documentation](ch22-architecture-as-code.md) →

<a id="sec-designing-for-deployment"></a>

# 21. Designing for Deployment

A system that cannot be deployed safely and often cannot be improved quickly. Every week that a finished change waits for a release window is a week without feedback, and every release that bundles many changes is harder to test, diagnose and reverse. How easily a change reaches production depends less on the pipeline than on decisions made inside the application: how it reads configuration, what state it keeps, how it starts and stops, how it is packaged, how changes are integrated, and whether new behaviour can be released separately from new code. This chapter covers cloud-native application principles, configuration and environment parity, packaging and containers, trunk-based development and continuous delivery, and feature flags with progressive delivery. <a href="ch03-quality-attribute-tactics.md#sec-deployability-operability">Section 3.6</a> introduced deployability tactics; the *Solutions Architecture Handbook* covers infrastructure and cloud architecture in its [Chapter 12](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch12-infrastructure-and-cloud-architecture.md) and delivery pipelines, release strategies and operations in its [Chapter 15](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md). This chapter covers how the design and code of one system make it deployable.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - Deployments are rare, manual or risky, and releases are batched to reduce the pain.
> - The same build behaves differently in each environment, and the causes are hard to find.
> - Long-lived branches produce painful merges and late integration defects.
> - The team wants to release features to some users before all, or to turn them off without a deployment.

> [!TIP]
>
> ### Key Takeaway
>
> Design applications to be disposable, stateless where possible and configured by their environment. Build one immutable artifact and promote it unchanged through environments that differ only in configuration. Integrate small changes into the main branch continuously, keep it releasable at all times, and separate deployment from release with feature flags and progressive delivery that limit the impact of every change.

<a id="sec-cloud-native-principles"></a>

## 21.1 Cloud-Native Application Principles

Cloud platforms move, restart and scale application instances at will. Applications that assume a fixed host, a long life or local state fight the platform; applications designed for it gain elasticity and resilience for free. The principles are not specific to any one cloud or platform; they describe how an application should behave so that any modern runtime, from a container orchestrator to a managed application service, can operate it without special handling. <a href="#fig-21-1">Figure 21.1</a> shows the principles and what they enable.



<a id="fig-21-1"></a>

![Cloud-native application principles and the platform behaviours they enable](../../assets/diagrams/rendered/ch21-cloud-native.png)

*Figure 21.1: Cloud-native application principles and the platform behaviours they enable*



Cloud-native principles are applied within an enterprise cloud strategy that decides which providers, regions and services are allowed. The *Enterprise Architecture Handbook* covers that strategy in [Section 14.1](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch14-cloud-and-platform-strategy.md#sec-enterprise-cloud-strategy).

<a id="sec_21_1_1"></a>

### 21.1.1 Statelessness and Externalized State

**Definition.** A stateless application instance keeps no data between requests that another instance would need. Externalized state is kept in backing services, such as databases, caches and object stores.

**Purpose.** Statelessness lets the platform add, remove and replace instances without losing data or sessions (Davis).

**What it includes.** Session data in a shared store or in signed client tokens rather than in instance memory; files written to object storage rather than to local disks; caches that tolerate the loss of an instance; work in progress recorded in durable queues or databases (<a href="ch14-messaging-events.md#sec-messaging-events">Chapter 14</a> and <a href="ch15-distributed-workflows-resilience.md#sec-distributed-workflows">Chapter 15</a>); and explicit treatment of components that must be stateful, such as databases or stream processors, which are run as platform services or with dedicated patterns for stateful workloads (Ibryam and Huß).

**Why it is needed.** Instances that hold state turn every restart, scale-in and deployment into a potential loss of data. Sticky sessions and local files are the most common reasons that “cloud” systems cannot scale or deploy without downtime.

<a id="sec_21_1_2"></a>

### 21.1.2 Disposability: Fast Start and Graceful Shutdown

**Definition.** Disposability is the property of instances that can be started quickly and stopped at any moment without harm.

**Purpose.** It lets the platform scale rapidly, replace unhealthy instances and roll out new versions continuously.

**What it includes.** Fast startup, measured in seconds, with heavy initialization deferred or done asynchronously and reported through readiness (<a href="ch20-observability-operability.md#sec-operability-hooks">Section 20.2</a>); graceful shutdown on termination signals, stopping acceptance of new work, finishing or returning in-flight work and closing connections; idempotent processing, so that work interrupted by shutdown can be redone safely (<a href="ch14-messaging-events.md#sec-delivery-semantics">Section 14.6</a>); and robustness against sudden termination without a signal, since hardware and processes can fail.

**Why it is needed.** Slow-starting instances make autoscaling useless during spikes and deployments slow. Instances that cannot stop cleanly lose requests and messages on every deployment.

<a id="sec_21_1_3"></a>

### 21.1.3 Backing Services and Explicit Dependencies

**Definition.** Backing services are the resources an application uses over the network, such as databases, brokers and other services, treated as attached resources identified by configuration. Explicit dependencies are declared libraries and tools packaged with the application.

**Purpose.** It makes an application portable between environments and lets a backing service be replaced by changing configuration, not code.

**What it includes.** Connection details for every backing service supplied by configuration (<a href="#sec-configuration">Section 21.2</a>); no assumption that a service runs on the same host; declared and pinned library dependencies (<a href="ch18-secure-software-design.md#sec-supply-chain">Section 18.6</a>); no reliance on tools installed on the host; and the principles summarized by the Twelve-Factor App methodology, a widely cited labelled example of these ideas (Davis).

**Why it is needed.** Implicit dependencies on hosts and locally installed tools make deployments fragile and environments inconsistent. Explicit, attached dependencies make each instance self-contained.

<a id="sec_21_1_4"></a>

### 21.1.4 Elasticity and Platform Contracts

**Definition.** Elasticity is the ability to change capacity by adding or removing instances in response to load. The platform contract is the set of behaviours an application provides so that the platform can manage it.

**Purpose.** It lets capacity follow demand and lets the platform operate many applications uniformly.

**What it includes.** Horizontal scaling by instance count rather than larger machines; metrics suitable for scaling decisions, such as concurrency or queue depth rather than CPU alone; declared resource requests and limits; health, readiness and shutdown behaviour (<a href="ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">Section 15.5</a> and <a href="ch20-observability-operability.md#sec-operability-hooks">Section 20.2</a>); telemetry in standard formats (<a href="ch20-observability-operability.md#sec-instrumentation">Section 20.1</a>); and avoidance of designs that require a fixed number of instances, except where leader election handles single-instance tasks (<a href="ch15-distributed-workflows-resilience.md#sec-sidecar-ambassador">Section 15.6</a>). Platform architecture is covered in the *Solutions Architecture Handbook*, [Chapter 17](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch17-platform-architecture.md).

**Why it is needed.** A platform can only manage what it can observe and control. Applications that keep the contract are deployed, scaled and healed automatically; those that break it need manual care.

Each cloud-native principle asks something of the application and gives something back to the platform.

<a id="tbl-21-1"></a>



Table 21.1: Cloud-native principles: what the application gives and gets

| Principle | The application must | The platform can then |
|:---|:---|:---|
| Statelessness | Keep state in backing services | Route any request to any instance |
| Disposability | Start fast and shut down gracefully | Replace and reschedule instances freely |
| Explicit backing services | Take addresses and credentials from configuration | Swap or move services without code changes |
| Elasticity | Scale by adding identical instances | Add and remove capacity with load |



**Example.** The Order service keeps no session state: the BFF holds a signed session token and all order state lives in Ordering’s database. Invoice PDFs are written to object storage. Instances start in four seconds and report readiness after connection pools are warm. On termination, an instance stops accepting requests, finishes in-flight requests within fifteen seconds and stops its message consumers, whose unacknowledged messages are redelivered to other instances. The platform scales instances on in-flight request count.

> [!WARNING]
>
> ### Common Pitfall
>
> Sticky sessions as a scaling strategy. The load balancer pins each user to an instance that holds their basket in memory. Every deployment and scale-in empties baskets, so deployments are scheduled at night. Externalize session state, and deploy whenever a change is ready.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where a component keeps request-spanning state.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Shared backing store | Most session and work state | Instances disposable; extra dependency and latency |
> | Signed client-side tokens | Small, non-sensitive session data | No server storage; size limits and revocation issues |
> | Instance memory with stateful patterns | Stateful workloads such as stream processing | Fast local access; complex rebalancing and recovery |

<a id="sec-configuration"></a>

## 21.2 Configuration and Environment Parity

The same artifact should run in every environment, with differences confined to configuration. Achieving that requires discipline about what is configuration, where it comes from and how environments are kept alike. The goal is that a test result in one environment is evidence about the next, and that the differences between environments are few, intended and written down rather than discovered during an incident. <a href="#fig-21-2">Figure 21.2</a> shows one artifact promoted through environments with configuration injected at each.



<a id="fig-21-2"></a>

![One immutable artifact promoted through environments with injected configuration](../../assets/diagrams/rendered/ch21-config.png)

*Figure 21.2: One immutable artifact promoted through environments with injected configuration*



<a id="sec_21_2_1"></a>

### 21.2.1 Separating Configuration from Code

**Definition.** Configuration is everything that varies between deployments of the same code, such as connection details, credentials, resource sizes and environment-specific settings.

**Purpose.** Separating it from code allows one build to run anywhere and keeps environment differences visible and reviewable.

**What it includes.** Configuration supplied at deployment or runtime through environment variables, mounted files or a configuration service; no environment names in code paths, such as “if production”; secrets kept in a secret store rather than ordinary configuration (<a href="ch18-secure-software-design.md#sec-secrets-crypto">Section 18.5</a>); typed, validated configuration loaded at startup so that invalid settings fail fast; defaults that are safe; and configuration stored as code in version control, reviewed like any other change (<a href="ch22-architecture-as-code.md#sec-architecture-as-code">Chapter 22</a>).

**Why it is needed.** Configuration compiled into builds forces a rebuild per environment, so the artifact tested is not the artifact deployed. Settings scattered across code are easy to get wrong and hard to audit.

<a id="sec_21_2_2"></a>

### 21.2.2 Environment Parity

**Definition.** Environment parity is the degree to which development, test, staging and production environments use the same kinds and versions of backing services, platform and configuration mechanisms.

**Purpose.** It makes tests in earlier environments predictive of behaviour in production.

**What it includes.** The same database engine and version in all environments, run in containers for development and tests where needed (<a href="ch16-testable-architecture.md#sec-integration-component-tests">Section 16.4</a>); the same platform and deployment mechanism; the same configuration mechanism with different values; infrastructure defined as code so that environments are created from the same definitions; small and explicit differences, such as scale and data, which are documented; and short gaps in time between writing code and deploying it, which is also a form of parity (Humble and Farley).

**Why it is needed.** “It worked in staging” usually means staging differed in a way nobody recorded. Parity removes the differences that matter and makes the remaining ones known.

<a id="sec_21_2_3"></a>

### 21.2.3 Dynamic Configuration

**Definition.** Dynamic configuration is configuration that can change while the application runs, without a restart or redeployment.

**Purpose.** It allows operators to adjust behaviour, such as limits, timeouts or log levels, quickly in response to conditions.

**What it includes.** A configuration service or watched files from which applications reload selected settings; a clear separation between static settings, read at startup, and dynamic ones; validation of new values before they take effect; audit of who changed what and when; propagation delays and consistency across instances; and treating changes to dynamic configuration with the same care as code changes, since configuration errors are a frequent cause of outages (the *Solutions Architecture Handbook*, [Section 15.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_2)).

**Why it is needed.** Some decisions must be changed in seconds, during an incident, without waiting for a pipeline. Without controls, however, dynamic configuration becomes an unreviewed path to production outages.

<a id="sec_21_2_4"></a>

### 21.2.4 Database and Schema Changes in Deployment

**Definition.** Deploying schema changes is the coordination of database structure changes with application versions so that deployments need no downtime and can be rolled back.

**Purpose.** It removes the database as the reason that deployments must be large, rare and scheduled.

**What it includes.** Versioned migration scripts kept with the code and applied automatically by the deployment (<a href="ch10-data-design.md#sec-schema-evolution">Section 10.7</a>); expand-and-contract changes, in which new structures are added, both old and new application versions work during the transition, and old structures are removed only later; backward-compatible changes in each deployment, so that the previous application version still works if a rollback is needed; separate accounts for migrations and for the application (<a href="ch18-secure-software-design.md#sec-secure-design-principles">Section 18.2</a>); and data migrations run as background jobs where volumes are large. [Section 15.6](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_6) of the *Solutions Architecture Handbook* walks through a breaking schema change without downtime.

<a href="#tbl-21-2">Table 21.2</a> shows the typical sequence for renaming a column without downtime.

<a id="tbl-21-2"></a>



Table 21.2: Expand-and-contract sequence for renaming a column

| Step | Database | Application |
|:---|:---|:---|
| 1\. Expand | Add the new column, nullable | Old version unchanged |
| 2\. Dual write | Both columns present | New version writes both, reads old |
| 3\. Backfill | Copy existing values in batches | Unchanged |
| 4\. Switch reads | Both columns present | Next version reads new, still writes both |
| 5\. Contract | Drop the old column | Version that no longer references it |



**Why it is needed.** A schema change that requires the old and new application to be swapped at the same moment forces downtime and makes rollback impossible. Expand-and-contract turns it into a sequence of safe deployments.

**Example.** Ordering’s container image is built once per commit and promoted unchanged from the test environment to staging and production. Each environment supplies its configuration through mounted files generated from a version-controlled repository, and credentials through the secret store. Configuration is loaded into typed objects at startup and invalid values stop the instance before it reports readiness. When order numbers changed format, a column was added, written by the new version and backfilled in the background, read by the following version, and the old column was dropped three releases later.

<a id="sec_21_2_5"></a>

### 21.2.5 Local Development Environments

**Definition.** A local development environment is the set of tools, services and data a developer uses to run, debug and test a component on their own machine or in a personal remote workspace before pushing a change.

**Purpose.** Most feedback a developer receives comes from the local environment. When it is fast and close to production, defects are found minutes after they are written; when it is slow, fragile or very different from production, developers push untested changes and rely on shared environments that become bottlenecks.

**What it includes.** A single documented command that starts the component with its backing services — database, broker, cache — in containers at the versions used in production (<a href="#sec_21_2_2">Section 21.2.2</a>). Fakes or recorded responses for external providers that cannot run locally, verified by the same contract tests as the real adapters (<a href="ch16-testable-architecture.md#sec-contract-testing">Section 16.5</a>). Seed data that is realistic in shape but contains no production personal data. The same configuration mechanism as other environments, with local values in a file that is not committed. Hot reload or fast restart, so that a change can be seen in seconds. A health check that confirms the environment is working, and a troubleshooting page for the common failures. And, for large systems, the ability to run one component locally against shared dependencies in a development environment, rather than the whole system on one laptop.

**Why it is needed.** “It works on my machine” is the symptom of an environment that differs from production in versions, configuration or data. Teams without a reproducible local environment spend new developers’ first days on setup, queue for shared test environments and discover integration problems late. The local environment is part of the architecture’s developer experience (<a href="ch24-socio-technical-architecture.md#sec_24_4_4">Section 24.4.4</a>).

**Example.** A new developer on the Order service runs one command that starts the service with a containerized database at the production major version, a broker, and a fake payment provider generated from the provider’s contract fixtures. The setup takes under ten minutes from a fresh clone, and the same containers are used by the integration tests in the pipeline.

<a id="sec_21_2_6"></a>

### 21.2.6 Environments and Promotion

**Definition.** An environment is a running instance of a component and its dependencies used for one purpose, such as development, testing, staging or production. Promotion is the movement of one verified artifact from one environment to the next.

**Purpose.** A deliberate set of environments gives each kind of verification a place to run, and promotion of the same artifact makes the evidence gathered in one environment valid for the next.

**What it includes.** A small number of long-lived environments, each with a stated purpose: a shared integration or test environment for automated suites against real dependencies, a staging or pre-production environment that mirrors production’s topology for performance, fault-injection and release rehearsal, and production. Ephemeral environments created per pull request or per branch from the same deployment descriptors, with seeded test data, and destroyed automatically when the change merges. The same immutable artifact promoted through every environment, with only configuration and secrets differing (Sections <a href="#sec_21_2_1">21.2.1</a> and <a href="#sec_21_3_1">21.3.1</a>). Configuration per environment kept as version-controlled files with a documented list of permitted differences, such as sizes, endpoints and feature-flag defaults (<a href="#sec_21_2_2">Section 21.2.2</a>). Data per environment: synthetic or masked data outside production, never copies of personal data, and migrations rehearsed on realistically sized data in staging. Gates between environments defined by evidence, such as passing contract, performance and smoke tests, rather than by a person copying files. And a clear statement of which tests run where, linked to the test catalogue of <a href="ch16-testable-architecture.md#sec_16_8_1">Section 16.8.1</a>. The *Solutions Architecture Handbook* covers environment strategy, segregation and activities per environment across systems in Sections [15.1.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_1_4) and [15.1.5](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_1_5), and test environments and data in [Section 16.2](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch16-testing-and-quality-verification.md#sec_16_2).

**Why it is needed.** Environments tend to multiply and drift: each team adds one for a project, nobody removes it, and each differs from production in ways that hide defects. A component rebuilt for each environment has never been tested in the form that reaches production. Shared test environments become queues in which teams wait for each other, which ephemeral environments remove.

**Example.** The checkout has three long-lived environments: integration, where contract and adapter suites run against real brokers and databases; pre-production, sized at a quarter of production with the same topology, where nightly load, soak and fault-injection tests run; and production. Every pull request to the storefront or the Order service gets an ephemeral environment with the changed component, fakes for the payment provider and seeded orders, created in about four minutes and removed on merge; product owners review changes there before they merge. One image per commit is promoted from integration to pre-production to production by the pipeline when each stage’s tests pass. Pre-production uses synthetic customers and masked historical orders, and the schema migration for each release is rehearsed there on a full-size copy of the masked data.

> [!WARNING]
>
> ### Common Pitfall
>
> One build per environment. The pipeline builds separately for test, staging and production, with environment-specific settings compiled in. A defect appears only in the production build, which was never tested. Build once, configure at deployment, and promote the same artifact.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how configuration reaches an application.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Environment variables or mounted files at deployment | Most static settings | Simple and reviewable; changes need a redeployment |
> | Configuration service with dynamic reload | Settings that must change quickly | Fast change; needs validation, audit and care |
> | Compiled into the build | Values identical in every environment | Simplest; any difference forces separate builds |

<a id="sec-packaging-containers"></a>

## 21.3 Packaging and Containers

The artifact a team builds is the unit that is tested, deployed and rolled back. How it is packaged decides what it contains, how reproducible it is and how much it exposes. Packaging is often left to whoever writes the first build script, but its consequences for startup time, security and rollback make it a design decision that deserves the same review as code. <a href="#fig-21-3">Figure 21.3</a> shows the layers of a container image and the practices that keep it lean and safe.



<a id="fig-21-3"></a>

![A container image built in stages, with its layers and practices](../../assets/diagrams/rendered/ch21-containers.png)

*Figure 21.3: A container image built in stages, with its layers and practices*



The packaging choices of one system depend on the platforms the enterprise offers and supports. The *Enterprise Architecture Handbook* covers the enterprise platform portfolio in [Section 14.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch14-cloud-and-platform-strategy.md#sec-platform-portfolio).

<a id="sec_21_3_1"></a>

### 21.3.1 Immutable Artifacts

**Definition.** An immutable artifact is a versioned build output that is never changed after it is created; any change produces a new artifact with a new version.

**Purpose.** It guarantees that what was tested is exactly what is deployed, and that any previous version can be redeployed exactly.

**What it includes.** One artifact per commit, identified by version and content digest; storage in an artifact registry with retention rules; promotion between environments by reference rather than by rebuilding (Humble and Farley); no patching of running instances, which are replaced instead; signatures, provenance and a bill of materials attached to each artifact (<a href="ch18-secure-software-design.md#sec-supply-chain">Section 18.6</a>); and rollback implemented as deploying the previous artifact.

**Why it is needed.** Mutable deployments, where files are copied onto servers and patched in place, drift over time until no two servers are alike and nobody can say what is running. Immutable artifacts make the running system knowable.

<a id="sec_21_3_2"></a>

### 21.3.2 Container Images

**Definition.** A container image packages an application with its runtime and dependencies into layers that run identically on any compatible host, isolated from other processes.

**Purpose.** It provides a standard, portable unit of deployment that platforms can schedule, scale and replace uniformly.

**What it includes.** One main process per container, with helpers as sidecars where needed (<a href="ch15-distributed-workflows-resilience.md#sec-sidecar-ambassador">Section 15.6</a>); multi-stage builds that compile in one stage and copy only the results into a minimal runtime image; small, maintained base images; ordering of layers so that rarely changing layers are cached; no secrets in images; running as a non-root user with a read-only file system where possible; and pinned base images updated regularly (Nickoloff). Docker and other container tools are labelled examples.

**Why it is needed.** Large images with build tools, shells and unused packages are slow to distribute and offer attackers more to use. Lean images start faster, scan cleaner and change less.

<a id="sec_21_3_3"></a>

### 21.3.3 Deployment Descriptors and Workload Shape

**Definition.** Deployment descriptors declare how a packaged application is run: its replicas, resources, health checks, configuration, network exposure and update strategy.

**Purpose.** They make the runtime shape of a component explicit, versioned and reviewable alongside its code.

**What it includes.** Declared resource requests and limits; health, readiness and startup probes (<a href="ch15-distributed-workflows-resilience.md#sec-bulkheads-backpressure">Section 15.5</a>); rolling update parameters, such as how many instances may be unavailable during a deployment; disruption budgets that limit voluntary evictions; placement rules for spreading instances across failure zones; configuration and secret references (<a href="#sec-configuration">Section 21.2</a>); and patterns for jobs, scheduled tasks and stateful workloads (Ibryam and Huß). Container orchestration platforms, such as Kubernetes, are labelled examples.

**Why it is needed.** The same image can be run safely or dangerously depending on these settings. Declared in version control and reviewed by the team that owns the component, they become part of its design.

<a id="sec_21_3_4"></a>

### 21.3.4 Choosing a Packaging Model

**Definition.** The packaging model is the form in which a component is delivered to its runtime, such as a container image, a function package, a platform-specific bundle or a virtual machine image.

**Purpose.** Matching the model to the workload balances control, operational effort and cost.

**What it includes.** Container images for long-running services on an orchestration platform; function packages for event-driven, intermittent workloads on serverless platforms, with constraints on execution time, startup latency and local state; platform-as-a-service bundles where a managed runtime is enough; virtual machine images for software that needs full operating-system control; and consistency across a portfolio, so that teams share tooling. Infrastructure choices across systems are covered in the *Solutions Architecture Handbook*, [Chapter 12](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch12-infrastructure-and-cloud-architecture.md).

**Why it is needed.** No packaging model fits every workload. Choosing per workload, within a small set the organization supports, avoids both forcing intermittent jobs onto always-on services and scattering teams across many incompatible platforms.

**Example.** Ordering is built in a multi-stage container build: a build stage compiles and tests, and the runtime stage copies the application onto a minimal base image, running as a non-root user with a read-only file system. The image is 90 megabytes, against 700 for the previous image built on a full operating system. Its deployment descriptor declares resources, probes, a rolling update that keeps all capacity available, and spreading across three zones. The nightly payment reconciliation runs as a scheduled job from the same image.

> [!WARNING]
>
> ### Common Pitfall
>
> Treating containers as small virtual machines. A team runs the application, a cron daemon, a log shipper and an SSH server in one container, and patches it by logging in. The image is unique, unreproducible and exposed. Run one process per container, rebuild to change, and use the platform for scheduling and logs.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a component is packaged and run.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Container on an orchestration platform | Long-running services with steady load | Control and portability; platform to operate |
> | Serverless function | Intermittent, event-driven work | Little operations and pay per use; limits on runtime and startup |
> | Managed application platform | Standard web workloads with modest needs | Simple; less control and some lock-in |

<a id="sec-trunk-based-cd"></a>

## 21.4 Trunk-Based Development and Continuous Delivery

Deployment becomes routine when every change is small, integrated immediately and verified automatically. The practices are old and well documented; what makes them work is an architecture and a codebase that let small changes be made, tested and released on their own. Trunk-based development and continuous delivery make that the normal way of working. <a href="#fig-21-4">Figure 21.4</a> shows the flow from commit to a releasable artifact.



<a id="fig-21-4"></a>

![Trunk-based development feeding a deployment pipeline](../../assets/diagrams/rendered/ch21-pipeline.png)

*Figure 21.4: Trunk-based development feeding a deployment pipeline*



<a id="sec_21_4_1"></a>

### 21.4.1 Trunk-Based Development

**Definition.** Trunk-based development is a branching model in which developers integrate small changes into a single main branch, the trunk, at least daily, using short-lived branches if any.

**Purpose.** It keeps integration continuous, so that conflicts and integration defects are found within hours rather than at the end of a feature.

**What it includes.** Branches that live for hours or a day or two, merged after review (<a href="ch17-code-quality.md#sec-code-review">Section 17.3</a>); no long-lived feature or release branches for development; incomplete features hidden behind flags or abstractions rather than kept on branches (<a href="#sec-feature-flags">Section 21.5</a>); a trunk that builds and passes tests at all times, with broken builds fixed or reverted immediately; and release branches, where needed, cut from the trunk for stabilization only, with fixes made on the trunk first. Research on delivery performance links trunk-based development to higher throughput and stability (Forsgren, Humble and Kim).

**Why it is needed.** Long-lived branches defer integration, and deferred integration grows in cost faster than the branch grows in size. Teams with weeks-old branches spend days merging and testing what should have been integrated in minutes.

<a id="sec_21_4_2"></a>

### 21.4.2 The Deployment Pipeline

**Definition.** A deployment pipeline is the automated sequence of stages that takes every change from commit to a releasable artifact, providing feedback at each stage (Humble and Farley).

**Purpose.** It makes every change verifiable in the same way, quickly, and makes release a business decision rather than a technical event.

**What it includes.** A commit stage that compiles, runs unit tests and static checks in minutes (<a href="ch17-code-quality.md#sec-static-analysis">Section 17.4</a>); acceptance stages with component, contract and integration tests (<a href="ch16-testable-architecture.md#sec-testable-architecture">Chapter 16</a>); security and performance checks (<a href="ch18-secure-software-design.md#sec-verification-standards">Section 18.7</a> and <a href="ch16-testable-architecture.md#sec-performance-testing">Section 16.7</a>); automatic deployment to test environments; one-click or automatic deployment to production; the same deployment process for every environment; and visibility of each artifact’s progress and evidence. Pipeline architecture across systems is covered in the *Solutions Architecture Handbook*, [Section 15.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_1).

**Why it is needed.** Manual steps between commit and production are slow, error-prone and skipped under pressure. An automated pipeline makes the safe path the easy path.

<a id="sec_21_4_3"></a>

### 21.4.3 Continuous Delivery and Continuous Deployment

**Definition.** Continuous delivery keeps software releasable at any time, with deployment to production requiring only a decision. Continuous deployment goes further, deploying every change that passes the pipeline automatically.

**Purpose.** Both reduce the batch size of releases, which lowers risk per release and shortens the time from idea to feedback.

**What it includes.** Small, frequent releases; automated verification sufficient to trust a green pipeline; deployment strategies such as rolling, blue–green and canary deployments (the *Solutions Architecture Handbook*, [Section 15.1](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_1)); automatic rollback on failed health or objective checks; change approval integrated into the pipeline as evidence rather than meetings, where regulation allows (the *Solutions Architecture Handbook*, [Section 15.4](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md#sec_15_4)); and measures such as deployment frequency, change lead time, change fail rate, failed deployment recovery time and deployment rework rate (DORA; <a href="ch24-socio-technical-architecture.md#sec_24_4_1">Section 24.4.1</a>).

The deployment strategies compared in <a href="#tbl-21-3">Table 21.3</a> differ in how they expose a new version and how quickly they can reverse it.

<a id="tbl-21-3"></a>



Table 21.3: Deployment strategies and their rollback characteristics

| Strategy | How it works | Rollback |
|:---|:---|:---|
| Rolling | Instances replaced in small batches | Roll forward or redeploy previous version, in minutes |
| Blue–green | New version deployed beside the old; traffic switched at once | Switch traffic back, in seconds |
| Canary | Small share of traffic sent to the new version and compared | Stop the canary, affecting few users |



**Why it is needed.** Large, infrequent releases combine many changes, so failures are frequent and hard to diagnose. Small, frequent releases fail less often and are easier to fix when they do.

<a id="sec_21_4_4"></a>

### 21.4.4 Architecture for Independent Deployment

**Definition.** Independent deployability is the property of components that can be deployed without coordinating with the deployment of others.

**Purpose.** It lets each team deliver at its own pace and keeps a failure in one component’s release from blocking all others.

**What it includes.** Backward-compatible interfaces and evolution rules for APIs and events (<a href="ch12-api-design.md#sec-api-evolution">Section 12.4</a> and <a href="ch14-messaging-events.md#sec-event-schemas">Section 14.5</a>); consumer-driven contracts that gate deployment (<a href="ch16-testable-architecture.md#sec-contract-testing">Section 16.5</a>); expand-and-contract for schema changes (<a href="#sec-configuration">Section 21.2</a>); avoidance of shared libraries that force lockstep upgrades (<a href="ch06-modularity.md#sec-module-communication">Section 6.4</a>); tolerance of mixed versions during rolling deployments; and a separate pipeline per component. A modular monolith can achieve much of the benefit with one pipeline if modules can be changed and tested independently (<a href="ch06-modularity.md#sec-modularity">Chapter 6</a>).

**Why it is needed.** Services that must be deployed together are a distributed monolith: they have the costs of distribution without the benefit of independent change. Architecture, not tooling, decides whether deployments can be independent.

**Example.** Ordering’s developers merge to the trunk several times a day after review. The pipeline runs the commit stage in four minutes and the full set of stages in nineteen, then deploys automatically to production through a canary that receives five percent of traffic for ten minutes; if error rates or p99 latency exceed the stable version’s, the canary is rolled back automatically. The team deploys about fifteen times a week, and its change failure rate is under five percent. A change to the pricing module that was still in progress was merged daily behind an abstraction for two weeks, invisible to customers, until the new implementation was complete and the old one was removed in a final small change.

<a id="sec_21_4_5"></a>

### 21.4.5 Versioning Releases and Change Logs

**Definition.** Release versioning is the scheme by which each deployable artifact and each published contract is identified, and the change log is the record of what changed between versions, written for the people who consume or operate the component.

**Purpose.** When deployments happen many times a day, people still need to know what is running, what changed and which change introduced a problem. Versions and change logs connect a running instance to the exact source, the decisions behind it and the consumers it may affect.

**What it includes.** An immutable identifier for every artifact built by the pipeline, derived from the commit, recorded in the artifact’s metadata and exposed by the running instance on its diagnostic endpoint (<a href="ch20-observability-operability.md#sec_20_2_2">Section 20.2.2</a>). Semantic versions for things that others depend on — libraries, API specifications, event schemas — where a major version signals a breaking change (<a href="ch12-api-design.md#sec-api-evolution">Section 12.4</a>). Release notes or change logs generated from commit messages or pull-request labels, grouped by consumer-relevant categories such as new features, fixes, deprecations and breaking changes. Deployment records that link each production deployment to its version, change log, pipeline run and approver, for audit and incident investigation. And a distinction between deploying a version and releasing a feature: with flags, the change log of a deployment may list code that is not yet active (<a href="#sec_21_5_1">Section 21.5.1</a>).

**Why it is needed.** Without version identifiers on running instances, the first minutes of every incident are spent establishing what is deployed. Without change logs, consumers of an API or library discover changes when their code breaks, and operators cannot tell which of the day’s twenty deployments to roll back.

**Example.** Each Order service image is tagged with its commit hash and build number; the `/info` endpoint returns them with the list of active flags. The pipeline generates a change log from pull-request labels for each deployment and publishes the API specification’s change log separately to consumers. During an incident, the on-call engineer identified the deployment that introduced a latency regression within two minutes from the deployment records.

<a id="sec_21_4_6"></a>

### 21.4.6 Branching Strategies: GitFlow, Short-Lived Feature Branches and Trunk-Based Development

**Definition.** A branching strategy is the team’s agreed rule for where changes are made, how long they live apart from the main line and how they reach a release. The three common strategies are GitFlow, short-lived feature branches merged through review, and trunk-based development.

**Purpose.** The strategy decides how often code is integrated and how releases are assembled, so it shapes delivery speed, merge risk and the deployment architecture as much as any design decision.

**What it includes.** GitFlow, described by Vincent Driessen in 2010, keeps a `develop` branch for integration and a `main` branch for released code, with feature branches from `develop`, release branches for stabilizing a version and hotfix branches from `main`; it suits software released in numbered versions that must be maintained in parallel, such as installed products, libraries and mobile apps waiting for store review. Short-lived feature branches, merged to the main line through a pull request within a day or two, keep review and continuous integration together and are the usual form of trunk-based development in teams that require review; GitHub Flow, the workflow documented by GitHub, is this strategy: one long-lived `main` branch that is always deployable, short-lived branches for each change, review in a pull request and deployment after merge. GitLab Flow adds environment or release branches to the same model. Trunk-based development commits to the main line at least daily and hides incomplete work behind flags (<a href="#sec-feature-flags">Section 21.5</a>), and it suits services deployed continuously from a single running version. A team can combine them: trunk-based development for a service and release branches cut from the trunk for a client app that ships through a store.

**Why it is needed.** Teams often adopt GitFlow by default because it is well known, and then find that long-lived `develop` and feature branches delay integration, produce large merges and make each release a project. Its own author noted in 2020 that continuously delivered web software is better served by a simpler flow. Conversely, a product with several supported versions cannot be released from a single trunk without release branches. Choosing deliberately, from the release model, avoids both mismatches.

**Example.** The checkout’s services moved from GitFlow, inherited from the monolith’s monthly releases, to trunk-based development with feature branches that live less than a day and merge after review. The mobile app keeps release branches cut from the trunk, because each version waits for store review and the previous version must be patchable while the next one is in review; fixes are made on the trunk first and cherry-picked to the release branch. The decision record states the release model of each component and the strategy that follows from it. <a href="#tbl-21-4">Table 21.4</a> summarizes the strategies.

<a id="tbl-21-4"></a>



Table 21.4: Branching strategies compared

| Strategy | Long-lived branches | Integration frequency | Fits | Main risk |
|:---|:---|:---|:---|:---|
| GitFlow | `main`, `develop`, release and hotfix branches | When feature branches merge, often days or weeks | Versioned products maintained in parallel: installed software, libraries, store apps | Late integration, large merges, releases become projects |
| GitHub Flow (short-lived feature branches) | `main` only | Each pull request, within a day or two | Web services and APIs deployed continuously, with mandatory review | Branches that grow old when reviews are slow |
| GitLab Flow | `main` plus environment or release branches | Each merge request; promotion by merging downstream | Teams that need explicit environment stages or supported versions | Drift between environment branches |
| Trunk-based development | `main` (trunk) only; optional release branches cut from it | At least daily, directly or through very short branches | Continuous delivery of a single running version; large teams with strong automation | Incomplete work exposed unless hidden behind flags |



> [!WARNING]
>
> ### Common Pitfall
>
> Continuous integration without integration. A team runs a build server but keeps feature branches for weeks, so the server builds branches that nobody has merged. Integrate into the trunk at least daily and hide unfinished work behind flags.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how changes reach production.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Continuous deployment | Strong automated verification and progressive delivery | Fastest feedback; requires mature tests and monitoring |
> | Continuous delivery with a release decision | Business timing or regulation controls releases | Always releasable; small manual step |
> | Scheduled releases from release branches | Coordinated releases or limited automation | Predictable dates; larger batches and more risk |

<a id="sec-feature-flags"></a>

## 21.5 Feature Flags and Progressive Delivery

Deploying code and releasing behaviour to users are different events. Separating them lets teams deploy continuously while controlling who sees what, and limit the impact of a change that goes wrong. It also moves the decision about when users see a feature from the engineering calendar to the people who own the product, who can time a release to a campaign or a market without asking for a deployment. <a href="#fig-21-5">Figure 21.5</a> shows a change moving from deployment to full release.



<a id="fig-21-5"></a>

![Separating deployment from release with flags and progressive exposure](../../assets/diagrams/rendered/ch21-progressive.png)

*Figure 21.5: Separating deployment from release with flags and progressive exposure*



<a id="sec_21_5_1"></a>

### 21.5.1 Feature Flags

**Definition.** A feature flag is a runtime switch that enables or disables a code path, for all users or for selected ones, without deploying new code.

**Purpose.** It lets incomplete or risky features be deployed dark and released when ready, to whom the team chooses.

**What it includes.** Kinds of flag with different lifetimes: release flags for unfinished features, removed after release; experiment flags for comparing variants; operational flags and kill switches for disabling expensive or failing features (<a href="ch20-observability-operability.md#sec-operability-hooks">Section 20.2</a>); and permission flags for features sold to some customers. It also includes evaluation through a flag service or library with targeting rules, defaults that are safe if the flag service is unavailable, and audit of flag changes.

<a href="#tbl-21-5">Table 21.5</a> summarizes the kinds of flag and how long each should live.

<a id="tbl-21-5"></a>



Table 21.5: Kinds of feature flag and their expected lifetimes

| Kind | Purpose | Expected lifetime | Owner |
|:---|:---|:---|:---|
| Release | Hide unfinished or unreleased features | Days to weeks | Developing team |
| Experiment | Compare variants and measure outcomes | Duration of the experiment | Product team |
| Operational | Disable expensive or failing features | Long-lived | Operating team |
| Permission | Enable features for some customers | Long-lived | Product team |



**Why it is needed.** Without flags, unfinished work stays on long-lived branches and releases are tied to deployments. Flags let the trunk stay integrated and let product decisions about release be made independently of engineering decisions about deployment.

<a id="sec_21_5_2"></a>

### 21.5.2 Designing Code for Flags

**Definition.** Designing for flags is the structuring of code so that flagged paths are isolated, testable and easy to remove.

**Purpose.** It keeps flags from spreading conditional logic throughout the codebase and turning into permanent debt.

**What it includes.** Evaluating each flag at one decision point, as close to the entry of the feature as possible, and passing the decision rather than re-evaluating it; implementing alternatives behind a common interface or strategy (<a href="ch07-design-patterns.md#sec-object-patterns">Section 7.2</a>) rather than scattered conditionals; testing both states of each flag; naming flags clearly, with an owner and an expiry date; and removing release flags promptly after full release, tracked like any other debt (<a href="ch17-code-quality.md#sec-professional-practice">Section 17.6</a>).

**Why it is needed.** Flags left in code accumulate combinations nobody tests, and old flags are sometimes reused by mistake, enabling dead code in production. Disciplined design and removal keep the benefit without the hazard.

<a id="sec_21_5_3"></a>

### 21.5.3 Progressive Delivery

**Definition.** Progressive delivery exposes a change to an increasing share of users or traffic, watching its effects at each step and stopping or reversing if it causes harm.

**Purpose.** It limits the number of users affected by a defective change and provides production evidence before full release.

**What it includes.** Canary deployments that send a small share of traffic to a new version; percentage rollouts of flagged features; rings of exposure, such as internal users, then a single market, then all users; automated analysis comparing the new and old versions on error rates, latency and business metrics (<a href="ch20-observability-operability.md#sec-instrumentation">Section 20.1</a>); automatic halt and rollback on regression; and coordination with schema and contract compatibility, since old and new versions run side by side (<a href="#sec-trunk-based-cd">Section 21.4</a>).

A new prompt version, a different model or a rebuilt retrieval index changes the behaviour of a model-backed feature without changing compiled code, so these changes go through the same progressive delivery. The release manifest pins their versions together, the evaluation set runs as a gate before each widening step, and the automated analysis compares answer validity and fallback rates as well as errors and latency (<a href="ch25-ai-in-software-architecture.md#sec_25_2_4">Section 25.2.4</a>). In <a href="ch25-ai-in-software-architecture.md#sec-ai-worked-example">Section 25.6</a>, the order-support assistant was widened from one percent of customers in one market over three weeks, with the evaluation set run before each step.

**Why it is needed.** Tests cannot reproduce every production condition. Progressive exposure turns the first production users into a small, monitored sample rather than everyone at once.

<a id="sec_21_5_4"></a>

### 21.5.4 Experimentation and Flag Governance

**Definition.** Experimentation uses flags to compare variants of a feature on real users to measure their effect. Flag governance is the set of rules for creating, owning, changing and removing flags.

**Purpose.** Experimentation links features to measured outcomes; governance keeps the flag system safe as it grows.

**What it includes.** Controlled experiments with a hypothesis, metrics decided in advance, randomized assignment and sufficient sample sizes; separation of experiment analysis from operational monitoring; an inventory of flags with owners, types and expiry; access controls and audit for changing flags in production, since a flag change is a production change; limits on the number of active flags per component; and reports on stale flags.

**Why it is needed.** Unmanaged flags become a second, invisible configuration system with the power to change production behaviour without review. Governance gives flags the same discipline as code.

**Example.** Saved payment methods were developed on the trunk behind a release flag, deployed to production for three weeks before release. The flag was enabled for employees, then for five percent of customers in one market, then for all customers in that market, then everywhere, over ten days; automated analysis compared error rates and checkout conversion at each step. The flag had an owner and an expiry date, and was removed with its old code path two weeks after full release. A kill switch for the feature remains as an operational flag.

<a id="sec_21_5_5"></a>

### 21.5.5 Rollback, Roll Forward and Kill Switches

**Definition.** Rollback returns a component to its previous version; rolling forward fixes a problem by deploying a new version; a kill switch is a flag that disables a feature or a dependency at run time without any deployment.

**Purpose.** Every change can fail in production. Having all three options ready, and knowing which applies to which kind of change, keeps the time to restore service short and avoids improvising under pressure.

**What it includes.** Rollback by redeploying the previous immutable artifact, which is only safe if the previous version is compatible with the current data and contracts; expand-and-contract migrations keep that true for schema changes (<a href="#sec_21_2_4">Section 21.2.4</a>). A clear statement, in the change’s review, of changes that cannot be rolled back — a destructive migration, an event already published to partners, an email already sent — and the roll-forward or compensation plan for each. Kill switches for risky features and for optional dependencies, owned by the team, tested regularly and operable by on-call engineers without a code change (<a href="ch15-distributed-workflows-resilience.md#sec_15_4_4">Section 15.4.4</a>). Automated rollback triggered by health signals during progressive delivery (<a href="#sec_21_5_3">Section 21.5.3</a>). And practice: rollback and kill switches exercised in non-production environments and occasionally in production, so that they are known to work when needed.

**Why it is needed.** Teams that assume they can always roll back discover during an incident that the previous version cannot read the new data, or that the rollback procedure has not been run in a year. Teams that can only roll forward spend the incident writing and testing a fix under pressure. Explicit options, matched to the kind of change, turn recovery into a routine.

**Example.** The Order service’s review template asks whether a change can be rolled back and, if not, what the roll-forward plan is. The saved-payment-methods feature shipped behind a kill switch; when the provider’s tokenization endpoint degraded during a campaign, on-call disabled the feature in seconds and checkout continued with one-time card entry.

> [!WARNING]
>
> ### Common Pitfall
>
> Flags that never die. Two years after release, the code still checks forty release flags, some always on, some always off, and nobody knows which combinations are tested. Give every release flag an owner and expiry date, and remove it as part of finishing the feature.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a risky change is exposed to users.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Canary deployment of the new version | Infrastructure or broad code changes | Limits blast radius; needs version comparison |
> | Flagged feature with percentage rollout | User-visible features | Fine-grained control; flag code to maintain and remove |
> | Full release with fast rollback | Low-risk changes | Simple; all users exposed to any defect |

<a id="sec-deployment-worked-example"></a>

## 21.6 Worked Example — From Monthly Releases to Daily Deployment

*In practice:* Before the rebuild, the checkout was released once a month in a four-hour window, after a week of manual regression testing in a shared staging environment and a change advisory meeting. Each release combined about two hundred changes from three teams, was built separately for each environment and required a manual schema update with downtime. One release in three was partly rolled back, and rollback itself took hours. Because releases were painful, teams pushed more changes into each one, which made the next release more painful still. Developers waited an average of three weeks to see their work in production, and product managers had stopped asking for small experiments.

**Design.** <a href="#tbl-21-6">Table 21.6</a> records the deployment design of the rebuilt Order service.

<a id="tbl-21-6"></a>



Table 21.6: Deployment design for the Order service

| Concern | Decision |
|:---|:---|
| Application principles | Stateless instances, four-second startup, graceful shutdown, scaling on concurrency |
| Configuration | One image per commit; configuration as version-controlled files; secrets from the store |
| Schema changes | Versioned migrations; expand-and-contract; previous version always compatible |
| Packaging | Multi-stage, minimal, non-root image with provenance and SBOM; declared workload shape |
| Integration | Trunk-based development with short-lived branches and review |
| Pipeline | Commit stage under five minutes; contract, component, security and performance stages |
| Release | Automatic canary with comparison and rollback; flags for user-visible features |
| Governance | Flag inventory with owners and expiry; delivery metrics reviewed monthly |



**Developer loop and recovery.** Two further changes completed the transition. A one-command local environment with production-version containers and a contract-verified fake provider replaced the shared staging environment for day-to-day work (<a href="#sec_21_2_5">Section 21.2.5</a>). Every deployment is identified by its commit, exposed on the service’s diagnostic endpoint and recorded with a generated change log, and each change states whether it can be rolled back; changes that cannot ship behind a kill switch with a roll-forward plan (Sections <a href="#sec_21_4_5">21.4.5</a> and <a href="#sec_21_5_5">21.5.5</a>).

**Verification.** Over the first quarter, the team tracked delivery measures. Deployment frequency rose to about fifteen per week, lead time from commit to production fell to under an hour, and four canaries were rolled back automatically before affecting more than five percent of traffic.

**The pipeline in detail.** Each stage has a purpose and a time limit. The commit stage compiles, runs the unit tests, the architecture rules and the linters, and builds the image, in under five minutes. The acceptance stage runs adapter, component and contract tests against the image in about twelve minutes. The security stage scans the image and dependencies and checks for secrets in parallel with acceptance. A performance stage runs a short load test against the critical paths and compares it with the previous build’s baseline. The image that passes all stages is the one deployed; nothing is rebuilt after the commit stage.

**Canary rules.** Each deployment goes first to five percent of traffic for ten minutes, then to twenty-five percent for ten minutes, then to all instances. At each step, an automated analysis compares the canary with the running version on error rate, p99 latency of order placement and the rate of orders reaching `PAYMENT_PENDING`, because a defect in payment handling shows first there. The canary is rolled back automatically if its error rate is more than 0.2 percentage points above the baseline, if its p99 is more than twenty percent higher, or if any saga instance it started fails. Schema migrations run before the canary, in their expand step, so both versions work against the same schema throughout.

**Alternatives considered.** Two release strategies were compared before canaries were chosen. Blue-green deployment gives an instant switch and an instant way back, but it switches all traffic at once, so a defect affects every customer before it is noticed, and it needs double capacity during the switch at campaign scale. A weekly release train with automated tests, as an intermediate step, was rejected because it would have kept the batching that made releases risky. Canary releases with automated analysis give a small blast radius and need no extra capacity, at the cost of an analysis that must be tuned; the team spent two weeks adjusting thresholds against recorded deployments before enabling automatic rollback.

**Result.** Releases are no longer events. The monthly release window was retired, the change failure rate fell from about one in three to under one in twenty, and the median time to restore service after a failed change fell from hours to minutes, because rollback is redeployment of the previous image.

> [!NOTE]
>
> ### Review Checklist — Designing for Deployment
>
> - Instances are stateless and disposable, with fast startup and graceful shutdown.
> - Backing services and dependencies are explicit; the platform contract is honoured.
> - One immutable artifact is built per commit and promoted unchanged; configuration is injected.
> - Environments use the same kinds of service and mechanisms; differences are documented.
> - Schema changes follow expand-and-contract and keep the previous version working.
> - Images are minimal, non-root and declared with resources, probes and update strategy.
> - Changes are integrated into the trunk daily and verified by an automated pipeline.
> - The branching strategy of each component follows from its release model: trunk-based for continuously deployed services, release branches only where several versions are supported.
> - Deployment is separated from release with governed flags and progressive delivery.
> - A new developer can run the component locally with one command against production-version dependencies.
> - Environments are few, each with a stated purpose; one artifact is promoted through them, with ephemeral environments per change and no production personal data outside production.
> - Running instances expose their version, and each deployment has a change log and a recorded rollback or roll-forward plan.

<a id="sec_21_7"></a>

## 21.7 Chapter Review

<a id="sec_21_7_1"></a>

### 21.7.1 Key Takeaways

- Design applications for the platform: stateless instances with externalized state, fast start and graceful shutdown, and explicit backing services.
- Build one immutable artifact and run it in every environment, with differences confined to configuration and environments kept alike.
- Deployment becomes routine when changes are small, integrated into trunk immediately and verified by an automated pipeline; the architecture must allow independent deployment.
- Deploying code and releasing behaviour are different events; feature flags and progressive delivery, such as canaries, limit the impact of a bad change.
- Schema changes, flags and rollbacks need design too: expand and contract for data, governance and removal for flags, and a tested way to roll back or forward.

<a id="sec_21_7_2"></a>

### 21.7.2 Review Questions

1.  Why does keeping request-spanning state in instance memory fight a cloud platform, and what are the alternatives (<a href="#sec-cloud-native-principles">Section 21.1</a>)?
2.  What belongs in configuration rather than in the build, and why should the same artifact be promoted through every environment (<a href="#sec-configuration">Section 21.2</a>)?
3.  How do trunk-based development and long-lived feature branches differ in their effect on integration risk (<a href="#sec-trunk-based-cd">Section 21.4</a>)?
4.  When would you expose a risky change through a canary deployment, and when through a flagged feature with a percentage rollout (<a href="#sec-feature-flags">Section 21.5</a>)?
5.  In <a href="#sec-deployment-worked-example">Section 21.6</a>, why were canaries chosen over blue-green deployment, and how did the change failure rate move after monthly releases were retired?

<a id="sec_21_8"></a>

## 21.8 Further Reading

<!-- library:further-reading ch21 -->

- Humble, J. and Farley, D. *Continuous Delivery*. Addison-Wesley, 2010. Deployment pipelines, configuration management and release strategies.
- Davis, C. *Cloud Native Patterns*. Manning, 2019. Statelessness, configuration, application lifecycle and cloud-native design.
- Forsgren, N., Humble, J. and Kim, G. *Accelerate: The Science of Lean Software and DevOps*. IT Revolution, 2018. Delivery performance measures and the practices associated with them.
- Ibryam, B. and Huß, R. *Kubernetes Patterns*. O’Reilly, 2019. Workload, configuration and stateful patterns on a container platform as a labelled example.
- Nickoloff, J. *Docker in Action*. Manning, 2016. Container images and runtime isolation as a labelled example.
- Kief Morris. *Infrastructure as Code: Designing and Delivering Dynamic Systems for the Cloud Age*, 3rd edition. O’Reilly Media, 2025. Environments, pipelines and infrastructure defined and tested as code.

<!-- /library -->

- *Solutions Architecture Handbook*, [Chapter 12](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch12-infrastructure-and-cloud-architecture.md): infrastructure and cloud architecture.
- *Solutions Architecture Handbook*, [Chapter 15](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch15-deployment-and-operations.md): delivery pipelines, release strategies, safe change and production readiness across systems.
- This chapter in the security trilogy: *Secure Software Delivery Handbook*, [Section 1.2, The Delivery System as an Attack Surface](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch01-secure-software-delivery-foundations.md#sec-delivery-attack-surface).
- Section 21.2 in the security trilogy: *Secure Software Delivery Handbook*, [Section 19.5, Secure Configuration, Environments and Test Data](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch19-secure-release-deployment-and-runtime-feedback.md#sec-config-environments).
- Section 21.3 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 13, Build Integrity and Provenance](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch13-build-integrity-and-provenance.md#sec-build-integrity-provenance).
- Section 21.4 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 15, Securing the CI/CD System](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch15-securing-the-ci-cd-system.md#sec-securing-cicd).
- Section 21.5 in the security trilogy: *Secure Software Delivery Handbook*, [Chapter 19, Secure Release, Deployment and Runtime Feedback](https://github.com/cesarcastrocuba/handbook-secure-software-delivery/blob/read/manuscript/chapters/ch19-secure-release-deployment-and-runtime-feedback.md#sec-release-runtime-feedback).

---

← [20. Observability and Operability by Design](ch20-observability-operability.md) · [Contents](../../README.md) · [22. Architecture as Code and Living Documentation](ch22-architecture-as-code.md) →
