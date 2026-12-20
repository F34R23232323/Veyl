# Veyl build status

Veyl's interface, settings hub, Welcome page, new tab page, and About dialog are maintained in this repository. The current Windows preview is assembled from a pinned Firefox Runtime and local Veyl assets. It is intended for development and inspection.

## Local preview

After building the browser assets and staging a compatible Runtime, run:

```powershell
deno task feles-build build --phase before-mach
deno task feles-build build --phase after-mach
./tools/build-veyl-preview.ps1
./Start-Veyl.ps1
```

The preview builder restores static page mounts, applies the browser startup hook needed for `about:hub`, copies the assets in `veyl-branding/`, sets Windows executable icon and version metadata, and creates `browser/application.ini` with Veyl's application name. The launcher passes this file with `-app`. Both scripts default to the isolated `veyl-next` preview. Close running Veyl previews before rebuilding because they share staged Runtime assets.

This preview has automatic updates disabled. The preview builder replaces Firefox's misleading update failure in the Privacy and security card with a development-preview notice and a link to Veyl releases. Rebuild and restart the preview to receive that change; it cannot change the title of an already running window.

## Windows preview installer

For a normal setup experience, build the portable preview stage and compile the experimental per-user installer:

```powershell
./tools/package-veyl-portable-preview.ps1
./tools/package-veyl-preview-installer.ps1
```

The installer is `_dist/releases/Veyl-0.1.0-preview.1-win-x64-installer.exe`. It installs to `%LOCALAPPDATA%/Programs/Veyl Preview`, adds a Start Menu shortcut and an Apps & Features uninstall entry, and keeps browsing data in `%LOCALAPPDATA%/Veyl Preview/Profile`. Uninstalling leaves the profile so users can keep their data. This remains an **experimental preview**; its compiled Runtime still carries Floorp identity in some places, and users must download future versions manually. Publish it only with an explicit preview label and these limitations.

## Native release work

The preview still inherits its compiled application ID, updater configuration, and some service integration from the pinned Runtime. A distributable Veyl release requires native Runtime branding and rebuilt artifacts, including application identifiers, installer metadata, update endpoints, and operating system integration. The Runtime source commit is recorded in `floorp-runtime.lock.json`; cross-platform changes belong in `.github/patches/floorp-runtime/common/`.

Veyl includes code derived from Mozilla Firefox and Floorp. Their license notices and source attribution remain part of the project. See [LICENSE](LICENSE).
