# Stillglass architecture

## Layering

Stillglass separates upstream source, visual tokens, desktop behavior and
deployment so that updating one layer does not require rebuilding the history of
every other component.

1. `stillglass-shell` starts from an official GNOME Shell tag. Extension
   behaviors become focused native modules or small source changes.
2. `stillglass-nautilus` starts from an official Nautilus tag. Appearance that
   can remain in GTK belongs in the theme; application code is changed only when
   CSS or Shell integration cannot express the behavior safely.
3. `stillglass-gtk-theme` owns GTK surfaces, typography, radii, transitions and
   replaceable palette tokens.
4. `stillglass-icon-theme` owns the inherited icon tree and Stillglass-specific
   assets. Semantic and branded colors stay intact unless explicitly redesigned.
5. `stillglass-desktop` pins compatible revisions, builds packages, installs to
   staging, records backups, validates state and provides rollback.

Mutter is not forked at this baseline. The current compositor blur provider is
packaged separately, and a Mutter downstream will be introduced only if a small,
reviewable compositor patch is demonstrably required.

## Upstream update model

- Official remotes are always named `upstream`.
- Version branches are based on immutable upstream tags or pinned commits.
- Stillglass changes remain a short linear series of atomic commits.
- Updating starts with a new branch from the next upstream tag, followed by
  rebasing or cherry-picking the Stillglass series one commit at a time.
- Generated theme or package output is never used as the source of truth.

## Deployment boundary

Repository preparation, building and live installation are separate phases.
Builds first target a staging directory. A live install requires an explicit
backup, a tested rollback path, relevant automated checks and visual QA of the
actual GNOME session.

`scripts/stage.sh` creates one isolated root per installable component under
`dist/stage`. Each root carries a deterministic manifest with the component and
its locked Git revision. `scripts/verify-stage.sh` checks the expected binaries,
theme metadata, icon caches, SVGs and symlinks before any deployment code may
consume those roots.

The Arch recipes consume only those verified roots. Shell and Nautilus packages
declare versioned `provides` and explicit conflicts with their upstream package
names; Nautilus keeps its extension ABI in a separate package. Theme and icon
packages have unique names and can coexist with the current WhiteSur files.
