#!/bin/bash
set -e
SDK=/opt/android-sdk
SDKM="$SDK/cmdline-tools/latest/bin/sdkmanager"

# Android command-line tools
if [ ! -x "$SDKM" ]; then
  mkdir -p "$SDK/cmdline-tools"
  T=$(mktemp -d)
  curl -fsSL --retry 3 -o "$T/tools.zip" \
    https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip
  unzip -q "$T/tools.zip" -d "$T"
  rm -rf "$SDK/cmdline-tools/latest"
  mv "$T/cmdline-tools" "$SDK/cmdline-tools/latest"
  rm -rf "$T"
fi

# Licenses and packages (BitChat has compileSdk 35; AGP 8.7 defaults to build-tools 34.0.0)
yes | "$SDKM" --sdk_root="$SDK" --licenses >/dev/null
"$SDKM" --sdk_root="$SDK" "platform-tools" \
  "platforms;android-36" "build-tools;36.0.0" \
  "platforms;android-35" "build-tools;34.0.0" >/dev/null

# Make ./gradlew runnable in each cloned repo, without git showing it as a change
for g in */gradlew; do
  if [ -f "$g" ]; then
    chmod +x "$g"
    git -C "$(dirname "$g")" config core.fileMode false
  fi
done

# Try Google's mirror first: Maven Central often rate-limits cloud containers (HTTP 429)
mkdir -p ~/.gradle/init.d
cat > ~/.gradle/init.d/maven-central-mirror.gradle <<'GRADLE'
def mirrorFirst = { repos ->
  if (!repos.any { it instanceof MavenArtifactRepository && it.url.host == 'repo.maven.apache.org' }) return
  def mirror = repos.maven {
    name = 'MavenCentralMirror'
    url = 'https://maven-central.storage-download.googleapis.com/maven2/'
    content { excludeGroupByRegex('androidx\\..*'); excludeGroupByRegex('com\\.android\\..*') }
  }
  repos.remove(mirror)
  repos.addFirst(mirror)
}
settingsEvaluated { s ->
  mirrorFirst(s.pluginManagement.repositories)
  mirrorFirst(s.dependencyResolutionManagement.repositories)
}
allprojects { afterEvaluate { p -> mirrorFirst(p.repositories) } }
GRADLE

# Instructions for Claude
mkdir -p ~/.claude
cat > ~/.claude/CLAUDE.md <<'MD'
Android SDK is at /opt/android-sdk.
Never install or download it.
Check code with ./gradlew :app:compileDebugKotlin -q.
No clean or full assemble unless asked.
Read only error lines.
If the SDK is missing, say so and stop.
MD
