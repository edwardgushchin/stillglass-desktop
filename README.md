<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/stillglass-logo-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/stillglass-logo.svg">
    <img src="assets/stillglass-logo.svg" alt="Stillglass" width="560">
  </picture>
</p>

<h3 align="center">A coherent GNOME desktop assembled from current upstream components.</h3>

<p align="center">Stillglass aligns Shell, Files, GTK surfaces and icons into one deliberate experience without turning familiar applications into permanent forks.</p>

<p align="center">
  <a href="https://github.com/edwardgushchin/stillglass-desktop/actions/workflows/workspace-contracts.yml">
    <img alt="Workspace contracts" src="https://github.com/edwardgushchin/stillglass-desktop/actions/workflows/workspace-contracts.yml/badge.svg?branch=main">
  </a>
  <a href="LICENSE">
    <img alt="GPL-3.0-or-later license" src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue?style=flat-square">
  </a>
  <img alt="GNOME 50.4 baseline" src="https://img.shields.io/badge/GNOME%20baseline-50.4-4A86CF?style=flat-square">
  <img alt="Arch Linux x86-64 packaging target" src="https://img.shields.io/badge/packaging-Arch%20Linux%20x86--64-1793D1?style=flat-square">
  <img alt="GitHub contributors" src="https://img.shields.io/github/contributors/edwardgushchin/stillglass-desktop?style=flat-square">
  <img alt="GitHub last commit" src="https://img.shields.io/github/last-commit/edwardgushchin/stillglass-desktop?style=flat-square">
</p>

<p align="center">
  <a href="#-about">About</a> ·
  <a href="#-screenshots">Screenshots</a> ·
  <a href="#-philosophy">Philosophy</a> ·
  <a href="#-the-experience">Experience</a> ·
  <a href="#-components">Components</a> ·
  <a href="#-project-status">Status</a> ·
  <a href="#-build-and-validation">Build</a> ·
  <a href="#-documentation">Documentation</a> ·
  <a href="#-contributing-and-support">Contributing</a> ·
  <a href="#-license-and-upstream">License</a>
</p>

<p align="center"><a href="README.ru.md">Русская версия</a></p>

## 📸 Screenshots

These are direct captures of the isolated 1280×800 Stillglass F5 scene, not mockups. No parent-desktop windows or user data are present. Together they cover every repository-owned visual layer: GNOME Shell surfaces, the native dock, overview and app grid, Files, GTK styling, the icon family and shared context-menu language. The `stillglass-desktop` integrator has no separate UI. The Firewatch wallpaper is supplied only as an authorized F5 backdrop and is not distributed by Stillglass.

<p align="center">
  <img src="assets/screenshots/desktop-and-dock.png" alt="Stillglass desktop with the unified top panel and native dock" width="100%">
  <br>
  <sub>Unified desktop surface, top panel and native dock</sub>
</p>

<table>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshots/calendar-and-notifications.png" alt="Stillglass calendar and notification surface" width="100%">
      <br>
      <sub>Calendar and notifications</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshots/overview-and-dock.png" alt="Stillglass overview with the native dock" width="100%">
      <br>
      <sub>Overview and native dock</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshots/application-grid.png" alt="Stillglass application grid and icon family" width="100%">
      <br>
      <sub>Application grid and icon family</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshots/files-and-icons.png" alt="Stillglass Files window with orange folder icons" width="100%">
      <br>
      <sub>Files, GTK surfaces and folder palette</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="assets/screenshots/file-context-menu.png" alt="Stillglass file context menu in Files" width="100%">
      <br>
      <sub>Files context menu</sub>
    </td>
    <td width="50%" align="center">
      <img src="assets/screenshots/desktop-context-menu.png" alt="Stillglass desktop context menu over the Firewatch wallpaper" width="100%">
      <br>
      <sub>Matching Shell desktop menu</sub>
    </td>
  </tr>
</table>

## 🚀 About

