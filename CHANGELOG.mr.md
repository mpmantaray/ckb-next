# Changelog of this fork

Changes compared to [upstream ckb-next](https://github.com/ckb-next/ckb-next). The upstream history is in [CHANGELOG.md](CHANGELOG.md).

The version (`VERSION.mr`) is the upstream version the fork is based on, followed by the number of the fork's own release: `0.6.2.1` is the first release based on 0.6.2.

## [Unreleased]

## [0.6.2.1] - 2026-12-30

Based on upstream master (e22eaf2f).

### Added
- `scripts/build_deb.sh` builds a Debian package for the running release and places it in `release/linux`.
- The package replaces an earlier installation from source in `/usr/local`. User settings and custom animations are kept.
- The fork has its own version number and changelog.

### Changed
- The package stops and disables the daemon when it is removed, and only enables the service on new installations.

### Fixed
- Modifier keys no longer get stuck after using a macro. If a mode had several macros saved by an older version, their definitions were sent to the daemon merged together, so the last key of a macro (e.g. Ctrl) was never released and the other buttons appeared to work only sometimes, even after changing modes.
- Wired NXP mice (e.g. the Scimitar RGB Elite) are activated again more reliably after the system resumes from sleep.
- `ckb-next --version` and `ckb-next --help` work without a display, and as root.
