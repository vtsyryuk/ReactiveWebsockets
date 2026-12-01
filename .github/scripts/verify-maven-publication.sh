#!/usr/bin/env bash
set -euo pipefail
export PUBLICATION_COORDINATES="$1:$2:$3"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
printf "rootProject.name = 'published-artifact-smoke'\n" > "$work/settings.gradle"
cat > "$work/build.gradle" <<'GRADLE'
plugins { id 'base' }
repositories {
    mavenCentral()
    maven {
        url = uri('https://maven.pkg.github.com/' + System.getenv('GITHUB_REPOSITORY'))
        credentials {
            username = System.getenv('GITHUB_ACTOR')
            password = System.getenv('GITHUB_TOKEN')
        }
    }
}
configurations { smoke { canBeResolved = true; canBeConsumed = false } }
dependencies { add('smoke', System.getenv('PUBLICATION_COORDINATES')) }
tasks.register('verifyPublishedArtifact') {
    doLast {
        def artifacts = configurations.smoke.resolve()
        if (artifacts.empty) { throw new GradleException('No published artifact resolved') }
        println('Resolved published artifact and runtime dependencies: ' + artifacts*.name)
    }
}
GRADLE
for attempt in 1 2 3; do
  if ./gradlew -p "$work" verifyPublishedArtifact --refresh-dependencies --no-configuration-cache; then exit 0; fi
  if [[ "$attempt" != 3 ]]; then sleep 10; fi
done
exit 1
