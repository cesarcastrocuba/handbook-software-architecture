← [12. API and Interface Design](ch12-api-design.md) · [Contents](../../README.md) · [14. Messaging and Event-Driven Design](ch14-messaging-events.md) →

<a id="sec-front-end-architecture"></a>

# 13. Client and Front-End Architecture

The client is where users meet the system. Web, mobile and desktop clients now contain a large share of a product’s code, state and behavior, and they deserve the same architectural attention as the services behind them. This chapter covers how pages are rendered, how client state and data fetching are organized, how backends for frontends compose APIs for clients, how component architectures and design systems keep large interfaces consistent, when micro-frontends help, how offline, mobile and cross-platform clients are structured, and how performance and accessibility are designed in. The *Solutions Architecture Handbook* summarizes client architecture at solution level in its [Section 11.6](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_6); this chapter goes inside the client. Product and framework names appear only as examples of a category.

> [!NOTE]
>
> ### When to Use This Chapter
>
> - A new web or mobile client is being designed, or an existing one is being rebuilt.
> - The client has become slow, inconsistent or hard to change as features and teams have grown.
> - Several teams contribute to one user interface and block each other’s releases.
> - Performance or accessibility targets are being missed, and the causes are structural.

> [!TIP]
>
> ### Key Takeaway
>
> Choose the rendering model per route from the content and interaction it serves, keep server data and local interface state separate, compose APIs for each client in a backend for frontend, and share components through a design system rather than shared code. Split the interface across teams only when teams are blocked, and treat performance and accessibility as budgets checked in every build.

<a id="sec-rendering-models"></a>

## 13.1 Rendering Models: Server, Client, Static and Hybrid

Where and when HTML is produced is the first structural decision of a web client. It shapes performance, search visibility, hosting and the complexity of the code. <a href="#fig-13-1">Figure 13.1</a> compares the rendering models.



<a id="fig-13-1"></a>

![Rendering models by where and when the page is produced](../../assets/diagrams/rendered/ch13-rendering.png)

*Figure 13.1: Rendering models by where and when the page is produced*



<a id="sec_13_1_1"></a>

### 13.1.1 Server-Side and Static Rendering

**Definition.** Server-side rendering produces HTML on the server for each request; static rendering produces HTML at build time, or periodically, and serves it from a cache or content delivery network.

**Purpose.** Both deliver meaningful content in the first response, which helps the time until users see the page, search-engine indexing and low-powered devices.

**What it includes.** For server rendering: templates or components rendered per request with fresh, personalized data, caching where possible, and server capacity that scales with traffic. For static rendering: pages generated from content and data at build time, served from the edge with very low latency, and incremental regeneration when content changes. Both can add interactivity by loading client code after the HTML, a step called hydration, or by progressive enhancement, where the page works without scripts and scripts improve it.

**Why it is needed.** Pages that depend on client scripts to show any content are slow on weak devices and networks and harder for search engines. Server and static rendering put content first.

<a id="sec_13_1_2"></a>

### 13.1.2 Client-Side Rendering

**Definition.** Client-side rendering delivers a minimal HTML shell and a script bundle; the browser fetches data and renders the interface, and subsequent navigation happens without full page loads, as in a single-page application.

**Purpose.** It suits highly interactive applications, such as editors, dashboards and tools, where users stay for long sessions and expect immediate responses to interactions.

**What it includes.** A client-side router; data fetching from APIs; client state management (<a href="#sec-client-state">Section 13.2</a>); code splitting so that each route loads only the code it needs; a loading strategy for the first visit, which is the slowest; and attention to bundle size, because every kilobyte of script must be downloaded, parsed and executed on the user’s device.

**Why it is needed.** Highly interactive interfaces need logic in the client. Client-side rendering provides it, at the cost of a slower first load and more work on the device, which is acceptable for applications that users open and use for a long time.

<a id="sec_13_1_3"></a>

### 13.1.3 Hybrid Rendering and Choosing per Route

**Definition.** Hybrid rendering combines models within one application, choosing per route or even per component whether content is static, server-rendered or client-rendered, and streaming parts of a page as they become ready.

**Purpose.** It lets each part of a product use the model that fits it: a static marketing page, a server-rendered product page and a client-rendered checkout flow in one application.

**What it includes.** A route-by-route assessment of content freshness, personalization, interactivity, search relevance and traffic; frameworks that support several models in one codebase; server components or islands of interactivity that ship client code only for interactive parts; streaming of slow sections; and edge rendering for latency-sensitive personalized content. Each model’s caching and data-fetching rules are documented so that developers know which applies where.

<a id="tbl-13-1"></a>



Table 13.1: Market examples of front-end frameworks and meta-frameworks (December 2026)

| Library | Meta-frameworks with server rendering | Notes |
|:---|:---|:---|
| <span data-product="angular">Angular</span> | <span data-product="angular">Angular</span> with server-side rendering | Complete framework with routing, forms and dependency injection |
| <span data-product="react">React</span> | <span data-product="nextjs">Next.js</span>, <span data-product="react-router">React Router</span> (formerly Remix) | Server components in recent versions |
| <span data-product="solid">Solid</span> | <span data-product="solidstart">SolidStart</span> | Fine-grained reactivity |
| <span data-product="svelte">Svelte</span> | <span data-product="sveltekit">SvelteKit</span> | Compiler-based |
| <span data-product="vue">Vue</span> | <span data-product="nuxt">Nuxt</span> | Progressive adoption from single components |
| Several libraries | <span data-product="astro">Astro</span> | Static pages with islands of interactivity |



Examples, not recommendations; names and offers change, so check the provider’s current documentation.

The libraries differ in how they update the page: some re-render component trees and compare them, others track fine-grained dependencies, and Svelte compiles components to direct updates. The meta-frameworks add what this section is about: routing, server and static rendering, and the choice per route. Most support all the rendering models of <a href="#sec-rendering-models">Section 13.1</a>, so the decision is less about capability than about the team’s skills, the ecosystem of components and the hosting model. A framework is a long-term dependency; its release policy and migration path matter as much as its features.

**Why it is needed.** One model for the whole application forces compromises: a fully client-rendered store hurts first-visit performance and search, a fully server-rendered editor feels sluggish. Choosing per route avoids both.

