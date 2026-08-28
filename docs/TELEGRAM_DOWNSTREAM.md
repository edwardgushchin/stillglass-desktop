# Telegram Desktop downstream

The maintained source checkout is the sibling repository
`../stillglass-telegram-desktop`. It deliberately remains independent from the
Stillglass integration repository.

## Current patch stack

- Upstream: `https://github.com/telegramdesktop/tdesktop.git`
- Tested base: `v7.0.9` (`a1e89e1f64f08cb058caf1c61ff43f319f98a6ec`)
- Downstream branch: `stillglass/7.0.9`
- Source commit: `892708a170e2a8e3c5567fa753ae8c0b9cd5bb75`
- Package patch: `packaging/arch/telegram/0001-linux-mini-app-remove-shadow-gutter.patch`

`tests/test-telegram-patch.sh` regenerates the two-file diff from the pinned
source commit and requires it to match the packaged patch byte for byte.

## Updating to a new Telegram release

1. Fetch the new tag from `upstream` without changing that remote.
2. Create `stillglass/<version>` from the release tag.
3. Cherry-pick or adapt the single Mini App frame commit.
4. Build Telegram and verify resize handles, alpha and no-alpha WebView modes.
5. Regenerate the package patch from the tested commit, update both locks and
   the Arch recipe in one integration commit.
6. Run `make check`, build the package, install it explicitly with a rollback
   package available, and perform visual QA.

## Future upstream pull request

No fork remote or pull request has been created yet.

1. Create the GitHub fork and add it as `origin`; keep the official repository
   named `upstream` and never push to it.
2. Fetch `upstream/dev` and create a dedicated PR branch from that tip.
3. Port the behavior change without Stillglass branding or packaging metadata.
4. Confirm whether the fix should be Linux-specific or shared across platforms;
   preserve invisible resize hit targets independently from visual shadow
   padding.
5. Run the relevant upstream build/tests and attach before/after geometry plus
   rendered evidence for alpha and no-alpha window modes.
6. Push only the PR branch to `origin` and open the pull request. Keep the
   downstream package patch until the fix ships in a Telegram release.
