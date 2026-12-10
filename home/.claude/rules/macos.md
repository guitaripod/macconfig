# This machine: macbook (macOS)

- Store, release, signing and build-host rules for this Mac (the Midgar operations vault, `buildvm` on a major macOS beta) live in the `app-store` skill; how an App Store Connect app reaches Marcus's devices is the TestFlight rule in `~/.claude/CLAUDE.md`.
- iOS Simulators stay slim through `simslim watch` (LaunchAgent `~/Library/LaunchAgents/com.marcus.simslim-watch.plist`, profile `~/claudeconfig/simslim/dev.json`); the commands live in the `ios-dev` skill.