The rendering models trade time to first content, interactivity and hosting cost differently.

<a id="tbl-13-2"></a>



Table 13.2: Rendering models compared

| Model | First content | Interactivity | Server cost | Fits |
|:---|:---|:---|:---|:---|
| Static | Fastest, from a cache | Added by scripts | Lowest | Content that changes rarely |
| Server-side | Fast, per request | After hydration | Per request | Personalized, indexable pages |
| Client-side | After the bundle loads | Highest once loaded | Low, but heavier clients | Application-like screens behind sign-in |
| Hybrid | Chosen per route | Chosen per route | Mixed | Sites with both kinds of page |



**Example.** The checkout’s storefront uses static rendering for content pages, regenerated when the content changes; server rendering with edge caching for product pages, whose prices are inserted by a small client-side request so that cached HTML never shows a stale price; and client rendering for the cart and checkout flow, where interaction dominates. The customer-service tool used by agents is a client-rendered single-page application.

> [!WARNING]
>
> ### Common Pitfall
>
> A single-page application for a content site. Product and content pages render only after a large script loads and runs, search visibility suffers and first-visit performance on mobile is poor. Render content on the server or at build time, and reserve client rendering for interaction-heavy parts.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide the rendering model for a route.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Static | Content changes rarely and is the same for all users | Fastest and cheapest; regeneration needed on change |
> | Server-side | Fresh or personalized content that must be visible fast | Good first load and search; server capacity per request |
> | Client-side | Highly interactive, long-session applications | Rich interaction; slow first load and device cost |

<a id="sec-client-state"></a>

## 13.2 Client State Management and Data Fetching

Most complexity in modern clients comes from state: data from servers, interface state, form state and URL state, all changing at once. <a href="#fig-13-2">Figure 13.2</a> separates the kinds of client state.



<a id="fig-13-2"></a>

![Kinds of client state and where each lives](../../assets/diagrams/rendered/ch13-state.png)

*Figure 13.2: Kinds of client state and where each lives*



<a id="sec_13_2_1"></a>

### 13.2.1 Kinds of Client State

**Definition.** Client state is any data held by the client that affects what it shows. It falls into kinds with different owners and lifetimes: server state, interface state, form state, URL state and session state.

**Purpose.** Separating the kinds lets each be managed with the right tool and rules, instead of placing everything in one global store.

**What it includes.** Server state: a cached copy of data owned by the server, such as products and orders, which can become stale. Interface state: what is open, selected or expanded, owned by the client and often local to a component. Form state: values being edited, with validation, before submission. URL state: the route and parameters, which make a view shareable and bookmarkable. Session state: the signed-in user and preferences. Each kind has an owner, a lifetime and a rule about whether it survives a reload.

**Why it is needed.** Treating server data as client-owned state leads to stale screens and complex synchronization code. Putting all state in one global store couples unrelated components and makes every change risky.

<a id="sec_13_2_2"></a>

### 13.2.2 Fetching and Caching Server Data

**Definition.** Server-data management is the fetching, caching, refreshing and invalidation of data that the server owns, usually through a dedicated client-side data layer.

**Purpose.** It keeps the interface fast and current, avoids redundant requests and gives consistent loading and error states.

**What it includes.** A query cache keyed by request; stale-while-revalidate behavior, showing cached data while refreshing in the background; invalidation after mutations, either by refetching affected queries or by updating the cache with the mutation’s result; optimistic updates for responsive interactions, with rollback on failure; request deduplication; pagination and infinite lists; and uniform loading and error states. Data needs are declared close to the components that use them, and fetched in parallel rather than in waterfalls of dependent requests.

**Why it is needed.** Hand-written fetching in each component produces duplicate requests, inconsistent loading states and screens that show outdated data after an update elsewhere. A data layer solves these problems once.

<a id="sec_13_2_3"></a>

### 13.2.3 Local and Shared Interface State

**Definition.** Interface state management decides where interface state lives: in the component that uses it, in a shared parent, in a context available to a subtree, or in an application-wide store.

**Purpose.** Keeping state as local as possible limits how much of the application a change affects; sharing it only where needed keeps components independent.

**What it includes.** Local state by default; lifting state to the nearest common parent when siblings need it; scoped contexts for state shared by a subtree, such as a checkout flow; an application store only for genuinely global state, such as the signed-in user or a shopping cart badge; state machines for complex flows with many states and transitions, such as multi-step checkout; and the URL for state that users should be able to share or restore.

**Why it is needed.** A global store used for everything becomes a coupling point that every feature touches, much like a shared database. Local-first state keeps features independent.

**Example.** The storefront uses a query cache for products, prices and orders, with prices refreshed every thirty seconds and the cart refetched after each change. The checkout flow is a state machine with explicit states for address, delivery, payment, `PAYMENT_PENDING` and confirmation, which made the handling of a payment that is still pending (<a href="ch09-tactical-domain-modeling.md#sec-tactical-worked-example">Section 9.7</a>) explicit in the interface. Filter and sort choices on product lists live in the URL. Only the signed-in user and cart count live in a global store.

<a id="sec_13_2_4"></a>

### 13.2.4 Real-Time Updates in the Client

**Definition.** Real-time updates deliver changes from the server to the client without the user refreshing: order status changes, stock levels, notifications. The main mechanisms are polling, long polling, server-sent events and bidirectional connections such as WebSockets, with push notifications for mobile clients that are not running.

**Purpose.** Some screens are only useful if they reflect the current state — a pending payment, a delivery in progress, a limited stock count. Choosing the update mechanism deliberately balances freshness against server load, battery, network conditions and complexity.

**What it includes.** Polling with backoff for infrequent changes and short waits, which is simple, cache-friendly and works through every proxy. Server-sent events for one-way streams from server to client over ordinary HTTP. Bidirectional connections only where the client also sends frequent messages, such as collaborative editing or chat, because they need connection management, scaling of long-lived connections and their own authentication renewal. Push notifications for mobile clients in the background, carrying a hint to refresh rather than the data itself. In all cases, the update feeds the client’s server-data cache rather than a separate store (<a href="#sec_13_2_2">Section 13.2.2</a>), the client re-fetches the authoritative state after reconnecting, because updates may have been missed, and the backend for frontend adapts backend events into the client’s update channel (<a href="#sec_13_3_1">Section 13.3.1</a>).

