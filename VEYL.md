# Veyl on Floorp

This checkout tracks [Floorp](https://github.com/Floorp-Projects/Floorp) as `origin` and uses the Veyl artwork from `C:\TayCode\Browser\Veyl\branding`. The files copied into `veyl-branding/` are local build inputs, so the UI can build without depending on the other workspace.

The shared welcome UI, custom About dialog, settings About page, and Firefox-style new tab header now use Veyl marks. `libs/ui/brand.tsx` retains its existing exported component name for compatibility with its callers.

A local preview is generated at `_dist/bin/veyl` by `tools/build-veyl-preview.ps1`. It copies the staged Runtime, replaces its loose branding resources and English brand strings, and sets the Windows executable icon and version metadata. Start it with `Start-Veyl.ps1`, which uses an isolated profile and disables updates. Install the local `rcedit` dependency under `.veyl-tools` before regenerating it. This preview still contains Floorp's compiled application identity and is not a distributable Veyl build.

The pinned Floorp Runtime source is checked out separately at `runtime-src/` with Veyl native branding prepared under `.github/assets/branding/veyl/`. That nested checkout is ignored by the UI repository so its large source tree is not accidentally added to a UI commit. A full native Runtime rebuild is still required.

## Runtime identity still required

Floorp's executable name, app IDs, installer, operating-system icons, `chrome://branding` resources, profile directory, update endpoints, and service URLs are supplied by its separate Firefox Runtime and packaging pipeline. They still identify Floorp in this checkout. Prepare a Veyl Runtime fork and replace those resources before distributing or installing this as Veyl. Disable or redirect Floorp's update and telemetry endpoints as part of that work. Keep upstream license notices and attribution.

The original asset descriptions and provenance are in `C:\TayCode\Browser\Veyl\branding\README.md`.
