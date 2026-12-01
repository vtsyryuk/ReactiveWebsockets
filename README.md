# ReactiveWebsockets

[![CI](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/ci.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/ci.yml)
[![GitHub Actions](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/actions.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/actions.yml)
[![CodeQL](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/codeql.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/codeql.yml)
[![Cloud E2E](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/cloud-e2e.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/cloud-e2e.yml)
[![SonarCloud](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/sonarcloud.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/sonarcloud.yml)
[![Dependency Review](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/dependency-review.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/dependency-review.yml)
[![Dependency Submission](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/dependency-submission.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/dependency-submission.yml)
[![Publish](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/publish.yml/badge.svg)](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/publish.yml)

ReactiveWebsockets is a small Java library for routing websocket subscribe/unsubscribe requests to RxJava streams and publishing replies back to websocket clients.

<!-- ci-status:start -->
## CI Status

| Build | Line Coverage | Branch Coverage | Instruction Coverage | Workflow Run |
| --- | ---: | ---: | ---: | --- |
| ✅ Passing | 98.21% | 87.84% | 98.03% | [#143](https://github.com/vtsyryuk/ReactiveWebsockets/actions/runs/46591591146) |

Last updated from `master` at 2026-12-01 06:35 UTC for commit `be1e36e`.
<!-- ci-status:end -->

## Project Links

- Live demo: https://reactivewebsockets.onrender.com
- Render blueprint: `render.yaml`
- Cloud E2E workflow: https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/cloud-e2e.yml
- Latest verified cloud run: https://github.com/vtsyryuk/ReactiveWebsockets/actions/runs/42855826892
- SonarCloud summary: https://sonarcloud.io/project/overview?id=vtsyryuk_ReactiveWebsockets

## Demo and Cloud E2E Status

| Component | Status | Where to check |
| --- | --- | --- |
| Browser demo | Deployed on Render | [Open demo](https://reactivewebsockets.onrender.com) |
| Cloud browser E2E | Verified against the deployed demo | [Verified run](https://github.com/vtsyryuk/ReactiveWebsockets/actions/runs/42855826892) |
| SonarCloud | GitHub Actions analysis with coverage and an enforced quality gate | [Analysis workflow](https://github.com/vtsyryuk/ReactiveWebsockets/actions/workflows/sonarcloud.yml) |
| Deployment configuration | Docker image and Render Blueprint included | [render.yaml](render.yaml) |

The hosted test exercises subscriptions, routed replies and shared-topic cleanup in Chromium. A deployment is already configured; no additional cloud service is needed for this demo. For another deployment, pass its URL as the Cloud E2E workflow’s `base_url` input.

## Requirements

- Java 25
- Gradle Wrapper (version pinned in `gradle/wrapper/gradle-wrapper.properties`)
- RxJava 3
- JUnit 6 and Mockito 5 for tests

## Build

```bash
./gradlew clean check
```

The CI workflow builds the library, runs tests, generates JaCoCo XML/HTML coverage, enforces the configured `coverageMinimum`, uploads build artifacts, and publishes a Gradle build scan. CodeQL, SonarCloud, Dependency Review, Dependabot, Gradle dependency submission, cloud UI E2E tests, and GitHub Actions workflow linting are enabled for quality, supply-chain, deployment, and workflow scanning.

## Test and Coverage

```bash
./gradlew test jacocoTestReport
```

Coverage reports are written to:

- HTML: `build/reports/jacoco/test/html/index.html`
- XML: `build/reports/jacoco/test/jacocoTestReport.xml`

Gradle is configured to use a Java 25 toolchain. If Java 25 is not available locally, Gradle can download a matching toolchain through the Foojay resolver.

## SonarCloud

Analysis, activation, coverage, and quality-gate behavior are documented in [the shared SonarCloud setup guide](.github/SONARCLOUD.md).

## Publish

See **Versioned packages and deployment archives** below for current coordinates and release instructions.

## Basic Usage

```java
ReplyMessageService replies = new ReplyMessageService();
SubscriptionRouter router = new SubscriptionRouter(replies.getStream());

router.getRequestStream().subscribe(request -> {
    // Forward subscribe/unsubscribe commands to your upstream websocket.
});

MessageSubject subject = MessageSubject.of("topic", "prices");
router.getDataStream(subject).subscribe(reply -> {
    // Handle replies for this subject.
});
```

## Demo Deployment

The library includes a small HTTP demo service with a browser UI and JSON API. It demonstrates:

- browser clients subscribing to fake websocket topics
- `SubscriptionRouter` emitting upstream subscribe/unsubscribe commands
- publishing replies through `ReplyMessageService`
- multiple clients sharing one upstream topic in a simulation

The hosted demo is deployed on Render at https://reactivewebsockets.onrender.com.

Run it locally:

```bash
./gradlew run
```

Then try:

```bash
open http://localhost:8080
curl http://localhost:8080/api/topics
curl -X POST 'http://localhost:8080/api/subscribe?client=alice&topic=prices'
curl -X POST 'http://localhost:8080/api/publish?topic=prices&content=price=42.10'
curl -X POST 'http://localhost:8080/api/simulate?topic=alerts'
```

### Render Free Cloud Demo

The repository includes `Dockerfile` and `render.yaml` for deploying the demo as a Render Free web service. In Render, create a new Blueprint from this repository. The service starts the Java demo container, exposes `/health`, serves the browser UI from `/`, and keeps demo subscriptions in memory.

Render Free web services are suitable for demos and hobby projects, but they can spin down after idle time and their local filesystem is ephemeral. Do not use the demo deployment as production storage or coordination infrastructure.

### Cloud UI E2E

The `Cloud E2E` workflow runs Playwright browser tests against the deployed Render demo. It can run after successful deployment status events, runs daily to keep the cloud demo and status badge fresh, and can also be run manually from GitHub Actions with an optional `base_url` override.

The current Render demo URL was verified by the `Cloud E2E` workflow in run [#42855826892](https://github.com/vtsyryuk/ReactiveWebsockets/actions/runs/42855826892).

Run the same tests locally against any deployed demo:

```bash
npm ci --ignore-scripts
PLAYWRIGHT_BASE_URL=https://reactivewebsockets.onrender.com npm run test:e2e
```

## Message Flow

1. A client sends a `RequestMessage` with `Subscribe` or `Unsubscribe`.
2. `RequestMessageHandler` opens or closes the subject subscription.
3. `SubscriptionRouter` emits upstream request messages only once per subject while one or more local subscribers exist.
4. `ReplyMessageHandler` publishes upstream replies into `ReplyMessageService`.
5. Matching `ReplyMessage` values are sent back to subscribed websocket sessions.

## Implementation Notes

`SubscriptionRouter` keeps one shared stream per `MessageSubject`. The first local subscriber emits an upstream `Subscribe` request, additional local subscribers reuse the same stream, and the last disposal emits an upstream `Unsubscribe` request. Streams are stored in a `ConcurrentHashMap` so concurrent session callbacks resolve the same subject to the same shared stream.

`RequestMessageHandler` serializes inbound websocket requests through an RxJava `PublishSubject` before processing them on the configured scheduler. Active data-source subscriptions are also kept in a `ConcurrentHashMap`; duplicate subscribe/unsubscribe commands are handled as idempotent operations and reported through diagnostics instead of throwing back into the websocket runtime.

`SocketEndpoint` owns the per-session `Disposable` returned by the configured `SessionManager`. On close, it disposes the session handler, publishes a diagnostic message, and emits a close event through a serialized RxJava subject so reconnection code can react without depending on websocket container threading.

`AutoReconnection` is lifecycle-driven rather than method-synchronized:

- `closeRequested` is a one-way flag set by `close()` so timer callbacks stop retrying after shutdown begins.
- `scheduledReconnectAttempt` is a `SerialDisposable`; replacing it cancels the previous reconnect timer, and disposing it cancels the current retry loop.
- `activeServerSession` tracks the live websocket session owned by the controller. If a connection completes while `close()` is racing, the late session is closed immediately and cleared.

This keeps the shared state small and explicit: reconnect timers, close events, and successful connections can arrive on different threads, but they coordinate through those lifecycle fields rather than a broad method-level monitor.

## Notes

- Internal RxJava subjects are serialized for safe concurrent websocket callbacks.
- Reconnection retry timers and late successful sessions are disposed when `AutoReconnection.close()` is called.
- Timestamps use `java.time.Instant` and serialize as ISO-8601 strings.

## Versioned packages and deployment archives

Current release: **2.0.2** (tag `v2.0.2`). Java 25 is required.

Maven coordinates: `vt.reactivews:reactivewebsockets:2.0.2`. The Maven-compatible repository is `https://maven.pkg.github.com/vtsyryuk/ReactiveWebsockets`.

```groovy
repositories {
    mavenCentral()
    maven {
        url = uri('https://maven.pkg.github.com/vtsyryuk/ReactiveWebsockets')
        credentials {
            username = System.getenv('GITHUB_ACTOR')
            password = System.getenv('GITHUB_TOKEN')
        }
    }
}
dependencies { implementation 'vt.reactivews:reactivewebsockets:2.0.2' }
```

GitHub Packages requires authentication for downloads, including public Maven packages. For local consumers use a classic token with `read:packages`; for another repository's Actions workflow, grant that repository package access and use its `GITHUB_TOKEN`. Keep credentials in environment variables or secrets. This is a Maven-compatible GitHub registry, not Maven Central.

[Download release artifacts](https://github.com/vtsyryuk/ReactiveWebsockets/releases/tag/v2.0.2) for direct deployment or offline testing: library/demo JARs, sources, Javadoc, POM/module metadata, application ZIP/TAR archives with dependencies and launch scripts, and `SHA256SUMS`. Extract the application archive and run its `bin/` launcher; set `PORT` to choose the demo's HTTP port. Verify downloads with `sha256sum -c SHA256SUMS`.

The Publish workflow validates every PR, starts the packaged demo and checks `/health`. Publishing a `v<VERSION>` GitHub release publishes the Maven package, resolves it from a fresh Gradle consumer, and attaches verified release files. Manual runs only validate unless `publish` is enabled; publishing requires an existing tag/release at exactly the verified commit. Update `VERSION` before the next release. Existing versions and release assets are never overwritten.

The canonical Maven artifact ID is lowercase `reactivewebsockets`; use the coordinates above for this release.