Stillglass is a downstream GNOME desktop family that makes a selected set of independent Linux components behave and look like one system. It coordinates GNOME Shell, Files, the GTK 3/4 visual layer, libadwaita-facing surfaces and an icon family around a shared interaction and visual contract.

The project is not a Linux distribution and is not a collection of loosely configured extensions. The behavior that defines the accepted desktop is owned by focused source changes, design tokens, integration tests, reproducible staging, native packages and a guarded rollback path.

## 🧭 Philosophy

The independence of Linux desktop components is both the ecosystem's strength and its weakness. Because each component can evolve and be replaced without requiring the rest of the desktop to be replaced with it, users are free to assemble the system that suits them. But those same boundaries make it difficult to create a coherent experience across the whole system: behavior, visual language and interaction patterns are designed by separate projects on separate schedules.

Stillglass is an attempt to reconcile those qualities for a deliberately chosen set of components. It aligns UX and UI across Shell, Files, menus, notifications, the dock, GTK applications and icons so that they behave and look like parts of one desktop rather than a collection of unrelated products.

This is not an effort to create permanent, independently evolving forks of GNOME Shell, Nautilus or their peers. Stillglass keeps its changes as focused downstream patch layers and rebases them onto the latest compatible upstream releases. Users retain the familiar applications and improvements of current upstream versions while gaining a coherent, deliberately integrated UX and UI.

## ✨ The experience

The current Stillglass profile brings together:

- one calm matte-glass surface language for the panel, menus, notifications, calendar, Quick Settings, dock and selected application surfaces;
- consistent typography, spacing, corner geometry and interaction timing across GNOME Shell and Files;
- a native, monitor-aware dock with overview and app-grid integration;
- source-owned status indicators, weather placement and focused-application presentation instead of a runtime dependency on the original extensions;
- coordinated GTK and icon layers whose accent and folder palettes remain replaceable design tokens;
- isolated staging, package verification, explicit live installation and package-backed rollback.

Stillglass intentionally changes only the components needed to express this contract. Mutter remains upstream in the current baseline, and application behavior that does not belong to the desktop integration stays with its upstream project.

## 🧩 Components

The project keeps five repositories independent, with preserved upstream history and reviewable downstream patch stacks:

