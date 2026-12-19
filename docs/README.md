# Veyl development documentation

Start with the [architecture overview](development/architecture-overview.mdx), then use the [command reference](development/reference/command-reference.mdx) and [CI and testing reference](development/reference/ci-test-reference.mdx) while developing.

## Browser areas

- [Browser feature catalog](development/features/browser-features/overview.mdx)
- [Browser chrome](../browser-features/chrome/README.md)
- [Settings and Welcome components](../libs/ui/README.md)
- [Context menu customization](context-menu-customization.md)
- [Workspace and tab sync](development/workspace-sync/ADR-001-workspace-tab-sync.md)
- [Container support](development/workspace-container-sync/README.md)

## Native integration

- [macOS web app shim](macos-web-app-shim.md)
- [Native click contract](development/native-click-contract.md)
- [Firefox product test cohort](development/firefox-product-cohort.md)
- [Runtime patches](../.github/patches/floorp-runtime/common/README.md)

The [docs pipeline](../.github/workflows/docs_pipeline.yml) collects source inventory and validates generated MDX references. Existing technical documents may retain upstream names where they describe compatibility or historical implementation details.