**Why it is needed.** Teams often reach for bidirectional connections for every live screen and then struggle with connection limits, reconnection storms after deployments and missed updates. Others poll every second from every open tab. Matching the mechanism to the update pattern keeps freshness affordable.

**Example.** The storefront’s order confirmation screen polls the order resource with backoff for up to two minutes, honouring `Retry-After`, because most payments resolve within seconds. The mobile app registers for a push notification on status change instead, because it may be closed while payment completes; on opening, it re-fetches the order. Live tracking of dispatched orders, which lasts hours, uses server-sent events instead (<a href="ch01-software-architecture-foundations.md#sec_1_4_4">Section 1.4.4</a>). No part of the storefront uses bidirectional connections.

> [!WARNING]
>
> ### Common Pitfall
>
> Copying server data into a global store. API responses are written into an application-wide store and then edited there. The copy drifts from the server, and every screen must remember to refresh it. Treat server data as a cache owned by the server, and keep only interface state in client stores.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where a piece of interface state lives.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Component-local | Only one component uses it | Simplest and isolated; must be lifted if sharing appears |
> | Scoped context or flow state machine | A subtree or flow shares it | Shared within a boundary; explicit transitions |
> | Application store or URL | Truly global, or must be shareable and restorable | Available everywhere; coupling or URL design to manage |

<a id="sec-bff"></a>

## 13.3 Backend for Frontend and API Composition

Clients need data shaped for screens; services expose data shaped for their domains. A backend for frontend bridges the two. <a href="#fig-13-3">Figure 13.3</a> shows one per client type.



<a id="fig-13-3"></a>

![Backends for frontends composing domain APIs for each client](../../assets/diagrams/rendered/ch13-bff.png)

*Figure 13.3: Backends for frontends composing domain APIs for each client*



<a id="sec_13_3_1"></a>

### 13.3.1 The Backend for Frontend Pattern

**Definition.** A backend for frontend is a server-side component dedicated to one client type, such as the web storefront or the mobile app, that composes, adapts and secures domain APIs for that client (Newman).

**Purpose.** It lets each client receive exactly the data and operations it needs in few calls, while domain services keep general-purpose APIs designed for their domain.

**What it includes.** Aggregation of several domain API calls into one client call; transformation into screen-friendly representations; client-specific concerns, such as image sizes for mobile or pagination suited to a list view; session handling and token management, keeping tokens out of the browser where possible; caching of composed responses; and ownership by the team that owns the client, so that the client and its backend change together.

**Why it is needed.** Without it, either clients make many calls and contain composition logic, which is slow on mobile networks, or domain services add client-specific endpoints, which couples them to every screen.

<a id="sec_13_3_2"></a>

### 13.3.2 Composition Strategies

**Definition.** Composition strategies are the ways in which data from several services is combined for a client: in a backend for frontend, through a query API layer, at an API gateway, or in the client.

**Purpose.** Choosing deliberately places composition logic where it is easiest to maintain and where its latency costs least.

**What it includes.** A backend for frontend per client type, as above; a federated query layer that presents several services as one typed graph, letting clients choose fields; gateway-level aggregation for simple cases; and client-side composition only for independent widgets. Each strategy addresses partial failure: if one service is slow, the composed response should degrade, for example by omitting recommendations, rather than fail.

**Why it is needed.** Composition logic placed haphazardly duplicates calls, spreads error handling and makes it unclear who owns a screen’s data. One explicit strategy per client keeps it manageable.

<a id="sec_13_3_3"></a>

### 13.3.3 Boundaries of the Backend for Frontend

**Definition.** The boundaries of a backend for frontend define what it may contain: composition, adaptation and client-specific concerns, but not domain rules.

**Purpose.** They prevent the backend for frontend from becoming a second home for business logic, which would then diverge between clients.

**What it includes.** Allowed: aggregation, mapping, client-specific defaults, caching, session handling and calls to domain APIs. Not allowed: pricing rules, order state transitions, authorization decisions on domain objects, or writing to domain databases. Shared needs of several backends for frontends are moved into the domain service or a shared library of adapters, not copied. Architecture reviews and tests check that no domain logic accumulates.

**Why it is needed.** When the web and mobile backends each implement a discount rule, the two clients show different prices. Keeping domain logic in domain services is what makes several client-specific backends safe.

<a id="sec_13_3_4"></a>

### 13.3.4 Client Security Boundaries

**Definition.** Client security boundaries are the design rules that account for the fact that all code and data in a browser or installed app are under the user’s control and exposed to injected content.

**Purpose.** They keep secrets, authorization decisions and sensitive data out of places an attacker can read or change, and they limit the damage that injected scripts can cause.

**What it includes.** No secrets, such as API keys with broad rights, in client code; authorization enforced on the server for every operation, with client checks used only to shape the interface; access tokens kept out of script-readable storage where possible, for example by holding the session in a backend for frontend with secure, HTTP-only cookies; protection against cross-site scripting through output encoding by the framework, avoidance of raw HTML insertion and a content security policy; protection against cross-site request forgery for cookie-based sessions; integrity checks for third-party scripts; and a review of every third-party tag, because each runs with the page’s privileges. Server components and server functions in hybrid rendering (<a href="#sec_13_1_3">Section 13.1.3</a>) are server endpoints: they are authorized per call, validate their input and are patched as fast as any server dependency. <a href="ch18-secure-software-design.md#sec-secure-software-design">Chapter 18</a> develops secure design further.

**Why it is needed.** Many breaches start in the client: a token stolen by an injected script, a key found in a bundle, a hidden button whose operation the server never checked. Clear boundaries make these attacks fail.

**Example.** The storefront has a web backend for frontend and a mobile one, both owned by the storefront team (<a href="ch24-socio-technical-architecture.md#sec-socio-technical-worked-example">Section 24.6</a>). The product page call composes Catalogue, Pricing and stock availability in parallel, with a 300-millisecond budget for recommendations, which are omitted if late. The web backend for frontend keeps session tokens in a secure, HTTP-only cookie session, so that the browser never holds access tokens. Neither backend for frontend contains pricing logic; both call Pricing. The catalogue team owns the product-page routes in the web backend for frontend under a code-owner rule, so it changes its pages and their composition together.

