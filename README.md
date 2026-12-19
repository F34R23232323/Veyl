# Veyl

Veyl is a desktop browser built on Firefox technology. It combines workspaces, flexible browser chrome, a dedicated settings hub, and a customizable start page under Veyl's own visual identity.

This repository contains the Veyl interface, browser integrations, build tools, and packaging patches. Native Firefox Runtime artifacts are built separately. See [Veyl build status](VEYL.md) for what the current local preview includes and what remains necessary for a native release.

## Develop

Install [Deno 2](https://deno.com/) and run these commands from the repository root:

```sh
deno install
deno task feles-build dev
deno task test --near browser-features/pages-settings
deno task test:host
```

Use `deno task dev-tool --help` to inspect the local browser. Stop this checkout's development processes with `deno task dev-tool stop`.

## Find your way around

| Area | Location |
| --- | --- |
| Browser chrome and window features | `browser-features/chrome/` |
| Settings and Welcome pages | `browser-features/pages-settings/`, `browser-features/pages-welcome/` |
| Privileged modules and page registration | `browser-features/modules/` |
| Shared interface components | `libs/ui/` |
| Build and development tooling | `tools/` |
| Runtime packaging patches | `.github/patches/floorp-runtime/` |

The [development docs](docs/README.md) cover architecture, commands, testing, and feature areas. Read the [contribution guide](.github/CONTRIBUTING.md) before opening a change.

## Project and licenses

Veyl is maintained as its own browser project. Its code builds on work from Mozilla Firefox and Floorp. Their license notices and source attribution remain in this repository. See [LICENSE](LICENSE) and the notices in the relevant source files. Veyl's branding and product identity do not imply endorsement by either upstream project.
