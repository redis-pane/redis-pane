# Changelog

All notable changes to `redis-pane` are listed here, newest first. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). From 1.0.0 the project follows
[Semantic Versioning](https://semver.org/). The public interface it covers is the command-line
flags, the config file format (`~/.config/redis-pane/config.json`) and the keybindings. Any of
them changes incompatibly only in a new major version. The screen layout, wording and colours are
not part of it.

## [Unreleased]

### Added

- A Nix flake: `nix run github:redis-pane/redis-pane` runs it, and its package or overlay installs
  it from a NixOS or Home Manager configuration. It builds from source on Linux (x86_64 and arm64)
  and Apple Silicon macOS.

## [1.1.2] - 2026-11-15

1.1.1 was tagged but never published: its release build failed on a retired macOS runner. 1.1.2
ships the same change.

### Changed

- Ages in the Viewer header (`changed … ago`, `read … ago`, `deleted … ago`) and the Dashboard's
  `updated … ago` read in at most two units, largest first: `20h 34m ago` rather than
  `1234m ago` ([#151](https://github.com/redis-pane/redis-pane/issues/151)).

## [1.1.0] - 2026-11-02

### Added

- A JSON value is coloured: object keys, strings, numbers, `true`/`false`/`null` and punctuation
  each have their own colour in every built-in theme (bold keys and dim punctuation in
  monochrome), and a line longer than the pane now wraps under its value instead of being cut off
  with `…`. Five new theme tokens, `json.key`, `json.string`, `json.number`, `json.literal` and
  `json.punct`, let a custom theme choose the colours; a theme that sets none inherits its base's
  ([#144](https://github.com/redis-pane/redis-pane/issues/144)).
- `scripts/fixtures.py` writes four `json:sample:*` keys (a nested order, a large document, truncated
  and invalid JSON) for checking the JSON viewer; `--no-json-samples` leaves them out.
- A "What's next" page in the user guide, listing the open issues that shape the next release, and
  a link to the story behind the project from the README, the landing page and the introduction.

### Changed

- The README and every page of the user guide say that `redis-pane` is independent of Redis Ltd and
  carry the Redis trademark attribution, as the Redis trademark policy asks of open-source projects.
- Windows is marked experimental in the README and the user guide, until
  [#138](https://github.com/redis-pane/redis-pane/issues/138) is fixed. The repository also gains
  `CONTRIBUTING.md`, a code of conduct, a security policy and a pull request template.
- The install commands in the README and the user guide fetch the latest release
  (`/releases/latest/download/…`), so they no longer name a version. To install a specific
  version, the installation page says how.

## [1.0.0] - 2026-10-22

This release ends the beta. It changes no behaviour from `0.1.0-beta.8`; it records that the 1.0 gate
is met and updates the documentation to match.

### Changed

- Version `1.0.0`. Packaging is shipped and verified (static musl Linux builds, a Homebrew tap, the
  shell and PowerShell installers), and nothing is open at Severity 1 or 2.
- The docs no longer call the builds a beta. The binaries are still unsigned, and the first-run
  workaround is unchanged.
- The limits page names the two missing pieces of the Streams view: expandable entry fields and a
  consumer-group panel.
- `TESTING.md` is removed. How to report a problem is now in the README.

## [0.1.0-beta.8] - 2026-10-22

### Added

- A Homebrew tap: `brew install redis-pane/tap/redis-pane` on macOS and on Linux with Homebrew.
  The release workflow publishes the formula to `redis-pane/homebrew-tap`, prereleases included.

### Changed

- The gnu Linux archive (`x86_64-unknown-linux-gnu`) is no longer published. Linux ships static musl
  builds only, for x86_64 and arm64, and the shell installer and Homebrew both install them.

## [0.1.0-beta.7] - 2026-10-22

### Added

- Static Linux builds for x86_64 and arm64 (`x86_64-unknown-linux-musl` and
  `aarch64-unknown-linux-musl`). They have no glibc dependency, so they run on Amazon Linux 2, RHEL
  and Rocky 8, Debian 11 and Alpine, where the gnu build fails with `GLIBC_2.34 not found`. The
  shell installer uses the gnu build only on glibc 2.34 or newer, and the musl build otherwise.
  The musl builds use `mimalloc`, which brings their 1M-key interaction times level with gnu.
- `o` in the key list moves the cursor back to the Open key. If a filter hides it, `o` clears the
  filter and says so; if a collapsed group hides it, `o` unfolds the groups above it. With no key
  open it says `no key is open`. `?` lists it as `go to open key` while a key is open.
- `←` (or `h`) in the value pane now takes you back to the key list, the way `→` takes you in. It
  does what `Esc` does there: focus returns to the key list and the value cursor turns off, with
  the key staying open. It works at every width, including the single-pane layout below 70
  columns, and `?` lists it as `back to keys`.

### Fixed

- With the value pane focused and the value cursor off, `←` collapsed or climbed the tree group
  under the key list's cursor behind your back, so the open key stopped matching the selected one.
  It now leaves the value pane and does not touch the key list.

## [0.1.0-beta.6] - 2026-10-21

### Fixed

- `--db` now applies when the target is a URL (`--url`, `REDIS_URL` or a Profile's `url`). It
  replaces the URL's own database in what is dialled, and the title bar, `--print-target` and
  `--probe` show that database. Before, the connection used the URL's database while the title bar
  showed `--db`, and a URL that named one displayed as `/2/3`. The order is `--db`, then the
  Profile's `db`, then the URL's, then 0. A Cluster accepts only database 0, and a
  `redis-cluster://` URL with any other is refused at startup with exit code `3` (#106).
- With Read-only Mode on, the title bar no longer cuts the target to `…90/0` at about 100 columns.
  When the bar is too narrow it now drops the liveness readout before it shortens the target, and
  keeps the READ-ONLY badge and a dropped-link warning (`✕ disconnected`) longest (#107).
- In tree view, `s` now says why it does nothing. Pressing it shows
  `tree view is sorted by name · t for flat view`, the hint bar no longer offers `s`, and `?`
  shows it dimmed as `sorted by name in tree view`. Before, the key was advertised and silently did
  nothing (#108).
- At 80 columns, the `?` help overlay's line of global keys no longer cuts off `quit` and `help`.
  It wraps onto a second line instead (#111).

## [0.1.0-beta.5] - 2026-10-20

### Changed

- A Profile named on the command line that the config file doesn't define, by `--profile` or as a
  bare name, is now an error that names it and lists the available Profiles. It exits with code
  `3`. Before, it silently fell back to `127.0.0.1:6379`.
- The help overlay lists `Enter` (open into the value), `←`/`h` (collapse or parent), `⌃←`/`⌃→`
  (resize the panes) and `⌃Y` (redo, in the editor), and shows `⌃C` beside `q`. `Enter` is spelled
  `⏎` everywhere.
- `redis-pane --help` describes `--host` and `--port`, explains how the target is chosen, and no
  longer cites an internal document under `--db`.
- The keybindings reference no longer says you can override bindings. Keys can't be rebound.
- Bulk delete on an `unknown` Environment now asks you to type the count of keys, as it already
  did on `prod`.

### Added

- A user guide as a website at <https://redis-pane.github.io/redis-pane>, built from `site/`
  (Fumadocs on Next.js), with a landing page and thirteen recorded demos, from browsing and live updates to
  editing, safety and the server views.
- The project now lives at `redis-pane/redis-pane`. The installer URLs, the release downloads and
  the docs links point there; the old `vinodsantharam/redis-pane` URLs redirect.
- The `>:_` icon and the `redis:pane` wordmark.
- Issue forms and community files for the repository.
- Keybinding and command-line references generated from the code, so they cannot drift from the
  program.
- A comparison table in the README, and this changelog.
- `docs/RELEASING.md`, the release checklist.
- `TESTING.md` replaces `ALPHA.md` as the "what to try in this beta" page.

## [0.1.0-beta.4] - 2026-10-08

### Added

- Rename a key (`R`), duplicate it with `COPY` (`D`), and rename a Hash field or a Set or Sorted set
  member in place. Nothing overwrites an existing name.
- Mark keys with `Space` and delete the marked set in bulk. On `prod` you type the count to confirm.

## [0.1.0-beta.3] - 2026-10-07

### Changed

- Filtering, sorting and folding a very large list no longer freeze the screen. The old list stays
  usable under a `rebuilding N%` readout while the new one is built in slices between frames.
- A tree toggle or sort change at a million keys reaches the new list in about a tenth of a second,
  and filters and folds are faster.
- Performance is now measured at a million keys in real `SCAN` order, not an idealised order.

## [0.1.0-beta.2] - 2026-10-07

### Added

- Redis Cluster support. The key list covers every primary, an open key stays live on whichever
  node owns it, and edits go to the owner.
- Cluster-aware Dashboard (with a node table), Slowlog and Monitor merged across nodes, and
  sharded Pub/Sub.

### Changed

- A Cluster target is no longer refused at startup.

## [0.1.0-beta.1] - 2026-10-04

### Added

- Themes: dark, light, high-contrast and your own.
- An ASCII fallback for terminals without Unicode.
- Session restore: your pane split, filter, sort and selected key return when you relaunch against
  the same server.
- Million-key browsing: the scan, filter, tree and metadata paths stay responsive at 1,000,000 keys.

### Fixed

- The value cursor is cleared whenever the value pane loses focus.

## [0.1.0-alpha] - 2026-09-03 to 2026-10-01

Eighteen alpha releases (`0.1.0-alpha.1` to `0.1.0-alpha.18`) built the first usable version:

- Connection resolution from flags, Profiles, environment variables and defaults, with the target
  and its source always shown in the title bar, secrets kept out of the config file, and TLS.
- A streaming, virtualized key list using `SCAN`, with tree and flat views, filtering and sorting.
- Viewers for every Redis type, with live updates for the open key pushed by the server.
- In-place editing of every core type, TTL changes and key deletion, each previewed as the exact
  command, with Environments and Read-only Mode.
- Monitor, Pub/Sub, Slowlog and Dashboard views.
- Clipboard copy, including OSC 52 over SSH, and prebuilt binaries for macOS, Linux and Windows.

[Unreleased]: https://github.com/redis-pane/redis-pane/compare/v1.1.2...HEAD
[1.1.2]: https://github.com/redis-pane/redis-pane/compare/v1.1.0...v1.1.2
[1.1.0]: https://github.com/redis-pane/redis-pane/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.8...v1.0.0
[0.1.0-beta.8]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.7...v0.1.0-beta.8
[0.1.0-beta.7]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.6...v0.1.0-beta.7
[0.1.0-beta.6]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.5...v0.1.0-beta.6
[0.1.0-beta.5]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.4...v0.1.0-beta.5
[0.1.0-beta.4]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.3...v0.1.0-beta.4
[0.1.0-beta.3]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.2...v0.1.0-beta.3
[0.1.0-beta.2]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-beta.1...v0.1.0-beta.2
[0.1.0-beta.1]: https://github.com/redis-pane/redis-pane/compare/v0.1.0-alpha.18...v0.1.0-beta.1
[0.1.0-alpha]: https://github.com/redis-pane/redis-pane/releases/tag/v0.1.0-alpha.18