> [!WARNING]
>
> ### Common Pitfall
>
> A single backend for frontend for all clients. One “BFF” serves web, mobile and partners, accumulates conditional logic per client and becomes a bottleneck owned by no client team. Create one per client experience, owned by that client’s team.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide where data for a client is composed.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Backend for frontend per client | Distinct client types with different needs and teams | Tailored, efficient APIs; one more component per client |
> | Federated query layer | Many clients needing flexible views of many services | Flexible and self-service; schema governance and cost control |
> | Client-side composition | Independent widgets with separate data | Simple server side; more calls and logic in the client |

<a id="sec-component-architecture"></a>

## 13.4 Component Architecture and Design Systems

A large user interface is built from components. Their structure decides how easily features are added, how consistent the interface looks and how many teams can work on it. <a href="#fig-13-4">Figure 13.4</a> shows the layers of a component architecture.



<a id="fig-13-4"></a>

![Component layers from design tokens to feature pages](../../assets/diagrams/rendered/ch13-components.png)

*Figure 13.4: Component layers from design tokens to feature pages*



<a id="sec_13_4_1"></a>

### 13.4.1 Component Structure

**Definition.** Component architecture is the organization of user-interface code into reusable, composable components with clear responsibilities and dependencies.

**Purpose.** It makes interfaces predictable to build and change: each component does one thing, and features are assembled from them.

**What it includes.** Presentational components that render data and emit events without knowing where data comes from; container or feature components that connect presentational components to data and state; feature folders that group components, state and tests by feature rather than by technical type, which is domain partitioning applied to the client (<a href="ch04-architectural-styles.md#sec-style-taxonomy">Section 4.1</a>); explicit public interfaces for features; dependency rules, for example that features may use shared components but not each other’s internals; and tests at the component level.

**Why it is needed.** Interfaces organized by technical type, with all components in one folder and all state in another, spread every feature across the codebase, as technically partitioned back ends do. Feature-based structure keeps change local.

<a id="sec_13_4_2"></a>

### 13.4.2 Design Systems

**Definition.** A design system is a shared set of design principles, tokens, components and patterns, with documentation and governance, from which interfaces across a product are built.

**Purpose.** It gives users a consistent experience, lets teams build interfaces faster, and makes accessibility and brand rules part of the building blocks rather than of each feature.

**What it includes.** Design tokens for colors, spacing, typography and motion, shared between design tools and code; a component library with accessible, tested components; usage documentation with examples; versioning and release notes; contribution rules for teams that need new components; and a team or guild that owns it. The design system is consumed as a versioned package, so that teams upgrade deliberately.

**Why it is needed.** Without a design system, each team builds its own buttons, dialogs and forms, with different behavior, accessibility defects and appearance. Users notice the inconsistency, and teams repeat the same work.

<a id="sec_13_4_3"></a>

### 13.4.3 Sharing Code Across Features and Teams

**Definition.** Sharing code across features and teams is the policy for what client code is shared, through which mechanism, and with what ownership.

**Purpose.** It captures the benefits of reuse without coupling features and teams through a shared codebase that everyone must change.

**What it includes.** Design-system components and tokens, shared as versioned packages; small utility libraries with stable interfaces; generated API clients from specifications (<a href="ch12-api-design.md#sec-api-specifications">Section 12.5</a>); and avoiding a shared “common” folder of feature logic, which becomes a coupling point. Duplication of small feature-specific code is accepted when it keeps features independent. Ownership of every shared package is explicit.

**Why it is needed.** Client codebases, like back ends, decay through shared code that grows without an owner. A deliberate policy keeps reuse in the places where it pays.

**Example.** The storefront’s design system provides tokens and forty components, each checked for keyboard and screen-reader support. Features are organized as `catalogue`, `cart`, `checkout` and `account`, each with its components, data hooks and tests; a lint rule forbids importing another feature’s internals. When the checkout team needed a stepper component, it contributed it to the design system rather than building it inside the feature.

<a id="sec_13_4_4"></a>

### 13.4.4 Testing Front-End Architecture

**Definition.** Front-end test architecture is the arrangement of tests that verifies a client at the levels its structure defines: pure logic and state machines, individual components, features against a faked backend, the contract with the backend for frontend, and a few end-to-end journeys.

**Purpose.** Client code changes more often than most server code and runs in environments the team does not control. A test architecture aligned with the client’s structure gives fast feedback on most changes and keeps slow browser tests for the journeys that only they can verify.

**What it includes.** Unit tests for logic kept outside components: formatting, validation, state machines such as the checkout flow (<a href="#sec_13_2_3">Section 13.2.3</a>). Component tests that render one component with its inputs and assert behaviour and accessibility, using the design system’s own test utilities where available (<a href="#sec_13_4_2">Section 13.4.2</a>). Feature tests that render a whole feature against a mocked network layer, with mock responses generated from or checked against the API specification. Consumer-driven contract tests between the client and its backend for frontend, so that either can deploy independently (<a href="ch16-testable-architecture.md#sec-contract-testing">Section 16.5</a>). Visual regression tests for the design system, where layout changes are a frequent source of defects. A small number of end-to-end journeys in real browsers, covering the paths that matter most commercially. And performance and accessibility budgets checked in the same pipeline (<a href="#sec-front-end-performance">Section 13.7</a>).

**Why it is needed.** Front ends are often tested either not at all or mostly through slow, brittle browser tests that fail for reasons unrelated to the change. Tests aligned with feature boundaries and the backend contract catch most defects in seconds and let teams change shared components with confidence.

**Example.** The storefront’s checkout feature has unit tests for its state machine, covering every transition including `PAYMENT_PENDING` and timeout; component tests for each step, including keyboard navigation; feature tests against a mock server built from the BFF’s specification; and contract tests with the BFF. Three browser journeys — guest checkout, returning customer and failed payment — run on every merge to the main branch.

> [!WARNING]
>
> ### Common Pitfall
>
> A design system as a static style guide. The design team publishes images and rules, but no coded components. Each team implements them differently, and the system drifts from the product. Ship the design system as tested, versioned code that teams consume.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how user-interface building blocks are shared.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Versioned design-system package | Several teams or products share a visual language | Consistency and accessibility built in; governance needed |
> | Shared folder in one repository | One team, one application | Simple; coupling grows with team count |
> | Each feature builds its own | Prototypes or very different products | Fast locally; inconsistent experience and duplicated effort |

