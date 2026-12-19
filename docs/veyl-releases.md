# Veyl releases

The [Veyl Windows release workflow](../.github/workflows/veyl-release.yml) creates separate draft GitHub releases for stable (`v1.0.0`), beta (`v1.0.0-beta.1`), and nightly (`v1.0.0-nightly.1`) versions.

Build a native Windows x64 Veyl installer from the exact commit to release, then dispatch the workflow with its successful workflow run ID and artifact name. The artifact must contain exactly `Veyl-<version>-win-x64-installer.exe`. The release workflow checks the source commit, installer size, Veyl PE metadata, and SHA-256 hash. It refuses to replace an existing release tag.

Before publishing the draft, install it in a clean environment and verify the application's native identity, launch, update behavior, and uninstall. The local preview and existing Floorp packaging workflows do not produce eligible Veyl installers. A Veyl native Runtime build and installer pipeline are still required before the first distributable release.
