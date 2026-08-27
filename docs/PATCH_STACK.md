# Planned atomic patch stacks

This file is the intended commit order. Actual migration state is tracked in
`MIGRATION_STATUS.md` and pinned by `config/components.lock`.

## GNOME Shell

1. Introduce Stillglass design tokens and Shell SCSS entry points.
2. Add the shared matte-glass popup surface.
3. Apply the surface to notifications, calendar and Quick Settings.
4. Add consistent 180 ms hover/focus/active transitions.
5. Integrate quiet screenshot behavior.
6. Integrate the dock and its monitor-aware visibility rules.
7. Add blur lifecycle and full-frame damage handling.
8. Add Flourish-style icon motion.
9. Integrate AppIndicator assets and behavior.
10. Integrate weather placement and assets.
11. Reimplement focused application naming without copying unlicensed code.
12. Add layout defaults and settings migration.

## Nautilus

1. Establish build and packaging baseline from `50.2.2`.
2. Add application code only for behavior that cannot live in GTK or Shell.
3. Keep first-frame blur synchronization as a Shell-side patch unless Nautilus
   provides a cleaner upstreamable signal.

## GTK theme

1. Rename installable outputs and metadata to Stillglass.
2. Introduce palette-independent surface and accent tokens.
3. Port the accepted matte-glass popover and Nautilus sidebar rules.
4. Port consistent 180 ms interaction transitions.
5. Add deterministic build and staging tests.

## Icon theme

1. Rename generated theme metadata and install targets to Stillglass.
2. Port the accepted VK Messenger, eXpress and Codex Desktop icons.
3. Port the minimal inherited folder override without copying unrelated icons.
4. Add symlink, SVG/XML and icon-cache validation.

## Desktop integration

1. Pin upstream revisions and component compatibility.
2. Add staged builds and Arch package recipes.
3. Add install, status, backup and rollback flows.
4. Add integration tests and GNOME visual-QA scenarios.
