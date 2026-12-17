# Changelog

All notable changes to the `ak-kit` plugin are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the plugin uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html). See
[Versioning](README.md#versioning) for what counts as a major, minor or patch change.

## [Unreleased]

## [1.1.0] - 2026-12-17

### Added
- The plugin now has a version in `plugin.json`. Installed copies update only when it changes.
- This changelog.
- A version check in the pre-commit hook and in CI: a change to a skill or to `plugin.json` needs a higher version and a matching changelog entry.
- A release job that tags each new version on `main` as `ak-kit--v<version>` and publishes a GitHub release with its changelog notes.

### Changed
- `linkedin-post`: reworked as a skeptical, credibility-first editor. Picks a structure per post type, treats confidentiality as protecting proprietary detail and flagging anything unclear, sorts review findings into MUST, SHOULD and OPTIONAL with a stop-and-publish rule, and makes carousels, PDFs, drafts and Todoist tasks only when asked. (#7)

## [1.0.0] - 2026-12-07

First release as an installable plugin, before the kit carried version numbers. It matches commit `66ca4a3` and has no tag.

### Added
- The `ak-kit` plugin and its marketplace in this repo, with six skills: `pending-work-sweep`, `todo-keeper`, `prompt-optimizer`, `linkedin-post`, `wiki-capture` and `wiki-maintain`. (#4)

### Changed
- `wiki-capture` and `wiki-maintain` read the wiki path from a `Wiki:` line in the user's instructions. (#5)

[Unreleased]: https://github.com/arunendapally/ak-claude-kit/compare/ak-kit--v1.1.0...HEAD
[1.1.0]: https://github.com/arunendapally/ak-claude-kit/compare/66ca4a3...ak-kit--v1.1.0
[1.0.0]: https://github.com/arunendapally/ak-claude-kit/tree/66ca4a3
