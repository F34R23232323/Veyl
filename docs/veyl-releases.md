# Veyl releases

## Experimental portable preview

`tools/package-veyl-portable-preview.ps1` packages a rebuilt local `veyl-next` preview as a self-contained Windows x64 ZIP. Its launcher keeps a separate profile inside the extracted folder. This preview still has Floorp's compiled identity in places, has no automatic updater, and is not an installer. Label any GitHub prerelease containing it as experimental and keep it separate from stable, beta, and nightly native installer tags.

Build the preview with `tools/build-veyl-preview.ps1`, run the portable packager from the repository root, and verify an extracted copy launches with a fresh profile before uploading it.

## Native installer channels

The [Veyl Windows release workflow](../.github/workflows/veyl-release.yml) creates separate draft GitHub releases for stable (`v1.0.0`), beta (`v1.0.0-beta.1`), and nightly (`v1.0.0-nightly.1`) versions.

Build a native Windows x64 Veyl installer from the exact commit to release, then dispatch the workflow with its successful workflow run ID and artifact name. The artifact must contain exactly `Veyl-<version>-win-x64-installer.exe`. The release workflow checks the source commit, installer size, Veyl PE metadata, and SHA-256 hash. It refuses to replace an existing release tag.

Before publishing the draft, install it in a clean environment and verify the application's native identity, launch, update behavior, and uninstall. The local preview and existing Floorp packaging workflows do not produce eligible Veyl installers. A Veyl native Runtime build and installer pipeline are still required before the first distributable release.
