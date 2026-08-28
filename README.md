# Stillglass

Stillglass is a downstream GNOME desktop family focused on one coherent,
calm, matte-glass surface across Shell, Files, menus, notifications, the dock,
the GTK theme and icons.

The name is intentionally independent of a particular accent color, wallpaper
or light/dark palette. Those are replaceable design tokens.

## Workspace

The repositories are siblings under `/home/cybervupsen/Projects/stillglass`:

| Repository | Responsibility |
| --- | --- |
| `stillglass-shell` | GNOME Shell downstream and native integrations |
| `stillglass-nautilus` | GNOME Files downstream, only where application code is required |
| `stillglass-gtk-theme` | GTK 3/4 and libadwaita-facing visual layer |
| `stillglass-icon-theme` | Stillglass icon family derived from WhiteSur |
| `stillglass-telegram-desktop` | Telegram Desktop downstream source and upstream-ready patch stack |
| `stillglass-desktop` | Versions, integration, packaging, tests, install and rollback |

Each component keeps its own Git history and atomic patch stack. This repository
coordinates them without hiding upstream ancestry.

## Current baseline

- GNOME Shell `50.4`
- Nautilus `50.2.2`
- WhiteSur GTK commit `624045178d42eebe77652ba0411b09c70d29546d`
- WhiteSur icons commit `0d8407c70512fa46b055b586f7c9c19457d0d757`
- Mutter remains upstream; `gnome-rounded-blur` is used as the current blur
  provider until a compositor patch is proven necessary.

Run `make check` to validate the local repository topology, pinned revisions and
the staging contract. Run `make stage` to build all four installable components
into `dist/stage` without writing to the live system, and `make stage-check` to
validate an existing staging tree. `make package` wraps that verified output in
five locally tracked pacman packages under `dist/packages/arch`; it still does
not install anything. Run `make status` for a compact view of the six
worktrees.
See `docs/MIGRATION_STATUS.md` for the distinction between ported behavior and
customizations that are still supplied by installed extensions.
See `docs/DEPLOYMENT.md` for the guarded install, logout-time acceptance and
package-backed rollback workflow.

The Telegram Mini App shell is an application-owned surface rather than GTK
window decoration. Run `make telegram-package` to build the separately pinned
`telegram-desktop` recipe with the Stillglass shadow-gutter patch. This target
does not install the result and intentionally stays outside the normal five
desktop component packages.
The source commit lives in the sibling `stillglass-telegram-desktop` repository;
`make check` verifies that its diff is byte-for-byte identical to the packaged
patch. See `docs/TELEGRAM_DOWNSTREAM.md` for the update and upstream PR workflow.