| Repository | Current upstream baseline | Responsibility |
| --- | --- | --- |
| [`stillglass-shell`](https://github.com/edwardgushchin/stillglass-shell) | GNOME Shell `50.4` | Shell surfaces, native desktop integrations, dock and interaction behavior |
| [`stillglass-nautilus`](https://github.com/edwardgushchin/stillglass-nautilus) | Nautilus `50.2.2` | Files changes that cannot be expressed safely in GTK or Shell |
| [`stillglass-gtk-theme`](https://github.com/edwardgushchin/stillglass-gtk-theme) | WhiteSur GTK pinned upstream | GTK 3/4 surfaces, libadwaita-facing styling and visual tokens |
| [`stillglass-icon-theme`](https://github.com/edwardgushchin/stillglass-icon-theme) | WhiteSur icons pinned upstream | Stillglass icon family, semantic assets and replaceable palette variants |
| `stillglass-desktop` | Locked compatible revisions | Workspace contracts, staging, packaging, installation and rollback |

`config/components.lock` is the source of truth for the exact compatible revisions. The [architecture guide](docs/ARCHITECTURE.md) explains how upstream source, design tokens, behavior and deployment remain separate layers.

## 🚧 Project status

Stillglass is under active development and does not yet have a stable end-user release. The repository currently represents a source-first, tested desktop profile rather than a general-purpose installer for every Linux distribution.

| Area | Current status |
| --- | --- |
| Validated desktop baseline | GNOME Shell `50.4`, Nautilus `50.2.2`, GNOME Wayland |
| Packaging target | Arch Linux family, `x86_64` |
| Compositor | Upstream Mutter with `gnome-rounded-blur` as the current blur provider |
| Delivery model | Five local pacman packages built from a verified staging tree |
| Promotion gate | Complete nested VS Code F5 session, visual QA and error-free logs |
| Live deployment | Explicit opt-in with a pre-install snapshot and package-backed rollback |

The [migration matrix](docs/MIGRATION_STATUS.md) distinguishes behavior already owned by Stillglass source from work that remains outside the accepted profile. A successful build or package is not presented as visual acceptance.

## 🛠 Build and validation

The current build workflow targets an Arch Linux-family development host. Clone the repositories as siblings so the integration scripts can validate their upstream ancestry and locked revisions:

```bash
mkdir stillglass-workspace
cd stillglass-workspace

git clone https://github.com/edwardgushchin/stillglass-desktop.git
git clone --branch stillglass/50.4 https://github.com/edwardgushchin/stillglass-shell.git
git clone --branch stillglass/50.2.2 https://github.com/edwardgushchin/stillglass-nautilus.git
git clone --branch stillglass/main https://github.com/edwardgushchin/stillglass-gtk-theme.git
git clone --branch stillglass/main https://github.com/edwardgushchin/stillglass-icon-theme.git

git -C stillglass-shell remote add upstream https://gitlab.gnome.org/GNOME/gnome-shell.git
git -C stillglass-nautilus remote add upstream https://gitlab.gnome.org/GNOME/nautilus.git
git -C stillglass-gtk-theme remote add upstream https://github.com/vinceliuice/WhiteSur-gtk-theme.git
git -C stillglass-icon-theme remote add upstream https://github.com/vinceliuice/WhiteSur-icon-theme.git

cd stillglass-desktop
make status
./tests/test-layout.sh
./tests/test-lock.sh
./tests/test-deployment-contract.sh
```

These checks reproduce the portable workspace contracts used by public CI. The complete maintainer gate also requires the Arch packaging toolchain and the nested F5 promotion harness.

Build every installable component into an isolated staging tree, then verify it:

```bash
make stage
make stage-check
```

Create and verify the Arch packages without installing them:

```bash
make package
make package-check
```

None of these commands modifies the live desktop. Live installation is a separate, explicit operation with host prerequisites, a private snapshot and a normal logout/login boundary. Read the complete [deployment and rollback guide](docs/DEPLOYMENT.md) before considering it.

## 📚 Documentation

| Document | Purpose |
| --- | --- |
| [Architecture](docs/ARCHITECTURE.md) | Layer ownership, upstream update model and deployment boundary |
| [Migration status](docs/MIGRATION_STATUS.md) | Confirmed source-owned behavior and remaining scope |
| [Patch stacks](docs/PATCH_STACK.md) | Intended atomic downstream change series |
| [Deployment](docs/DEPLOYMENT.md) | Staging, installation, acceptance and rollback safety contract |
| [Contributing](CONTRIBUTING.md) | Repository layout, development workflow and acceptance requirements |
| [Support](SUPPORT.md) | Where to ask questions and how to submit an actionable report |
| [Security](SECURITY.md) | Private vulnerability reporting and project scope |

## 🤝 Contributing and support

Bug reports, design proposals and focused contributions are welcome. Start with the [support guide](SUPPORT.md), search existing [issues](https://github.com/edwardgushchin/stillglass-desktop/issues) and [discussions](https://github.com/edwardgushchin/stillglass-desktop/discussions), then use the template that matches the request.

Before opening a pull request, read [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md). A UI change is not complete until its owning specification, automated checks, nested F5 visual acceptance and full clean logs agree. Suspected vulnerabilities must be reported privately under the [security policy](SECURITY.md).

## 💻 Contributors

<a href="https://github.com/edwardgushchin/stillglass-desktop/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=edwardgushchin/stillglass-desktop" alt="Stillglass contributors">
</a>

## 📃 License and upstream

The integration code and documentation in this repository are available under the [GNU GPL v3 or later](LICENSE). Each component repository retains its own upstream license, copyright notices and attribution. GNOME, GNOME Shell and Nautilus are trademarks or projects of their respective owners; Stillglass is an independent downstream project and is not endorsed by the GNOME Foundation.