<a id="sec-micro-frontends"></a>

## 13.5 Micro-Frontends

Micro-frontends apply the ideas of services to the user interface: independent teams own and deploy parts of one experience. They solve an organizational problem and introduce technical costs. <a href="#fig-13-5">Figure 13.5</a> shows a composition of micro-frontends in a shell.



<a id="fig-13-5"></a>

![Micro-frontends composed in an application shell](../../assets/diagrams/rendered/ch13-micro-frontends.png)

*Figure 13.5: Micro-frontends composed in an application shell*



<a id="sec_13_5_1"></a>

### 13.5.1 Micro-Frontend Principles

**Definition.** A micro-frontend is an independently developed, tested and deployed part of a user interface, owned by one team, which is composed with others into a single experience (Mezzalira).

**Purpose.** It lets several teams deliver user-facing features independently, each owning a vertical slice from interface to back end, without coordinating releases of one front-end application.

**What it includes.** Boundaries aligned with business domains and teams, such as catalogue, checkout and account, not with technical layers; independent build and deployment pipelines; an application shell that handles routing, layout and shared concerns; minimal shared state, with communication through the URL, events or a small contract; a shared design system for consistency; and team ownership of the micro-frontend and its backend for frontend together.

**Why it is needed.** In large organizations, one front-end application becomes the bottleneck that all teams queue behind, even when the back end is well decomposed. Micro-frontends extend team autonomy to the user interface.

<a id="sec_13_5_2"></a>

### 13.5.2 Composition Approaches

**Definition.** Composition approaches are the mechanisms by which micro-frontends are assembled into a page: at build time, on the server or edge, or in the client at run time.

**Purpose.** The choice determines how independent deployments really are, how fast the page loads and how complex the integration is.

**What it includes.** Build-time composition, where micro-frontends are packages assembled into one bundle, which is simple but couples releases; server-side or edge composition, where fragments are assembled into a page by the server, which is good for performance and search; client-side composition at run time, where the shell loads each micro-frontend’s code, through module federation or similar techniques, which gives full deployment independence; and composition by route, where each micro-frontend owns whole pages, which is the simplest form with the least integration.

**Why it is needed.** “Micro-frontends” covers very different architectures. Without choosing a composition approach deliberately, teams get the costs of independence without its benefits, for example independent repositories that still release together.

<a id="sec_13_5_3"></a>

### 13.5.3 When Micro-Frontends Are Worth It

**Definition.** Deciding whether micro-frontends are worth it weighs team autonomy against duplicated dependencies, larger downloads, consistency risks and integration complexity.

**Purpose.** It prevents the adoption of micro-frontends by teams that do not have the organizational problem they solve.

**What it includes.** Signals for: several teams, typically more than three or four, contributing to one interface; release queues and merge conflicts across teams; and clear domain boundaries in the interface. Signals against: one or two teams; a small application; strong performance constraints on low-end devices; and no design system. Costs include duplicated framework code unless shared, version alignment of shared libraries, cross-cutting concerns such as authentication and analytics, and end-to-end testing of the composed experience. A modular monolithic front end, with feature boundaries enforced as in <a href="#sec-component-architecture">Section 13.4</a>, is the usual alternative.

**Why it is needed.** Micro-frontends adopted for technical reasons alone create a fragmented, slower interface for no organizational gain. Applied to the right problem, they unblock teams.

**Example.** The storefront is built by two teams, and the team decided against micro-frontends: a modular front end with enforced feature boundaries met its needs. The retailer’s back-office portal, built by six teams across warehouse, finance, customer service and marketing, uses route-based micro-frontends in a shell, each deployed independently, with the shared design system and a single sign-on handled by the shell.

> [!WARNING]
>
> ### Common Pitfall
>
> Micro-frontends with a shared release train. Each team has its own repository, but all micro-frontends are built and released together because of shared dependencies and integration tests. The organization pays for distribution and gains no independence. Choose a composition approach that allows independent deployment, or keep a modular monolith.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a multi-team user interface is structured.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Modular monolithic front end | One to three teams, shared release acceptable | Simple and fast; teams share a release |
> | Route-based micro-frontends | Teams own distinct sections of the product | Independence with little integration; whole-page boundaries |
> | Run-time composed micro-frontends | Several teams contribute to the same pages | Maximum independence; complexity, payload and consistency risks |

<a id="sec-mobile-offline"></a>

## 13.6 Offline, Mobile and Cross-Platform Clients

Mobile and desktop clients run on devices with intermittent connectivity, limited resources and installation cycles that the provider does not control. <a href="#fig-13-6">Figure 13.6</a> shows the architecture of an offline-capable client.



<a id="fig-13-6"></a>

![An offline-capable client with local store and synchronization](../../assets/diagrams/rendered/ch13-offline.png)

*Figure 13.6: An offline-capable client with local store and synchronization*



<a id="sec_13_6_1"></a>

### 13.6.1 Mobile Client Architecture

**Definition.** Mobile client architecture is the internal structure of an installed application on a phone or tablet, including its layers, state, navigation and integration with device capabilities.

**Purpose.** It keeps mobile applications maintainable as features grow and resilient to the constraints of devices and app-store release cycles.

**What it includes.** A layered or feature-based structure with presentation, state and data layers, mirroring the domain-centric ideas of <a href="ch05-domain-centric-architectures.md#sec-domain-centric-architectures">Chapter 5</a>; a repository layer that hides whether data comes from the network or local storage; navigation as explicit state; background work under the platform’s limits; push notifications; and the reality that old versions stay installed, so that back-end APIs must support them (<a href="ch12-api-design.md#sec-api-evolution">Section 12.4</a>) and the app may need a forced-update mechanism for critical changes. Remote configuration and feature flags allow behavior changes without a store release.

**Why it is needed.** Mobile releases are slow to reach all users, and defects cannot be fixed instantly. A structure that isolates network, storage and presentation, combined with remote configuration, limits the damage and the cost of change.

<a id="sec_13_6_2"></a>

### 13.6.2 Offline and Synchronization

