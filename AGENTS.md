# Stillglass repository rules

- Keep the five sibling repositories independent. Do not turn the workspace root
  into a monorepo and do not vendor one sibling inside another.
- Keep the official source remote named `upstream`. Downstream publication may
  later use `origin`, but it must never replace `upstream`.
- Make one observable behavior change per commit. Keep branding, behavior,
  packaging and generated artifacts in separate commits.
- Treat accent colors as replaceable design tokens. No particular color is part
  of the Stillglass name or identity.
- Port extension behavior into GNOME Shell modules deliberately; do not copy an
  extension directory wholesale when a smaller native integration is possible.
- Do not modify the live desktop from build or test commands. Installation must
  be an explicit separate action with a backup and rollback path.
- After interface changes, run relevant tests and perform visual QA with
  `/home/cybervupsen/.local/bin/codex-screenshot` after its `--check` succeeds.
- Do not commit backups, screenshots from `/tmp`, credentials, local absolute
  home paths, generated package files or Codex diary data.
- Use `pnpm` for any future Node.js tooling and ask before adding a production
  dependency.

