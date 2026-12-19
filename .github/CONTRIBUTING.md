# Contributing to Veyl

Thanks for helping improve Veyl. Open an issue in this repository for a reproducible bug or a focused feature proposal. Include the affected browser version, operating system, steps, expected behavior, and relevant logs or screenshots. Search existing issues first.

## Set up and check a change

Use Deno 2 from the repository root:

```sh
deno install
deno task feles-build dev
deno task test --near path/to/changed/feature
deno task test:host
```

See [development documentation](../docs/README.md) for architecture and the full command reference. Keep privileged modules in `browser-features/modules`, window features in `browser-features/chrome`, and page UIs in their `browser-features/pages-*` package. Use explicit TypeScript types and place shared feature types in `types.ts`.

For a pull request, explain the user-visible change, how you tested it, and any Runtime or packaging work it requires. Add a screenshot for interface changes. Keep Runtime changes as patches under `.github/patches/floorp-runtime/`; validate them against the pinned source commit in `floorp-runtime.lock.json`.

## Strings and attribution

Update the source strings and their locale resources together. Preserve translation keys and preference names when changing only visible wording. Check both the settings and Welcome pages for product names.

New source files should carry the applicable MPL 2.0 notice. Preserve Mozilla and Floorp copyright, license, and attribution notices in derived code. Product-facing Veyl text should describe Veyl accurately and link to this repository rather than upstream support channels.