**Definition.** Offline capability lets a client function without connectivity by storing data and queued changes locally and synchronizing them with the server when the connection returns.

**Purpose.** It keeps users productive in poor network conditions, which are common for mobile and field work, and it makes the interface fast because reads are local.

**What it includes.** A local store on the device; a classification of which features work offline; queued mutations with client-generated identifiers and idempotency keys, so that replays are safe (<a href="ch12-api-design.md#sec-api-errors-idempotency">Section 12.3</a>); conflict detection and resolution rules, such as last-writer-wins, server-wins, field-level merge or user resolution, chosen per data type; background synchronization; visible sync status; and, for collaborative data, conflict-free replicated data types where the domain allows.

<a id="tbl-13-3"></a>



Table 13.3: Market examples of offline and local-first building blocks (December 2026)

| Kind | Examples |
|:---|:---|
| Libraries of conflict-free replicated data types | <span data-product="automerge">Automerge</span>, <span data-product="yjs">Yjs</span> |
| Sync engines between a local and a server database | <span data-product="electricsql">ElectricSQL</span>, <span data-product="powersync">PowerSync</span> |
| Local databases with synchronization on mobile | <span data-product="couchbase-lite">Couchbase Lite</span>, <span data-product="sqlite">SQLite</span> with a sync layer |



Examples, not recommendations; names and offers change, so check the provider’s current documentation. <span data-product="realm">Realm</span>’s hosted sync ended in September 2025; the local database remains open source.

Local-first software goes a step further than offline support: the copy on the device is the primary one, and the server helps with synchronization, backup and sharing. Conflict-free replicated data types (CRDTs) make this possible for collaborative data, because concurrent changes merge automatically and in the same way on every device. They suit text, lists and shared documents. They do not suit invariants that need one authority, such as stock levels or payments, which stay on the server. Sync engines keep a subset of a server database on the device and send changes back through the server’s rules. The choice depends on the data: collaborative content points to CRDTs, business records with server-side rules to a sync engine.

**Why it is needed.** Clients that assume connectivity fail at the worst moments, in warehouses, on trains or in the field. Offline support designed in from the start is far cheaper than retrofitted synchronization.

<a id="sec_13_6_3"></a>

### 13.6.3 Cross-Platform Approaches

**Definition.** Cross-platform approaches build clients for several platforms, such as web, iOS, Android and desktop, from shared code, ranging from shared business logic to a fully shared interface.

**Purpose.** They reduce duplicated effort and keep behavior consistent across platforms, at some cost in platform fidelity or performance.

**What it includes.** Native applications per platform, with the best fidelity and the most effort; cross-platform interface frameworks that render native or custom components from one codebase; progressive web applications that run in the browser and can be installed, with access to many device capabilities; and shared non-interface code, such as domain logic and API clients, with native interfaces. The choice depends on required device capabilities, performance, team skills and how much the experience should feel native.

**Why it is needed.** Building every client separately multiplies effort and lets behavior diverge; forcing one approach everywhere can sacrifice the experience users expect. A deliberate choice balances the two.

WebAssembly adds another option. It runs compiled code from languages such as Rust, C++ or C# in the browser at near-native speed, and since version 3.0, completed in September 2025, it also supports garbage-collected languages and 64-bit memory better. Teams use it to share one implementation of demanding logic, such as pricing rules or image processing, between browser, server and edge. The same modules can run outside the browser through the WebAssembly System Interface. It complements, rather than replaces, the interface framework.

**Example.** The retailer’s warehouse staff use a mobile picking application that works offline: pick lists are synchronized at the start of a shift, confirmations are queued with idempotency keys and sent when connectivity returns, and conflicts on stock counts are resolved by the server, with the device showing any rejected picks. The customer app uses a cross-platform interface framework with a shared API client, and supports the last three app versions through the mobile backend for frontend.

> [!WARNING]
>
> ### Common Pitfall
>
> Offline added later as a cache. The team caches responses to make the app “work offline”, but changes made offline are lost or duplicated, and conflicts are not detected. Design offline features with queued, idempotent mutations and explicit conflict rules.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how a client handles conflicting offline changes.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Server wins, client informed | Server is authoritative, such as stock and prices | Simple and safe; users may lose work |
> | Field-level merge or last writer wins | Independent fields, low conflict cost | Automatic; possible silent overwrites |
> | User resolution | Valuable content edited by several people | Correct outcomes; extra interaction |

<a id="sec-front-end-performance"></a>

## 13.7 Front-End Performance and Accessibility

Performance and accessibility are qualities that users experience directly, and both are largely decided by architecture. <a href="#fig-13-7">Figure 13.7</a> shows budgets for both checked along the delivery pipeline.



<a id="fig-13-7"></a>

![Performance and accessibility budgets in the delivery pipeline](../../assets/diagrams/rendered/ch13-budgets.png)

*Figure 13.7: Performance and accessibility budgets in the delivery pipeline*



