# Changelog

[![SemVer 2.0.0][📌semver-img]][📌semver] [![Keep-A-Changelog 1.0.0][📗keep-changelog-img]][📗keep-changelog]

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog][📗keep-changelog],
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html),
and [yes][📌major-versions-not-sacred], platform and engine support are part of the [public API][📌semver-breaking].
Please file a bug if you notice a violation of semantic versioning.

[📌semver]: https://semver.org/spec/v2.0.0.html
[📌semver-img]: https://img.shields.io/badge/semver-2.0.0-FFDD67.svg?style=flat
[📌semver-breaking]: https://github.com/semver/semver/issues/716#issuecomment-869336139
[📌major-versions-not-sacred]: https://tom.preston-werner.com/2022/05/23/major-version-numbers-are-not-sacred.html
[📗keep-changelog]: https://keepachangelog.com/en/1.0.0/
[📗keep-changelog-img]: https://img.shields.io/badge/keep--a--changelog-1.0.0-FFDD67.svg?style=flat

## [Unreleased]

### Added

- `OAuth::Helper.parse_query` and `OAuth::Helper.form_unescape` (`@api private`): dependency-free replacements for `CGI.parse` and `CGI.unescape` (`+` decodes to a space, malformed `%` sequences are left intact) ([#424][424] by @Tonguechaude, [#425][425] by @pboling)

- kettle-jem-template-20261025-001 - Duel performance regression guards: the
  Perf workflow compares each pull request, each push to main, and, on a
  schedule, the last release, and `rake duel` compares local changes, with
  the benchmarks in `duel/`.

- kettle-jem-template-20261206-002 - New optional `templates.include` / `templates.exclude` config keys layer durable per-project deviations over the template profile's default entries; both are re-applied on every templating run. Typical use: monorepos that lint at the root can exclude member RuboCop configs (`exclude: [.rubocop, .rubocop.yml, .rubocop_rspec.yml]`) without the profile sync restoring them.

- kettle-jem-template-20261214-001 - Templating now adds new template defaults to `patterns` and `license_eye.dependency_licenses` in `.structuredmerge/kettle-jem.yml`, keeps project-added items, and drops only items the template itself removed (tracked under `config_defaults` in `.structuredmerge/kettle-jem.lock`). Empty `.github/FUNDING.yml` platform values (`open_collective`, `ko_fi`, `liberapay`, `buy_me_a_coffee`) are filled from configured funding values; existing values are never overwritten.

### Changed

- [kc] kettle-jem/template: updated 80 project files since the last release:
  - code and tests (2)
  - configuration (1)
  - dependencies (35)
  - documentation (3)
  - other (12)
  - workflows (27)

- kettle-jem-template-20261203-002 - Updated `CODE_OF_CONDUCT.md` and README
  badges from Contributor Covenant 2.1 to Contributor Covenant 3.0.
- kettle-jem-template-20261203-004 - Development Gemfiles now pass
  `relative_paths: true` to `nomono` (`>= 1.1.20`) so sibling `Gemfile.lock`
  PATH remotes stay relative and checkout-independent.
- kettle-jem-template-20261203-006 - Trimmed generated `AGENTS.md` to ~4k
  characters by removing duplicate sections, a hardcoded local path, and
  IDE-specific tool names.
- kettle-jem-template-20261203-007 - Split non-Linux CI lanes (macOS and
  Windows) out of `.github/workflows/current.yml` into `.github/workflows/platforms.yml`
  (with `fail-fast: false` and `Jitujoshi71/soft-fail`) so macOS runner starvation does not turn the Current MRI badge red.
- kettle-jem-template-20261204-001 - Documented the `autoload` library-loading
  convention and the `kettle-jem`-managed `version.rb` `require_relative` exception in `AGENTS.md`.
- kettle-jem-template-20261204-002 - Gated the `AGENTS.md` `autoload` loading
  guidance on Ruby `>= 3.2` (and single-threaded CLIs), recommending eager `require_relative` (`require` on `< 1.9.2`) for multi-threaded `< 3.2` or TruffleRuby libraries.

- kettle-jem-template-20261206-001 - The modular templating Gemfile now admits `tree_sitter_language_pack` 2.x
  (default requirements `"< 3", ">= 1.16.2"`, was `"~> 1.16", ">= 1.16.2"`), so bundles resolve the TSLP 2.0 alef-generated native binding; TSLP 2.0 requires Ruby >= 3.3, so older Rubies keep resolving 1.x.
- kettle-jem-template-20261207-001 - Documented the changelog and release policy in `AGENTS.md`: user-facing changes require an `## [Unreleased]` entry in `CHANGELOG.md` in the same PR (added via `bundle exec kettle-changelog --add-unreleased-entry`, the only approved method), purely internal changes need no entry, and no release should be proposed or cut when `## [Unreleased]` is empty.
- kettle-jem-template-20261210-003 - Gated `.github/workflows/platforms.yml` pull requests (macOS and Windows) on branch names (`platforms/*`, `macos/*`, `windows/*`, `feature/release*`) or `Release ` PR titles — matching JRuby and TruffleRuby workflows — and documented the branch conventions in `CONTRIBUTING.md`.

- kettle-jem-template-20261212-003 - Update the generated Discord notifier workflow to pin sarisia/actions-status-discord v1.17.0.

- kettle-jem-template-20261215-001 - Default CI platforms to Linux for projects without a platform selection; macOS and Windows can be enabled in kettle-jem configuration.

- kettle-jem-template-20261216-002 - Duel performance regression guards are now enabled by default for `full`-profile gems (opt out with `workflows.duel: false`), seeding a starter `duel/boot_duel.rb` (`duel_process` using `code:` for Duel 0.4.0+) when no `duel/**/*_duel.rb` benchmarks exist yet; existing projects with custom `duel_process` benchmarks should rename `ruby:` to `code:` for Duel 0.4.0.

### Deprecated

### Removed

- kettle-jem-template-20261203-005 - Removed retired Tidelift funding links
  and badges; `SECURITY.md` now directs vulnerability reports to GitHub Private
  Vulnerability Reporting.

### Fixed

- Ruby 4.0 compatibility: no longer calls `CGI.parse`, which Ruby 4.0 stopped shipping. Affects `OAuth::Consumer#token_request` and the curb, em-http, net_http, rest-client and typhoeus request proxies ([#424][424] by @Tonguechaude)

- ActionController request proxy now uses `OAuth::Helper.form_unescape` instead of `CGI.unescape`, so `lib/` has no remaining `CGI` usage; the CGI-independence spec now guards every `CGI.*` call, not just `CGI.parse` ([#425][425] by @pboling)

- kettle-jem-template-20261207-002 - Direct-sibling dependency blocks in generated `Gemfile`s indent the nomono bootstrap consistently with the enclosing `if` block; previously only its first line inherited indentation and the rest rendered flush-left, producing `Layout/IndentationConsistency` and `Layout/CommentIndentation` findings.

- kettle-jem-template-20261207-003 - Generated `gemfiles/modular/templating.gemfile` aligns the TSLP requirement branch with the project layout style (indented bodies, aligned `else`/`end`, no space inside hash braces).

- kettle-jem-template-20261207-004 - Generated `gemfiles/modular/style_local.gemfile` no longer ends its `local_gem_requirements` hash with a trailing comma (`Style/TrailingCommaInHashLiteral`).

- kettle-jem-template-20261207-005 - Generated `.simplecov` uses `SimpleCov::Configuration.method_defined?(:cover)`, satisfying RuboCop's `Style/ModuleMemberExistenceCheck`.

- kettle-jem-template-20261209-001 - Materialized every Ruby-series bucket and transitive modular gemfile referenced by static modular loaders (`gemfiles/modular/x_std_libs.gemfile`, `gemfiles/modular/rspec.gemfile`, `gemfiles/modular/runtime_heads.gemfile`, etc.), preventing Dependabot `dependency_file_not_found` errors on static `eval_gemfile` scans.

- kettle-jem-template-20261210-001 - Updated `.github/workflows/perf.yml` to pass HEAD's exact version-file Ruby (`steps.baseline.outputs.head_ruby`) to `setup-ruby-flash`, preventing Duel `c.ruby = :version_file` mismatches from floating minor caches or `mise.toml` task lines.

- kettle-jem-template-20261210-002 - Generated env-switched direct-sibling `eval_nomono_gems` wiring into `Appraisal.root.gemfile` (guarded by `!respond_to?(:generator_only)` so Appraisal2 skips it), allowing Bundler updates on `Appraisal.root.gemfile` to resolve unreleased sibling gems when `<FAMILY>_DEV` is set.

- kettle-jem-template-20261212-001 - License links in generated `LICENSE.md` and `README.md` percent-encode spaces in license file names (e.g. `Apache%20Software%20License%202.0.md`); raw spaces made the link target an invalid URI and crashed `rake yard` via `yard-relative_markdown_links`.

- kettle-jem-template-20261212-002 - The generated gemspec packages the RBS signature at `sig/<entrypoint_require>.rbs`, the path kettle-jem writes it to; gems whose name differs from their entrypoint (e.g. `ruby-openid` -> `openid`) no longer silently drop the signature from the package.

- kettle-jem-template-20261212-004 - Refresh the appraisal-root lockfile after templating changes direct sibling wiring so release tooling can find the locked nomono bootstrap gem.

- kettle-jem-template-20261212-005 - Generated `Appraisal.root.gemfile` now declares `gem "nomono"` outside the env-gated direct-sibling block (guarded by `!respond_to?(:generator_only)` and skipped below Ruby 3.2, nomono's own floor), so Bundler keeps nomono registry-locked in `Appraisal.root.gemfile.lock` across rewrites in every env while old-Ruby compatibility lanes can still bundle; previously the first plain-env `bundle` run dropped it and release bootstrap isolation failed with `Cannot isolate Gemfile bootstrap "nomono"`.

- kettle-jem-template-20261212-006 - Generated `Appraisal.root.gemfile` loads `gemfiles/modular/templating.gemfile` under plain Bundler (`bundle check`/`install`/`update`) when `K_JEM_TEMPLATING=true` or `STRUCTUREDMERGE_DEV` is set, not only inside `generator_only`, so unreleased StructuredMerge siblings resolve outside Appraisal generation.

- kettle-jem-template-20261213-001 - `.gitignore` no longer ignores the main `Gemfile.lock`: templating removes legacy `Gemfile.lock`, `/Gemfile.lock`, and `**/Gemfile.lock` rules, because the lockfile must be committed.

- kettle-jem-template-20261213-002 - Direct-sibling Gemfile wiring now covers sibling gems checked out in a directory with a different name (for example the `ruby-openid` gem in `ruby-openid2/`), passing nomono a `subdirs:` map, so the family `*_DEV` variable resolves them locally.

- kettle-jem-template-20261216-001 - `README.md` templating removes a stale duplicate `## 🦷 FLOSS Funding` section (with its dangling `OPENCOLLECTIVE-ORGANIZATIONS:END` marker and duplicate `[kettle-readme-backers]` reference) left by kettle-jem 8.0.0, and separates headings glued to a closing HTML tag so they are recognized.
- kettle-jem-template-20261217-001 - Copyright notices (`LICENSE.md` and related files) collapse author name aliases from kettle-jem's packaged defaults even when this project's `.structuredmerge/kettle-jem.yml` predates them, removing duplicate holder lines for the same person.

### Security

## [1.1.9] - 2026-11-07

- TAG: [v1.1.9][1.1.9t]
- COVERAGE: 88.05% -- 862/979 lines in 34 files
- BRANCH COVERAGE: 62.63% -- 176/281 branches in 34 files
- 41.57% documented

### Added

- `access_token_cross_origin_requests` consumer option (default `false`): `AccessToken#request` now refuses an absolute service URI whose origin differs from the configured `:site`, raising `OAuth::Error`, so the signed OAuth `Authorization` header is not sent to a different host. Same-origin absolute URIs and relative paths are unaffected. Set the option to `true` to restore cross-origin service calls. [CWE-918]

- kettle-jem-template-20260720-001 - READMEs can now display configured
  corporate sponsor logos.

- Spec coverage for `OAuth::Client::Helper`, the `query_string` OAuth signing scheme in
  `lib/oauth/client/net_http.rb`, and the `OAuth::Error`/`OAuth::Unauthorized`/`OAuth::Problem`
  classes — none previously had a dedicated spec file.
- kettle-jem-template-20260720-005 - README Support & Community links now
  include RubyForum.
- kettle-jem-template-20260726-001 - Projects now include YARD lint
  configuration and documentation dependencies so documentation issues fail
  before generated docs are refreshed.
- kettle-jem-template-20260727-001 - Spec harness documentation now lists the
  RSpec helpers provided by `kettle-test`.
- kettle-jem-template-20260729-005 - Gemspec metadata now publishes this
  project's RubyForum tag as `mailing_list_uri`, and support docs link to the
  tagged RubyForum community alongside Discord.

- kettle-jem-template-20260913-001 - Templating now also surfaces a review
  entry in `dependency_conflicts.resolve` when a direct development
  dependency doesn't support one or more of this project's declared
  `engines:` and has no template-managed modular home (e.g. `sqlite3` on
  `jruby`). Review each entry and pick a resolution per the project's own
  engine support needs.

### Changed

- [kc] kettle-jem/prepare: updated 22 project files:
  - configuration (2)
  - dependencies (20)

- [kc] kettle-jem/template: updated 51 project files:
  - code and tests (3)
  - dependencies (7)
  - documentation (2)
  - other (4)
  - workflows (35)

- Dependency floors raised to the latest releases, including auth-sanitizer >= 0.2.4 (Hash#inspect redaction in debug logging, GHSA-cmh8-5q25-68v6).

- kettle-jem-template-20260716-002 - Generated gemspec manifests now ship fewer
  repository-only files by default to reduce downstream distro packaging churn.

- kettle-jem-template-20260720-002 - Development Gemfiles now use the released
  `tree_sitter_language_pack` gem 1.13.3 or newer by default.
- kettle-jem-template-20260725-002 - Version specs now use `anonymous_loader` to
  cover `version.rb` without redefining constants, or are removed when version
  specs are not managed for the project.
- kettle-jem-template-20260728-001 - Generated Ruby workflows now use clearer
  setup-ruby-flash planning and can prepare appraisal-only jobs without
  installing the main Gemfile bundle.

- kettle-jem-template-20260801-001 - Generated README gem dashboard links now
  use ClickGems instead of BestGems.

- [kc] kettle-jem/prepare: updated 15 project files:
  - configuration (1)
  - dependencies (14)

- [kc] kettle-jem/template: updated 50 project files:
  - code and tests (1)
  - configuration (1)
  - dependencies (12)
  - documentation (1)
  - other (3)
  - workflows (32)

### Fixed

- Token inspection specs no longer treat hexadecimal object identifiers as leaked secrets.

- kettle-jem-template-20260720-003 - StructuredMerge Git diff driver config now
  uses the installed `smorg-rb` driver command.
- kettle-jem-template-20260725-001 - Release pull request branches beginning
  with `feature/release` now run JRuby and TruffleRuby workflows.
- kettle-jem-template-20260726-002 - Generated version files now document their
  version namespace and constants, reducing warning-only YARD lint output.
- kettle-jem-template-20260726-003 - Coverage upload steps now treat Coveralls,
  QLTY, and Codecov as optional, so provider outages do not fail CI when local
  coverage thresholds still pass.
- kettle-jem-template-20260728-002 - Generated RuboCop configs now ignore the
  same `gemfiles/vendor/bundle` tree as `.gitignore`, so vendored dependency
  installs are not reported as project lint debt.
- kettle-jem-template-20260728-003 - Generated dep-heads workflows now run
  TruffleRuby jobs with current RubyGems and Bundler, avoiding setup failures
  before the test suite starts.
- kettle-jem-template-20260728-004 - Generated dep-heads workflows now use the
  setup-ruby Bundler install path for direct appraisal Gemfiles, avoiding rv
  lockfile parser failures on Git and path dependencies.
- kettle-jem-template-20260728-005 - VersionGem bootstrap now creates the
  missing canonical version spec when a project only has shim namespace version
  specs.
- kettle-jem-template-20260729-001 - Generated JRuby 9.4 workflows now use the
  legacy manual bundle install path, avoiding setup-time Bundler full-index
  failures against `gem.coop`.
- kettle-jem-template-20260730-001 - Gemspec package file enumeration now runs
  relative to the gemspec directory, so release package contents stay correct
  even when the gemspec is loaded from another working directory.

- Remove duplicate loading of the version file from the public entrypoint.

- kettle-jem-template-20260801-002 - Generated RSpec helpers now normalize
  managed configuration block bindings structurally, preventing mixed block
  parameter names from producing invalid configuration after a merge.
- kettle-jem-template-20260801-003 - Generated project metadata and
  documentation now normalize configured underscore hostnames to valid
  hyphenated hostnames.
- kettle-jem-template-20260801-004 - Generated organization README logos now
  use GitHub's stable organization avatar endpoint instead of assuming a
  matching Galtzo-hosted asset exists.
- kettle-jem-template-20260802-001 - Devcontainer JSON files now merge as JSONC,
  preserving comments and trailing commas during template updates.

- Exclude optional OAuth adapters from the default coverage scope.

## [1.1.8] - 2026-07-15

- TAG: [v1.1.8][1.1.8t]
- COVERAGE: 69.47% -- 835/1202 lines in 42 files
- BRANCH COVERAGE: 47.75% -- 159/333 branches in 42 files
- 40.38% documented

### Changed

- Raised the `anonymous_loader` runtime dependency floor to `>= 0.1.1`.
- Raised the `auth-sanitizer` runtime dependency floor to `>= 0.2.2` and
  switched isolated sanitizer loading to the released `anonymous_loader` gem,
  including local workspace wiring for the new runtime dependency.
- Raised the `oauth-tty` runtime dependency floor to `>= 1.0.11`.

- Raised the `anonymous_loader` runtime dependency floor to `>= 0.1.2`.
- Retemplated generated project metadata, support documentation, CI workflows,
  binstubs, and development dependency floors with `kettle-jem` v7.0.0.

### Fixed

- Updated the auth-sanitizer subprocess isolation spec to load the standard
  test bootstrap, including Ruby 2.4 backports.
- Made the Ruby 2.4 appraisal's legacy `cgi` dependency explicit.

- Corrected RubyGems homepage metadata to point at the gem documentation site.
- Corrected persisted Open Collective and repository topology metadata used by
  future template runs.

- Package configured license files in gem release file lists.

- Updated the dep-heads workflow so current TruffleRuby uses the generated
  `gemfiles/dep_heads.gemfile` directly, avoiding Appraisal bootstrap failures
  with TruffleRuby's bundled RubyGems/Bundler and gem.coop.

### Added

- Added support for JRuby 10.1 and TruffleRuby 34.0.

## [1.1.7] - 2026-06-15

- TAG: [v1.1.7][1.1.7t]
- COVERAGE: 88.32% -- 839/950 lines in 33 files
- BRANCH COVERAGE: 58.67% -- 159/271 branches in 33 files
- 40.38% documented

### Changed

- Retemplated repository metadata, workflows, modular gemfiles, documentation
  scaffolding, `version_gem` >= 1.1.12, and templating-isolated local workspace
  Gemfile wiring with the current `kettle-jem` template.
- Raised the `auth-sanitizer` runtime dependency floor to `>= 0.2.1`, so OAuth
  consumers get hash and nested-attribute inspect redaction fixes plus
  downstream RBS duplicate-declaration fixes.
- Raised the `oauth-tty` runtime dependency floor to `>= 1.0.12`, removing
  the transitive external `cgi` runtime dependency for Ruby 2.4 consumers.

### Fixed

- Restored `docs/CNAME` so the generated documentation site keeps its custom domain.

- Pinned older Ruby appraisals to Rack 2.2 so `rack-test` remains compatible
  with the Ruby 2.4, Ruby 2.5, and JRuby 9.2 CI jobs.
- Derived an RSA public key from PEM private-key strings before signature
  verification, matching JRuby OpenSSL behavior while preserving RSA-SHA1
  verification semantics.

- Removed the external `cgi` runtime dependency because the only `cgi` gem
  releases installable on Ruby 2.4 call `String#delete_prefix`, which is
  unavailable on Ruby 2.4.
- Removed the external `erb` dependency from the Ruby 2.4 appraisal because
  Ruby 2.4 already provides ERB and the released `erb` gem depends on external
  `cgi`.
- Added a private-key-backed RSA-SHA1 verification fallback for JRuby OpenSSL
  versions that raise `OpenSSL::PKey::PKeyError` during public-key
  verification.

## [1.1.6] - 2026-06-07

- TAG: [v1.1.6][1.1.6t]
- COVERAGE: 89.05% -- 838/941 lines in 33 files
- BRANCH COVERAGE: 60.46% -- 159/263 branches in 33 files
- 40.38% documented

### Changed

- Retemplated project workflows, appraisals, and development tooling with the
  current `kettle-jem` template.
- Documented current `OAuth::Consumer` configuration options, including token
  request redirect safety settings, and corrected the OAuth 1.0a usage example.
- Raised the runtime dependency floor for `auth-sanitizer` to `>= 0.2.1`.
- Raised the runtime dependency floor for `snaky_hash` to `>= 2.0.5`.

### Security

- Hardened OAuth token endpoint redirect handling after the GHSA-pp92-crg2-gfv9
  review: token redirects are now bounded, resolved explicitly, and rejected
  when they cross origins unless explicitly enabled.

## [1.1.5] - 2026-05-20

- TAG: [v1.1.5][1.1.5t]
- COVERAGE: 84.79% -- 864/1019 lines in 37 files
- BRANCH COVERAGE: 54.91% -- 151/275 branches in 37 files
- 40.86% documented

### Changed

- auth-sanitizer v0.1.3

### Fixed

- Load `auth-sanitizer` through an internal isolated loader so requiring `oauth` does not add top-level `Auth` or `AuthSanitizer` constants that may collide with downstream applications.

## [1.1.4] - 2026-05-16

- TAG: [v1.1.4][1.1.4t]
- COVERAGE: 84.64% -- 854/1009 lines in 36 files
- BRANCH COVERAGE: 54.91% -- 151/275 branches in 36 files
- 40.78% documented

### Added

- Add `auth-sanitizer` integration for inspect-time secret redaction in core OAuth objects.
- Traditional OAuth::VERSION constant

### Changed

- Redact sensitive values from `#inspect` in `OAuth::Consumer`, `OAuth::Token`, and `OAuth::Signature::Base`.

## [1.1.3] - 2025-11-06

- TAG: [v1.1.3][1.1.3t]
- COVERAGE: 81.70% -- 817/1000 lines in 36 files
- BRANCH COVERAGE: 50.54% -- 140/277 branches in 36 files
- 40.71% documented

### Added

- base64 dependency, fixes Ruby 3.4 and 3.5 HEAD compatibility

### Fixed

- Fix ActionController request proxy NoMethodError when building signatures
  - define `wrap_values` on `OAuth::RequestProxy::Base`
  - remove duplicate from `ActionDispatchRequest`
  - add specs

## [1.1.2] - 2025-09-21

- TAG: [v1.1.2][1.1.2t]
- COVERAGE: 81.78% -- 817/999 lines in 36 files
- BRANCH COVERAGE: 50.54% -- 140/277 branches in 36 files
- 40.71% documented

### Added

- Corrected SHA-256 & SHA-512 checksums for release 1.1.1

## [1.1.1] - 2025-09-21

- TAG: [v1.1.1][1.1.1t]
- COVERAGE: 81.70% -- 817/1000 lines in 36 files
- BRANCH COVERAGE: 50.54% -- 140/277 branches in 36 files
- 40.71% documented

### Added

- kettle-dev v1.1.18
- Internal escape & unescape methods
  - Stop relying on URI / CGI for escaping and unescaping
  - They are both unstable across supported versions of Ruby (including 3.5 HEAD)
- Tests against Rails-specific code are now run in CI
- Documented OAuth 1.0, 1.0a differences

### Changed

- converted minitest => rspec

### Removed

- dependency on em-http-request
  - now lazy Loaded so it can be optional, since some systems fail to install it, and it doesn't seem maintained

## [1.1.0] 2022-08-29

- TAG: [v1.1.0][1.1.0t]

### Changed

- `OAuth::CLI` has been extracted to a new gem, `oauth-tty`, hosted on [Gitlab](https://gitlab.com/ruby-oauth/oauth-tty)
  - The public API of `oauth-tty` is backwards compatible (meaning `OAuth::CLI`)
  - The change within the `oauth` gem is backwards compatible as `oauth-tty` has been added as a dependency
  - Minor version bump is cautionary, as many lines of code have changed.
- `OAuth::Comsumer#options` hash is now handled by `snaky_hash`, which was extracted from `oauth2`
  - symbolized keys, dot-access and snake-case are now normalized

## [1.0.1] 2022-08-29

- TAG: [v1.0.1][1.0.1t]

### Changed

- `OAuth::Comsumer#options` hash is now handled by `snaky_hash`, which was extracted from `oauth2`
  - symbolized keys, dot-access and snake-case are now normalized

## [1.0.0] 2022-08-23

- TAG: [v1.0.0][1.0.0t]

### Changed

- Dropped support for Ruby < 2.7
- Dropped support for Rails < 6

### Added

- New EOL Policy
  - Non-commercial support for the oldest version of Ruby (which itself is going EOL) will be dropped each year in April

## [0.6.2] 2022-08-29

- TAG: [v0.6.2][0.6.2t]

### Changed

- `OAuth::Comsumer#options` hash is now handled by `snaky_hash`, which was extracted from `oauth2`
  - symbolized keys, dot-access and snake-case are now normalized

## [0.6.1] 2022-08-23

- TAG: [v0.6.1][0.6.1t]

### Changed

- Fixed documentation in SECURITY.md
- Change references to master => main

### Added

- Post install note about v0.6.x EOL approaching in April, 2024

## [0.6.0] 2022-08-23

- TAG: [v0.6.0][0.6.0t]

### Added

- New option `body_hash_enabled` which defaults to true to maintain backward compatibility with prior releases. Setting to `false` disables generation of a `oauth_body_hash` component as part of the signature computation.
- Improved documentation of support policy via Tidelift
- Stop testing against active_support v2

### Changed

- Utilize version_gem extracted from oauth2 gem for VERSION
  - Added new `OAuth::Version` namespace
  - VERSION constant now at `OAuth::Version::VERSION`

### Removed

- Ruby 2.0, 2.1, 2.2, and 2.3 are no longer valid install targets

## [0.5.14] 2022-08-29

- TAG: [v0.5.14][0.5.14t]

The "hopeful last 0.5.x" Release

### Fixed

- More typos fixed

## [0.5.13] 2022-08-23

- TAG: [v0.5.13][0.5.13t]

The "I think I caught 'em all!" Release

### Fixed

- Typo oauth2 => oauth as gem name in one more place.

## [0.5.12] 2022-08-23

- TAG: [v0.5.12][0.5.12t]

The "Typoes are just the worst!" Release

### Fixed

- Typo oauth2 => oauth as gem name in a couple places.

## [0.5.11] 2022-08-23

- TAG: [v0.5.11][0.5.11t]

The "Is this the last release with a silly name?" Release

### Added

- Post install note about v0.5.x EOL approaching in April, 2023

### Changed

- Improved documentation
- Switched branch references from master to main
- CI builds are now all green!

## [0.5.10] 2022-05-04

- TAG: [v0.5.10][0.5.10t]

The "Can it be the end of the line for 0.5.x?" Release

### Added

- Major updates to Documentation
- More CI Hardening
- Align CI builds with official Ruby Compatibility Matrix
- Project tooling in preparation for final release of 0.5.x series
  - diffend

## [0.5.9] 2022-05-03

- TAG: [v0.5.9][0.5.9t]

### Added

- Documentation related to Ruby compatibility
- Updated CHANGELOG.md formatting
- Corrected CHANGELOG.md typos
- Hardened the CI build for the next few years(?!)
- Require MFA to push new version to Rubygems
- Replace Hash Rocket syntax with JSON-style symbols where possible
- Project tooling in preparation for final release of 0.5.x series
  - rubocop-ruby2_0
  - overcommit

## [0.5.8] 2021-11-10

- TAG: [v0.5.8][0.5.8t]

### Added

- Added more documentation files to packaged gem, e.g. SECURITY.md, CODE_OF_CONDUCT.md

### Fixed

- Removed reference to RUBY_VERSION from gemspec, as it depends on rake release, which is problematic on some ruby engines. (by @pboling)

## [0.5.7] 2021-11-02

- TAG: [v0.5.7][0.5.7t]

### Added

- Setup Rubocop (#205, #208 by @pboling)
- Added CODE_OF_CONDUCT.md (#217, #218 by @pboling)
- Added FUNDING.yml (#217, #218 by @pboling)
- Added Client Certificate Options: :ssl_client_cert and :ssl_client_key (#136, #220 by @pboling)
- Handle a nested array of hashes in OAuth::Helper.normalize (#80, #221 by @pboling)

### Changed

- Switch from TravisCI to Github Actions (#202, #207, #176 by @pboling)
- Upgrade webmock to v3.14.0 (#196 by @pboling)
- Upgrade em-http-request to v1.1.7 (#173 by @pboling)
- Upgrade mocha to v1.13.0 (#193 by @pboling)
- HISTORY renamed to CHANGELOG.md, and follows Keep a Changelog (#214, #215 by @pboling)
- CHANGELOG, LICENSE, and README now ship with packaged gem (#214, #215 by @pboling)
- README.rdoc renamed to README.md (#217, #218 by @pboling)
- Require plaintext signature method by default (#135 by @confiks & @pboling)

### Fixed

- Fixed Infinite Redirect in v0.5.5, v0.5.6 (#186, #210 by @pboling)
- Fixed NoMethodError on missing leading slash in path (#194, #211 by @pboling)
- Fixed NoMethodError on nil request object (#165, #212 by @pboling)
- Fixed Unsafe String Comparison (#156, #209 by @pboling and @drosseau)
- Fixed typos in Gemspec (#204, #203, #208 by @pboling)
- Copyright Notice in LICENSE - added correct years (#217, #218 by @pboling)
- Fixed request proxy Class constant reference scopes - was missing `::` in many places (#225, #226 by @pboling)

### Removed

- Remove direct development dependency on nokogiri (#299 by @pboling)

## [0.5.6] 2021-04-02

- TAG: [v0.5.6][0.5.6t]

### Added

- Add metadata to Gemspec file
- Add support for PUT requests with Action Controller (#181)

### Changed

- Change default timeout to be the same as Net::HTTP default, 60 seconds instead of 30 seconds.

## [0.5.5] 2020-01-19

- TAG: [v0.5.5][0.5.5t]

### Added

- Add :allow_empty_params option (#155)

### Changed

- Allow redirect to different host but same path
- Various cleanups

### Fixed

- Fixes ssl-noverify
- Fixed README example (#158, #159, by @pboling)

## [0.5.4] 2017-12-08

- TAG: [v0.5.4][0.5.4t]

### Changed

- Various cleanups (charliesome)

### Fixed

- Fixes UnknownRequestType on Rails 5.1 for ActionDispatch::Request (xprazak2)

## [0.5.3] 2017-05-24

- TAG: [v0.5.3][0.5.3t]

### Fixed

- Fix #145 - broken CLI required loading active_support (James Pinto)

### Changed

- Removing legacy scripts (James Pinto)

## [0.5.2] 2017-05-17

- TAG: [v0.5.2][0.5.2t]

### Added

- Adding a development dependency that had not been mentioned (James Pinto)
- Adding CodeClimate (James Pinto)
- Adding support to Ruby 2.4 and head (James Pinto)

### Changed

- Use assert_nil so as to silence a Minitest 6 deprecation warning (James Pinto)
- Stop bundling tests files in the gem (Michal Papis)
- Minor cleanup on tests (James Pinto)
- TravisCI no longer needs libcurl-dev (James Pinto)
- Nokogiri 1.7 does not accept Ruby 2.0 (James Pinto)
- Upgrading to CodeClimate 1.0 (James Pinto)
- Locking gemspec to Rails 4 so as to allow our next version for Rails 5 (James Pinto)
- moving development dependency to gemspec (James Pinto)
- Silencing 'Net::HTTPResponse#header is obsolete' (James Pinto)
- Silencing some test warnings (James Pinto)
- Silencing 'loading in progress, circular require considered harmful' (James Pinto)
- Silence 'URI.escape obsolete' (James Pinto)
- Refactored CLI (James Pinto)
- Moving test files into test/units/ (James Pinto)
- Reimplementing #82 - Debug Output Option (James Pinto)

### Fixed

- Fix #113 adding paths when a full URL has been specified (James Pinto)
- Bug Fix, webmock 2.0 has introduced a new bug (James Pinto)
- Making a test/support dir (James Pinto)
- Fix #177 - Adjusting to webmock latest recommended implementation for minitest (James Pinto)

## [0.5.1] 2016-02-29

- TAG: [v0.5.1][0.5.1t]

### Added

- Add license info to the gemspec (Robert Reiz)

### Fixed

- Proper handling for empty query string in RequestToken#build_authorize_url (midchildan,
  Harald Sitter)
- Replace calls to String#blank? with its implementation (Sergio Gil Pérez de la Manga)

### Changed

- Loosen some development dependencies. Add libcurl-dev to travis
- Fixes to travis config. Switch to rubygems for installation and loading

### Removed

- Remove obsolete comment (Arthur Nogueira Neves)
- Remove jeweler from gemspec

## [0.5.0] 2016-02-20

- TAG: [v0.5.0][0.5.0t]

### Added

- Add support for HTTP PATCH method (Richard Huang)
- Allow reading private key from a string (Khaja Minhajuddin)
- Add rest-client proxy (Khem Veasna)
- Add byebug. (Kevin Hughes)
- Allow reading certificate file path from environment variable. Add CentOS cert file path (Danil Vlasov)

### Changed

- Replace jeweler with real spec and bundler tasks
- Extract version to separate file
- Use OpenSSL for all digest and hashing. Remove signature methods not defined by OAuth spec. (Kevin Hughes)
- Change token requests to exclude `oauth_body_hash`. Update doc links in comments. (John Remmen)

### Fixed

- Fix ability to pass in an authorize url with a query string (Roger Smith)
- Fix bug in signature verification (r-stu31)
- Use standard key name (`oauth_token_secret`) in Token#to_query (Craig Walker)
- Fix error in CLI when using `query` without supplying a method (grafikchaos)
- Compatibility fix for Typhoeus >= 0.5.0 (Chad Feller)
- Rails 3+ / ActiveSupport::SafeBuffer patch (Clif Reeder)
- Handle `nil` token gracefully for RequestToken#authorize_url (Brian John)
- Fix typhoeus compatibility (Vladimir Mikhailov)
- Fix oauth cli option parser on Ruby 2.2 (Felix Bünemann)
- Update gemspec for security fixes. Convert to Minitest. Add .travis.yml. (Kevin Hughes)
- Fix some warnings (amatsuda)
- Various fixes/updates to README (Evan Arnold, Jonathan Camenisch, Brian John, Ankur Sethi)

## [0.4.7] 2012-09-03

- TAG: [v0.4.7][0.4.7t]

### Added

- Set a configurable timeout for all requests (Rick Olson)

### Fixed

- Fix merging paths if the path is not empty
- Fix nested hash params in Consumer#request (Ernie Miller)

## [0.4.6] 2012-04-21

- TAG: [v0.4.6][0.4.6t]

### Changed

- Make use the path component of the :site parameter (Jonathon M. Abbott)

### Fixed

- Fixed nested attributes in #normalize (Shaliko Usubov)
- Fixed post body's being dropped in 1.9 (Steven Hammond)
- Fixed PUT request handling (Anton Panasenko)

## [0.4.5] 2011-06-25

- TAG: [v0.4.5][0.4.5t]

### Added

- Add explicit require for rsa/sha1 (Juris Galang)
- Add gemtest support (Adrian Feldman)

### Changed

- Use webmock to mock all http-requests in tests (Adrian Feldman)
- Mention Typhoeus require in the README (Kim Ahlström)
- Use Net::HTTPGenericRequest (Jakub Kuźma)

### Fixed

- Fix POST Requests with Typhoeus proxy (niedhui)
- Fix incorrect hardcoded port (Ian Taylor)

## [0.4.4] 2010-10-31

- TAG: [v0.4.4][0.4.4t]

### Added

- Added support for Rails 3 in client/action_controller_request (Pelle)

### Fixed

- Fix LoadError rescue in tests: return can't be used in this context (Hans de Graaff)
- HTTP headers should be strings. (seancribbs)
- ensure consumer uri gets set back to original config even if an error occurs (Brian Finney)
- Yahoo uses & to split records in OAuth headers (Brian Finney)

## [0.4.3] 2010-09-01

- TAG: [v0.4.3][0.4.3t]

### Fixed

- Fix for em-http proxy (ichverstehe)

## [0.4.2] 2010-08-13

- TAG: [v0.4.2][0.4.2t]

### Added

- Added Bundler (rc) Gemfile for easier dev/testing

### Fixed

- Fixed compatibility with Ruby 1.9.2 (ecavazos)
- Fixed the em-http request proxy (Joshua Hull)
- Fix for oauth proxy string manipulation (Jakub Suder)

## [0.4.1] 2010-06-16

- TAG: [v0.4.1][0.4.1t]

### Added

- Added support for using OAuth with proxies (Marsh Gardiner)

### Fixed

- Rails 3 Compatibility fixes (Pelle Braendgaard)
- Fixed load errors on tests for missing (non-required) libraries

## [0.4.0] 2010-04-22

- TAG: [v0.4.0][0.4.0t]

### Added

- Added computation of oauth_body_hash as per OAuth Request Body Hash 1.0 Draft 4 (Michael Reinsch)
- Added the optional `oauth_session_handle` parameter for the Yahoo implementation (Will Bailey)
- Added optional block to OAuth::Consumer.get\_\*\_token (Neill Pearman)
- Exclude `oauth_callback` with :exclude_callback (Neill Pearman)
- Support for Ruby 1.9 (Aaron Quint, Corey Donahoe, et al)
- Support for Typhoeus (Bill Kocik)
- Support for em-http (EventMachine) (Darcy Laycock)
- Support for curb (André Luis Leal Cardoso Junior)
- New website (Aaron Quint)

### Changed

- Better marshalling implementation (Yoan Blanc)
- Replaced hoe with Jeweler (Aaron Quint)

### Fixed

- Strip extraneous spaces and line breaks from access_token responses (observed in the wild with Yahoo!'s OAuth+OpenID hybrid) (Eric Hartmann)
- Stop double-escaping PLAINTEXT signatures (Jimmy Zimmerman)
- OAuth::Client::Helper won't override the specified `oauth_version` (Philip Kromer)
- Fixed an encoding / multibyte issue (成田 一生)

## [0.3.6] 2009-09-14

- TAG: [v0.3.6][0.3.6t]

### Added

- Added -B CLI option to use the :body authentication scheme (Seth)
- Support POST and PUT with raw bodies (Yu-Shan Fung et al)
- Added :ca_file consumer option to allow consumer specific certificate override. (Pelle)

### Changed

- Test clean-up (Xavier Shay, Hannes Tydén)

### Fixed

- Respect `--method` in `authorize` CLI command (Seth)

## [0.3.5] 2009-06-03

- TAG: [v0.3.5][0.3.5t]

### Added

- `query` CLI command to access protected resources (Seth)
- Added -H, -Q CLI options for specifying the authentication scheme (Seth)
- Added -O CLI option for specifying a file containing options (Seth)
- Support streamable body contents for large request bodies (Seth Cousins)
- Support for OAuth 1.0a (Seth)
- Added proxy support to OAuth::Consumer (Marshall Huss)
- Added --scope CLI option for Google's 'scope' parameter (Seth)

## [0.3.4] 2009-05-06

- TAG: [v0.3.4][0.3.4t]

### Changed

- OAuth::Client::Helper uses OAuth::Version::VERSION (chadisfaction)

### Fixed

- Fix OAuth::RequestProxy::ActionControllerRequest's handling of params (Tristan Groléat)

## [0.3.3] 2009-05-04

- TAG: [v0.3.3][0.3.3t]

### Added

- Support for arguments in OAuth::Consumer#get_access_token (Matt Sanford)
- Add gem version to user-agent header (Matt Sanford)

### Changed

- Improved error handling for invalid Authorization headers (Matt Sanford)
- Handle input from aggressive form encoding libraries (Matt Wood)

### Fixed

- Corrected OAuth XMPP namespace (Seth)
- Fixed signatures for non-ASCII under $KCODE other than 'u' (Matt Sanford)
- Fixed edge cases in ActionControllerRequestProxy where params were being incorrectly signed (Marcos Wright Kuhns)

## [0.3.2] 2009-03-23

- TAG: [v0.3.2][0.3.2t]

### Added

- Support applications using the MethodOverride Rack middleware (László Bácsi)
- `authorize` command for `oauth` CLI (Seth)
- Initial support for Problem Reporting extension (Seth)
- Verify SSL certificates if CA certificates are available (Seth)
- Added help to the 'oauth' CLI (Seth)

### Fixed

- 2xx statuses should be treated as success (Anders Conbere)
- Fixed ActionController parameter escaping behavior (Thiago Arrais, László Bácsi, Brett Gibson, et al)
- Fixed signature calculation when both options and a block were provided to OAuth::Signature::Base#initialize (Seth)
- Fixed a problem when attempting to normalize MockRequest URIs (Seth)

## [0.3.1] 2009-01-26

- TAG: [v0.3.1][0.3.1t]

### Fixed

- Fixed a problem with relative and absolute token request paths. (Michael Wood)

## [0.3.0] 2009-01-25

- TAG: [v0.3.0][0.3.0t]

### Added

- Support ActionController::Request from Edge Rails (László Bácsi)
- Added #normalized_parameters to OAuth::RequestProxy::Base (Pelle)
- Command-line app for generating signatures. (Seth)

### Changed

- OAuth::Signature.sign and friends now yield the RequestProxy instead of the token when the passed block's arity is 1. (Seth)
- Improved test-cases and compatibility for encoding issues. (Pelle)

### Fixed

- Correctly handle multi-valued parameters (Seth)
- Token requests are made to the configured URL rather than generating a potentially incorrect one. (Kellan Elliott-McCrea)

## 0.2.7 2008-09-10

The lets fix the last release release

### Fixed

- Fixed plain text signatures (Andrew Arrow)
- Fixed RSA requests using OAuthTokens. (Philip Lipu Tsai)

## 0.2.6 2008-09-09

The lets RSA release

### Added

- Improved support for Ruby 1.8.7 (Bill Kocik)
- Added support for 'private_key_file' option for RSA signatures (Chris Mear)

### Changed

- Improved RSA testing
- Omit token when signing with RSA

### Fixed

- Fixed RSA verification to support RSA providers now using Ruby and RSA
- Fixed several edge cases where params were being incorrectly signed (Scott Hill)
- Fixed RSA signing (choonkeat)

## 0.2.2 2008-02-22

Lets actually support SSL release

### Fixed

- Use HTTPS when required.

## 0.2 2008-1-19

All together now release

### Changed

- This is a big release, where we have merged the efforts of various parties into one common library.
  This means there are definitely some API changes you should be aware of. They should be minimal
  but please have a look at the unit tests.

## 0.1.2 2007-12-1

### Fixed

- Fixed checks for missing OAuth params to improve performance
- Includes Pat's fix for getting the realm out.

## 0.1.1 2007-11-26

### Added

- First release as a GEM
- Moved all non-Rails functionality from the Rails plugin:
  http://code.google.com/p/oauth-plugin/

[424]: https://github.com/ruby-oauth/oauth/pull/424
[425]: https://github.com/ruby-oauth/oauth/pull/425
[Unreleased]: https://github.com/ruby-oauth/oauth/compare/v1.1.9...HEAD
[1.1.9]: https://github.com/ruby-oauth/oauth/compare/v1.1.8...v1.1.9
[1.1.9t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.9
[1.1.8]: https://github.com/ruby-oauth/oauth/compare/v1.1.7...v1.1.8
[1.1.8t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.8
[1.1.7]: https://github.com/ruby-oauth/oauth/compare/v1.1.6...v1.1.7
[1.1.7t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.7
[1.1.6]: https://github.com/ruby-oauth/oauth/compare/v1.1.5...v1.1.6
[1.1.6t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.6
[1.1.5]: https://github.com/ruby-oauth/oauth/compare/v1.1.4...v1.1.5
[1.1.5t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.5
[1.1.4]: https://github.com/ruby-oauth/oauth/compare/v1.1.3...v1.1.4
[1.1.4t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.4
[1.1.3]: https://github.com/ruby-oauth/oauth/compare/v1.1.2...v1.1.3
[1.1.3t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.3
[1.1.2]: https://github.com/ruby-oauth/oauth/compare/v1.1.1...v1.1.2
[1.1.2t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.2
[1.1.1]: https://github.com/ruby-oauth/oauth/compare/v1.1.0...v1.1.1
[1.1.1t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.1
[1.1.0]: https://gitlab.com/ruby-oauth/oauth/-/compare/v1.0.1...v1.1.0
[1.1.0t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.1.0
[1.0.1]: https://gitlab.com/ruby-oauth/oauth/-/compare/v1.0.0...v1.0.1
[1.0.1t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.0.1
[1.0.0]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.6.2...v1.0.0
[1.0.0t]: https://github.com/ruby-oauth/oauth/releases/tag/v1.0.0
[0.6.2]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.6.1...v0.6.2
[0.6.2t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.6.2
[0.6.1]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.6.0...v0.6.1
[0.6.1t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.6.1
[0.6.0]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.14...v0.6.0
[0.6.0t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.6.0
[0.5.14]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.13...v0.5.14
[0.5.14t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.14
[0.5.13]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.12...v0.5.13
[0.5.13t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.13
[0.5.12]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.11...v0.5.12
[0.5.12t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.12
[0.5.11]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.10...v0.5.11
[0.5.11t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.11
[0.5.10t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.10
[0.5.9]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.8...v0.5.9
[0.5.9t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.9
[0.5.8]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.7...v0.5.8
[0.5.8t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.8
[0.5.7]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.6...v0.5.7
[0.5.7t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.7
[0.5.6]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.5...v0.5.6
[0.5.6t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.6
[0.5.5]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.4...v0.5.5
[0.5.5t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.5
[0.5.4]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.3...v0.5.4
[0.5.4t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.4
[0.5.3]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.2...v0.5.3
[0.5.3t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.3
[0.5.2]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.1...v0.5.2
[0.5.2t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.2
[0.5.1]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.5.0...v0.5.1
[0.5.1t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.1
[0.5.0]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.7...v0.5.0
[0.5.0t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.5.0
[0.4.7]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.6...v0.4.7
[0.4.7t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.7
[0.4.6]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.5...v0.4.6
[0.4.6t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.6
[0.4.5]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.4...v0.4.5
[0.4.5t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.5
[0.4.4]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.3...v0.4.4
[0.4.4t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.4
[0.4.3]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.2...v0.4.3
[0.4.3t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.3
[0.4.2]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.1...v0.4.2
[0.4.2t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.2
[0.4.1]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.4.0...v0.4.1
[0.4.1t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.1
[0.4.0]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.3.6...v0.4.0
[0.4.0t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.4.0
[0.3.6]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.3.5...v0.3.6
[0.3.6t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.6
[0.3.5]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.3.4...v0.3.5
[0.3.5t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.5
[0.3.4]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.3.3...v0.3.4
[0.3.4t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.4
[0.3.3]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.3.2...v0.3.3
[0.3.3t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.3
[0.3.2]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.3.1...v0.3.2
[0.3.2t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.2
[0.3.1]: https://gitlab.com/ruby-oauth/oauth/-/compare/v0.3.0...v0.3.1
[0.3.1t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.1
[0.3.0]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.0
[0.3.0t]: https://github.com/ruby-oauth/oauth/releases/tag/v0.3.0
