# Claude Code cloud environment: Android

Settings for a Claude Code cloud environment with the Android SDK preinstalled.
Made for BitChat.

| Setting | Value |
| --- | --- |
| Name | `Android` |
| Network access | Limited |
| Package managers | Allowed |
| MCP server hosts | Allowed |
| Allowed hosts | `dl.google.com` |
| Environment variable | `ANDROID_HOME=/opt/android-sdk` |
| Secrets | None |
| Setup script | Contents of [`setup.sh`](setup.sh) |

## What the setup script does

1. Installs the Android command-line tools into `/opt/android-sdk`.
2. Accepts the SDK licenses.
3. Installs `platform-tools`, `platforms;android-36` and `build-tools;36.0.0`.
4. Installs `platforms;android-35` and `build-tools;34.0.0`, because BitChat has
   `compileSdk = 35` and Android Gradle plugin 8.7 defaults to build-tools 34.0.0.
5. Makes `gradlew` executable in each cloned repo, and sets `core.fileMode false`
   there so git doesn't show it as a change.
6. Adds a Gradle init script that tries Google's mirror of Maven Central first, because
   Central often rate-limits cloud containers (HTTP 429). Central stays as the fallback.
7. Writes `~/.claude/CLAUDE.md`, replacing any existing one, with instructions for Claude.

It is safe to run again.

## Using it

Create a cloud environment in Claude Code with the settings above and paste
`setup.sh` into its Setup script field.

The environment keeps its own copy of the script. Changing `setup.sh` here does
not change the environment: paste the new version into its settings too.
