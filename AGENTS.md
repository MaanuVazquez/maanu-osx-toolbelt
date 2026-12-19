# maanu-osx-toolbelt

This repository contains macOS tools. `audio-defaults` is a `launchd` service. When a preferred audio device connects, the service makes it the default input or output and sets its volume to maximum.

## Repository layout

- Put production source files and tool scripts under `src/`. Group files by tool. Keep tests under `tests/` and repository metadata at the root.
- The existing audio tool still has files at the root. When you move them, update the installer, uninstaller, build commands, and ignore rules together. Do not add new production files at the root.
- Do not commit compiled binaries or machine-specific configuration. Do not extend the legacy `audio-defaults.sh` polling script.

## Audio service rules

- Use CoreAudio directly. Do not add a dependency for device selection.
- Apply preferences at startup and when a preferred device appears. Do not override manual device changes while the preferred device stays connected.
- Match device names exactly. Read `config.json` next to the executable, not from the working directory. Resolve script paths from `BASH_SOURCE` so installation works from any directory.
- Keep the LaunchAgent label `com.maanu.audio-defaults` the same in the installer and uninstaller.

The current build command is `swiftc audio-defaults.swift -o audio-defaults`. Use `./audio-defaults --list-inputs` and `./audio-defaults --list-outputs` to check the compiled CLI. `./install.sh` and `./uninstall.sh` change the current user's LaunchAgent. Do not run them as routine build checks.

## Tests

- Write black-box unit tests against public interfaces. Check observable results. Do not test private functions, internal call order, or implementation details. Do not add exports or flags only for tests.
- Run end-to-end tests against the built macOS binaries and real entry points. Check exit status, output, and observable system effects. Do not replace the code under test with mocks.
- Use an isolated macOS environment for tests that install a LaunchAgent or change audio defaults. Restore the original settings during cleanup.
- Run the affected tests before merging. Report any checks that need hardware or a macOS environment that was not available.

## Commits and releases

- Use Conventional Commits: `type(scope): description`. The scope is optional. Use `feat` for new behavior and `fix` for corrections. Mark incompatible changes with `!` or a `BREAKING CHANGE:` footer. Use `docs`, `test`, `refactor`, `build`, or `ci` for changes of those types.
- Use Semantic Versioning and tag releases as `vMAJOR.MINOR.PATCH`. Bump the major version for incompatible changes, the minor version for backward-compatible features, and the patch version for backward-compatible fixes. Treat command names, flags, and configuration as public interfaces.
- Build macOS binaries from the tagged revision. Attach binaries for Apple silicon (`arm64`) and Intel (`x86_64`) to every GitHub release. A universal binary can cover both architectures. A source archive does not satisfy this requirement.
- Before publishing, run the release checks and verify the attached binaries on their supported architectures. Include release notes with user-facing changes and any migration steps. Do not publish a release unless the user asks.