Accessibility targets for a client are often set by the enterprise as a standard that applies to every channel, together with the evidence required to show it is met. The *Enterprise Architecture Handbook* covers accessibility and inclusion as enterprise standards in [Section 23.4](https://github.com/cesarcastrocuba/handbook-enterprise-architecture/blob/read/manuscript/chapters/ch23-sustainable-and-responsible-enterprise-architecture.md#sec-accessibility-inclusion).

<a id="sec_13_7_1"></a>

### 13.7.1 Performance Budgets and Core Metrics

**Definition.** A performance budget is a set of limits on measures that affect user-perceived performance, such as page weight, script size and user-centric timing metrics, enforced during development.

**Purpose.** It turns performance from a late optimization into a constraint that every change must respect, so that regressions are caught when they are introduced.

**What it includes.** User-centric metrics, such as the Core Web Vitals: largest contentful paint for loading, interaction to next paint for responsiveness and cumulative layout shift for visual stability, with thresholds at the 75th percentile of real users; budgets for script and image weight per route; measurement in the lab during builds and in the field through real-user monitoring; and techniques such as code splitting, image optimization, preloading critical resources, caching with content-hashed assets, fewer round trips and reducing main-thread work (Grigorik).

**Why it is needed.** Front-end performance degrades one dependency and one image at a time. Without budgets and field data, a team discovers the problem when conversion rates drop.

<a id="sec_13_7_2"></a>

### 13.7.2 Accessibility by Design

**Definition.** Accessibility by design means building interfaces that people with disabilities can perceive, operate and understand, following the <span data-source="w3c-2023-web-content-accessibility">Web Content Accessibility Guidelines</span> (WCAG), and making that a property of the architecture rather than of individual screens.

**Purpose.** It makes the product usable by everyone, meets legal obligations in many jurisdictions and usually improves usability for all users.

**What it includes.** Semantic HTML and correct roles; keyboard operability and visible focus; text alternatives for images; sufficient contrast; forms with labels and clear errors; respect for user preferences such as reduced motion; accessible components in the design system, so that features inherit accessibility; automated checks in the build, which find a part of the issues; and manual testing with keyboards and screen readers for the rest. The current version of the guidelines, WCAG 2.2, sets the usual target of conformance level AA.

**Why it is needed.** Accessibility retrofitted screen by screen is expensive and incomplete. Accessibility built into components and checked continuously is cheap and durable.

In the European Union, accessibility has become a legal requirement for many consumer services. The <span data-source="eu-directive-2019-882">European Accessibility Act</span>, Directive (EU) 2019/882, applies since 28 June 2025 to e-commerce, banking services, electronic books, passenger transport services and other areas, whether or not the provider is based in the Union. Microenterprises that provide services are exempt. <span data-source="etsi-2026-en-301-549">EN 301 549</span> version 4.1.1, published in September 2026, adopts WCAG 2.2 level AA. It gives presumption of conformity under the Act once it is cited in the Official Journal. National authorities can enforce the rules, and consumers can complain. For an online shop, the whole path from search to payment is in scope, including the components that the shop takes from suppliers, such as payment forms and chat widgets. The design system is therefore the most effective place to meet the obligation.

<a id="sec_13_7_3"></a>

### 13.7.3 Internationalization and Front-End Observability

**Definition.** Internationalization prepares the client for several languages, regions and formats; front-end observability collects data about real users’ performance, errors and behavior.

**Purpose.** Internationalization lets the product enter new markets without rewriting the interface; observability shows what users actually experience, which lab tests cannot.

**What it includes.** For internationalization: externalized text with message formats that handle plurals and gender; locale-aware formatting of dates, numbers and currencies; support for right-to-left layouts; and fonts and layouts that tolerate longer text. For observability: real-user monitoring of performance metrics, client error reporting with source maps, tracing that links client actions to back-end traces (<a href="ch20-observability-operability.md#sec-observability-operability">Chapter 20</a>), and privacy-respecting analytics with consent where required.

**Why it is needed.** Hard-coded text and formats block expansion into new markets, a change the checkout faced (<a href="ch03-quality-attribute-tactics.md#sec-modifiability-testability">Section 3.2</a>). Without field data, teams optimize what they can see in the lab and miss what users suffer.

**Example.** The storefront’s pipeline enforces a budget of 170 kilobytes of compressed script for the product page and fails the build if exceeded. Real-user monitoring showed that interaction to next paint on the checkout page exceeded its threshold on mid-range phones; the cause was a large validation library loaded on every keystroke, replaced by lighter validation, which brought the metric within the threshold. Automated accessibility checks run on every component in the design system, and a quarterly manual audit with screen readers covers the main flows.

> [!WARNING]
>
> ### Common Pitfall
>
> Measuring only on developer machines. Pages are fast on fast laptops and office networks, and the team believes performance is fine. Real users on mid-range phones and mobile networks experience something else. Use field data from real-user monitoring, and test on representative devices.

> [!IMPORTANT]
>
> ### Decision & Trade-off
>
> Decide how front-end quality budgets are enforced.
>
> | Option | Choose when | Consequences |
> |:---|:---|:---|
> | Build fails on budget breach | Performance and accessibility are top characteristics | Regressions blocked early; budgets need maintenance |
> | Warnings with review | Budgets new or noisy | Visibility without blocking; regressions may slip |
> | Periodic audits only | Low-traffic internal tools | Little effort; problems found late |

<a id="sec-front-end-worked-example"></a>

## 13.8 Worked Example — Rebuilding the Storefront Client

*In practice:* The old storefront was a single, client-rendered application with a global store holding all data. First visits on mobile took over six seconds to show products, prices sometimes differed between pages, and two teams queued their releases behind each other.

**Decisions.** <a href="#tbl-13-4">Table 13.4</a> summarizes the architecture chosen for the rebuild.

<a id="tbl-13-4"></a>



Table 13.4: Architecture decisions for the storefront rebuild

| Concern | Decision | Reason |
|:---|:---|:---|
| Rendering | Static for content, server-rendered product pages, client-rendered checkout | First-visit performance and search; interaction where needed |
| State | Query cache for server data; state machine for checkout; URL for filters | Fresh data; explicit pending-payment states |
| Composition | Web and mobile backends for frontends, owned by the storefront team | Few calls per screen; tokens kept out of the browser |
| Components | Design-system package; feature folders with lint-enforced boundaries | Consistency and accessibility; local change |
| Team structure | Modular front end, no micro-frontends | Two teams; release queue solved by trunk-based delivery |
| Quality | Script budgets in the build; real-user Core Web Vitals; accessibility checks | Regressions caught at the change that causes them |



**Migration.** The new storefront was introduced route by route behind the same domain, starting with product pages, using the strangler approach of <a href="ch11-decomposition.md#sec-migration-patterns">Section 11.5</a> at the edge.

**Live status and tests.** Two further decisions completed the design. The confirmation page polls the order resource with backoff while payment is pending, and the mobile app relies on push notifications, so that the checkout needed no long-lived connections (<a href="#sec_13_2_4">Section 13.2.4</a>). The test architecture followed the feature boundaries: unit tests for the checkout state machine, component and feature tests against a mock of the backend for frontend, contract tests with the backend for frontend, and three browser journeys (<a href="#sec_13_4_4">Section 13.4.4</a>). The full front-end suite ran in under six minutes, which made trunk-based delivery practical for both teams.

**Who builds the client.** Two teams work in the storefront’s code: the storefront team owns the checkout, the account pages, the mobile app and both backends for frontend, and the catalogue team owns the product listing and product pages, close to the Catalogue service it also runs (<a href="ch24-socio-technical-architecture.md#sec-socio-technical-worked-example">Section 24.6</a>). Before the rebuild, both teams released one bundle and queued behind each other. The feature folders follow the same split, and the lint rules that enforce feature boundaries also define which team reviews a change, so the code structure and the review routing say the same thing.

**Alternatives considered.** Three other client architectures were evaluated and recorded. Keeping the client-rendered application and adding server rendering to every route would have improved first visits, but it would have rendered the checkout on the server for no benefit and kept the global store that caused the price inconsistencies. Splitting the storefront into micro-frontends, one per team, was rejected using the signals of <a href="#sec_13_5_3">Section 13.5.3</a>: two teams and a shared design system do not need run-time composition, and the release queue had a cheaper cure in trunk-based delivery. A content-first approach with interactive islands on otherwise static pages suited the content routes, and was adopted there, but could not serve the personalized checkout. The chosen per-route rendering model combines the parts of each option that fit each route.

**Budgets and measures.** The team set budgets before the migration and checked them on every build and in real-user data. The script budget is 170 kilobytes compressed for product pages and 250 for the checkout, measured in the build. Largest contentful paint must stay under 2.5 seconds and interaction to next paint under 200 milliseconds at the 75th percentile on mobile, measured from real users. Every page must pass the automated accessibility checks at the standard’s AA level, with a manual keyboard and screen-reader review before each new route goes live. A build that breaks a script budget fails; a real-user measure that breaks its budget for three days opens an issue for the owning team. The checkout’s state machine, with its address, delivery, payment, `PAYMENT_PENDING`, confirmed and failed states, is shown in the component library with an example of each, so that designers and developers review the same states.

**Result.** Largest contentful paint at the 75th percentile on mobile fell from 6.1 to 2.2 seconds. Price inconsistencies disappeared because no page held prices in a long-lived client store. Once feature boundaries were enforced and the build pipeline was split by feature tests, both teams merged to trunk. They released the shared bundle several times a day, so neither team queued behind the other.

> [!NOTE]
>
> ### Review Checklist — Client and Front-End Architecture
>
> - The rendering model is chosen per route from freshness, personalization, interactivity and search needs.
> - Server data is managed as a cache owned by the server, separate from interface state.
> - Each client type has a backend for frontend owned by its team, with no domain rules in it.
> - Features are organized by domain with enforced boundaries, and shared components come from a design system.
> - Micro-frontends are used only when several teams are blocked, with independent deployment.
> - Offline features use queued, idempotent mutations and explicit conflict rules.
> - Performance and accessibility budgets are checked in every build and against real-user data.
> - Live updates use the simplest mechanism that meets freshness needs, and clients re-fetch state after reconnecting.
> - Front-end tests follow feature boundaries, with contract tests against the backend for frontend and few browser journeys.

<a id="sec_13_9"></a>

## 13.9 Chapter Review

<a id="sec_13_9_1"></a>

### 13.9.1 Key Takeaways

- Choose the rendering model per route: static or server rendering for fast first visits and search, client rendering for rich interaction after load.
- Separate the kinds of client state; server data belongs in a fetching cache, interface state as close to its component as possible, shareable state in the URL.
- A backend for frontend shapes data for the screens of one client and can keep access tokens out of the browser.
- Components and a design system decide how consistently and how fast features are added; micro-frontends solve an organizational problem and add real technical cost.
- Offline-capable clients need an explicit synchronization and conflict policy, because installed versions and connectivity are outside the provider’s control.
- Performance and accessibility are architectural qualities: set budgets, check them in the build and watch them in real-user data.

<a id="sec_13_9_2"></a>

### 13.9.2 Review Questions

1.  How would you choose between server-side, static and client-side rendering for a product page and for the checkout (<a href="#sec-rendering-models">Section 13.1</a>)?
2.  Why did holding prices in a long-lived global store cause inconsistencies, and where should server data live instead (<a href="#sec-client-state">Section 13.2</a> and <a href="#sec-front-end-worked-example">Section 13.8</a>)?
3.  What belongs in a backend for frontend, and what must stay in the domain services (<a href="#sec-bff">Section 13.3</a>)?
4.  When are micro-frontends worth their cost compared with a modular front end in one repository (<a href="#sec-micro-frontends">Section 13.5</a>)?

<a id="sec_13_10"></a>

## 13.10 Further Reading

<!-- library:further-reading ch13 -->

- Mezzalira, L. *Building Micro-Frontends*. O’Reilly, 2021. Principles, composition approaches and organizational aspects of micro-frontends.
- Grigorik, I. *High Performance Browser Networking*. O’Reilly, 2013. Networking fundamentals that determine web performance.
- Tidwell, J., Brewer, C. and Valencia, A. *Designing Interfaces*, 3rd ed. O’Reilly, 2020. Interaction design patterns; complementary to the architectural view of this chapter.
- W3C. *Web Content Accessibility Guidelines (WCAG) 2.2*. 2023. The accessibility success criteria and conformance levels.
- Newman, S. *Building Microservices*, 2nd ed. O’Reilly Media, 2021. The backend-for-frontend pattern and user interface decomposition.
- Directive (EU) 2019/882 on the accessibility requirements for products and services (European Accessibility Act). Applies from 28 June 2025.
- Kleppmann, M., Wiggins, A., van Hardenberg, P. and McGranaghan, M. “Local-First Software: You Own Your Data, in Spite of the Cloud”. Onward! 2019.
- WebAssembly Community Group. “Wasm 3.0 Completed”. webassembly.org, 17 September 2025.

<!-- /library -->

- *Solutions Architecture Handbook*, [Section 11.6](https://github.com/cesarcastrocuba/handbook-solutions-architecture/blob/read/manuscript/chapters/ch11-application-architecture.md#sec_11_6): client application architecture at solution level.
- This chapter in the security trilogy: *Security Architecture Handbook*, [Chapter 17, Application and API Security Architecture](https://github.com/cesarcastrocuba/handbook-security-architecture/blob/read/manuscript/chapters/ch17-application-and-api-security.md#sec-application-api-security).

---

← [12. API and Interface Design](ch12-api-design.md) · [Contents](../../README.md) · [14. Messaging and Event-Driven Design](ch14-messaging-events.md) →
