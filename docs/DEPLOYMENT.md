# Stillglass deployment

## Safety boundary

Building, packaging, installing and accepting the desktop are four separate
steps. `make package` performs only the first two. A live deployment begins only
with `scripts/install-live.sh --apply` and never restarts the running Shell.

Before the first package transaction, the installer creates a private snapshot
under `${XDG_STATE_HOME:-~/.local/state}/stillglass/snapshots`. It copies the
exact cached official `gnome-shell`, `nautilus` and `libnautilus-extension`
packages and records the relevant GNOME settings. Dconf dumps are diagnostic
evidence; rollback restores only settings that the installer owns, so unrelated
changes made after installation are not overwritten.

The installer also patches the existing guarded screenshot helper after making
a private backup. Native quiet mode is accepted only when the session-bus owner
of `org.gnome.Shell` is running from the current `/usr/bin/gnome-shell` and a
valid Stillglass package revision marker exists. An old process whose executable
was replaced on disk remains rejected until logout/login.

## Install

1. Run `make package` and require all staging and package checks to pass.
2. Run `scripts/install-live.sh --apply`.
3. Log out and back in. Do not restart GNOME Shell in place on Wayland.
4. Run `scripts/live-status.sh`.
5. Exercise notifications, calendar, Quick Settings, menus, dock hover and
   autohide, tray actions, overview transitions and Nautilus first-frame startup.
6. Run the guarded screenshot helper and inspect the actual session before
   declaring the deployment accepted.

The installer filters only the UUIDs in `config/ported-extensions.list` from
the enabled extension list. It leaves extension files and all non-ported UUIDs
untouched, which keeps rollback small and reviewable.

## Rollback

Run `scripts/rollback-live.sh --apply`. It defaults to the snapshot associated
with the active deployment; an explicit snapshot path may be supplied as the
second argument. The script reinstalls the three cached official packages,
removes the two uniquely named Stillglass data packages, restores captured
settings and then requires a normal logout/login cycle.
