# Changelog

## 26.12.01-alpha.6

- id and members go by the organization's documents in `policies/`, in place of rules of their own. A new site is opened with `FG_SETUP_KEY`; one that has accounts needs none ([#32](https://github.com/fairgarden/core/pull/32))
- A change to id, members or procedure builds the monolith again, where the build cache could give back an old one ([#32](https://github.com/fairgarden/core/pull/32))
- `@fairgarden/policy` 0.1.0-alpha.5 → 0.1.0-alpha.6 ([release notes](https://github.com/fairgarden/policy/releases/tag/v0.1.0-alpha.6))
- `@fairgarden/distribution` 0.1.0-alpha.14 → 0.1.0-alpha.15 ([release notes](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.15))
- `@fairgarden/procedure` 0.1.0-alpha.4 → 0.1.0-alpha.5 ([release notes](https://github.com/fairgarden/procedure/releases/tag/v0.1.0-alpha.5))
- `@fairgarden/id` 0.1.0-alpha.4 → 0.1.0-alpha.5 ([release notes](https://github.com/fairgarden/id/releases/tag/v0.1.0-alpha.5))
- `@fairgarden/members` 0.1.0-alpha.4 → 0.1.0-alpha.5 ([release notes](https://github.com/fairgarden/members/releases/tag/v0.1.0-alpha.5))
- `@fairgarden/certification` 0.1.0-alpha.2 → 0.1.0-alpha.3 ([release notes](https://github.com/fairgarden/certification/releases/tag/v0.1.0-alpha.3))

## 26.12.01-alpha.5

- In a fork, *Upgrade (do not squash)* waits on an upgrade until `pnpm dist upgrade --merge` merges it, where it failed and left a red check on main. It goes by the commits a pull request brings of this repository's, not by its branch's name ([#30](https://github.com/fairgarden/core/pull/30))
- `@fairgarden/distribution` 0.1.0-alpha.13 → 0.1.0-alpha.14 ([release notes](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.14))

## 26.12.01-alpha.4

- The services decide by the policy minified, which is smaller to load. Each shows anyone the part of it that it goes by, at its own `/policy`, wherever that is kept, and no longer the whole of it: id's as a privacy policy, members' as the terms of membership ([#28](https://github.com/fairgarden/core/pull/28))
- `@fairgarden/policy` 0.1.0-alpha.4 → 0.1.0-alpha.5 ([release notes](https://github.com/fairgarden/policy/releases/tag/v0.1.0-alpha.5))
- `@fairgarden/distribution` 0.1.0-alpha.12 → 0.1.0-alpha.13 ([release notes](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.13))
- `@fairgarden/id` 0.1.0-alpha.3 → 0.1.0-alpha.4 ([release notes](https://github.com/fairgarden/id/releases/tag/v0.1.0-alpha.4))
- `@fairgarden/members` 0.1.0-alpha.3 → 0.1.0-alpha.4 ([release notes](https://github.com/fairgarden/members/releases/tag/v0.1.0-alpha.4))
- `@fairgarden/certification` 0.1.0-alpha.1 → 0.1.0-alpha.2 ([release notes](https://github.com/fairgarden/certification/releases/tag/v0.1.0-alpha.2))
- `@fairgarden/procedure` 0.1.0-alpha.3 → 0.1.0-alpha.4 ([release notes](https://github.com/fairgarden/procedure/releases/tag/v0.1.0-alpha.4))

## 26.12.01-alpha.3

- `@fairgarden/policy` 0.1.0-alpha.3 → 0.1.0-alpha.4 ([release notes](https://github.com/fairgarden/policy/releases/tag/v0.1.0-alpha.4))
- `@fairgarden/procedure` 0.1.0-alpha.2 → 0.1.0-alpha.3 ([release notes](https://github.com/fairgarden/procedure/releases/tag/v0.1.0-alpha.3))
- `@fairgarden/distribution` 0.1.0-alpha.11 → 0.1.0-alpha.12 ([release notes](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.12))
- A new workflow lints and tests `policies/`, and checks the documents kept there. A fork runs that and *Verify*, and no longer certification, the changelog check or publishing ([#26](https://github.com/fairgarden/core/pull/26))
- In a fork, a pull request that upgrades it to a new release fails a check of its own, *Upgrade (do not squash)*: required in the fork's ruleset, it keeps anybody from squashing one ([#27](https://github.com/fairgarden/core/pull/27))

## 26.12.01-alpha.2

- The distribution's policy is linted: `fg-dist policy lint` checks it in opa's strict mode, with Regal and with markdownlint, as `.regal/config.yaml` and `.markdownlint.jsonc` set them, with the modules' Regal rules in `.regal/rules/` ([#24](https://github.com/fairgarden/core/pull/24))
- `@fairgarden/procedure` 0.1.0-alpha.1 added, from [fairgarden/procedure](https://github.com/fairgarden/procedure)
- `@fairgarden/policy` 0.1.0-alpha.2 → 0.1.0-alpha.3 ([release notes](https://github.com/fairgarden/policy/releases/tag/v0.1.0-alpha.3))
- `@fairgarden/distribution` 0.1.0-alpha.10 → 0.1.0-alpha.11 ([release notes](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.11))
- `@fairgarden/procedure` 0.1.0-alpha.1 → 0.1.0-alpha.2 ([release notes](https://github.com/fairgarden/procedure/releases/tag/v0.1.0-alpha.2))
- `@fairgarden/id` 0.1.0-alpha.2 → 0.1.0-alpha.3 ([release notes](https://github.com/fairgarden/id/releases/tag/v0.1.0-alpha.3))
- `@fairgarden/members` 0.1.0-alpha.2 → 0.1.0-alpha.3 ([release notes](https://github.com/fairgarden/members/releases/tag/v0.1.0-alpha.3))

## 26.12.01-alpha.1

- `@fairgarden/design` 0.1.0-alpha.6 → 0.1.0-alpha.7 ([release notes](https://github.com/fairgarden/design/releases/tag/v0.1.0-alpha.7))
- `@fairgarden/id` 0.1.0-alpha.1 → 0.1.0-alpha.2 ([release notes](https://github.com/fairgarden/id/releases/tag/v0.1.0-alpha.2))
- `@fairgarden/members` 0.1.0-alpha.1 → 0.1.0-alpha.2 ([release notes](https://github.com/fairgarden/members/releases/tag/v0.1.0-alpha.2))
- `@fairgarden/distribution` 0.1.0-alpha.9 → 0.1.0-alpha.10 ([release notes](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.10))
- `@fairgarden/policy` 0.1.0-alpha.1 → 0.1.0-alpha.2 ([release notes](https://github.com/fairgarden/policy/releases/tag/v0.1.0-alpha.2))

## 26.12.01-alpha.0

- `@fairgarden/design` 0.1.0-alpha.3 → 0.1.0-alpha.4 ([release notes](https://github.com/fairgarden/design/releases/tag/v0.1.0-alpha.4))
- `@fairgarden/localization` 0.1.0-alpha.0 added, from [fairgarden/localization](https://github.com/fairgarden/localization)
- `@fairgarden/indicators` 0.1.0-alpha.1 → 0.1.0-alpha.2 ([release notes](https://github.com/fairgarden/indicators/releases/tag/v0.1.0-alpha.2))
- `@fairgarden/localization` 0.1.0-alpha.0 → 0.1.0-alpha.1 ([release notes](https://github.com/fairgarden/localization/releases/tag/v0.1.0-alpha.1))
- `@fairgarden/design` 0.1.0-alpha.4 → 0.1.0-alpha.5 ([release notes](https://github.com/fairgarden/design/releases/tag/v0.1.0-alpha.5))
- `@fairgarden/certification` 0.1.0-alpha.0 added, from [fairgarden/certification](https://github.com/fairgarden/certification)
- `@fairgarden/design` 0.1.0-alpha.5 → 0.1.0-alpha.6 ([release notes](https://github.com/fairgarden/design/releases/tag/v0.1.0-alpha.6))
- `@fairgarden/monolith` 0.1.0-alpha.0 → 0.1.0-alpha.1 ([release notes](https://github.com/fairgarden/monolith/releases/tag/v0.1.0-alpha.1))
- `@fairgarden/certification` 0.1.0-alpha.0 → 0.1.0-alpha.1 ([release notes](https://github.com/fairgarden/certification/releases/tag/v0.1.0-alpha.1))
- `@fairgarden/distribution` 0.1.0-alpha.2 → 0.1.0-alpha.9 (release notes: [0.1.0-alpha.3](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.3), [0.1.0-alpha.4](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.4), [0.1.0-alpha.5](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.5), [0.1.0-alpha.6](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.6), [0.1.0-alpha.7](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.7), [0.1.0-alpha.8](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.8), [0.1.0-alpha.9](https://github.com/fairgarden/distribution/releases/tag/v0.1.0-alpha.9))
- `@fairgarden/id` 0.1.0-alpha.0 → 0.1.0-alpha.1 ([release notes](https://github.com/fairgarden/id/releases/tag/v0.1.0-alpha.1))
- `@fairgarden/indicators` 0.1.0-alpha.2 → 0.1.0-alpha.3 ([release notes](https://github.com/fairgarden/indicators/releases/tag/v0.1.0-alpha.3))
- `@fairgarden/localization` 0.1.0-alpha.1 → 0.1.0-alpha.2 ([release notes](https://github.com/fairgarden/localization/releases/tag/v0.1.0-alpha.2))
- `@fairgarden/members` 0.1.0-alpha.0 → 0.1.0-alpha.1 ([release notes](https://github.com/fairgarden/members/releases/tag/v0.1.0-alpha.1))
- `@fairgarden/policy` 0.1.0-alpha.0 → 0.1.0-alpha.1 ([release notes](https://github.com/fairgarden/policy/releases/tag/v0.1.0-alpha.1))

## 26.09.01-alpha.0

- `@fairgarden/id` 0.1.0-alpha.0 added, from [fairgarden/id](https://github.com/fairgarden/id)
- `@fairgarden/members` 0.1.0-alpha.0 added, from [fairgarden/members](https://github.com/fairgarden/members)
- `@fairgarden/design` 0.1.0-alpha.2 added, from [fairgarden/design](https://github.com/fairgarden/design)
- `@fairgarden/distribution` 0.1.0-alpha.2 added, from [fairgarden/distribution](https://github.com/fairgarden/distribution)
- `@fairgarden/indicators` 0.1.0-alpha.2 added, from [fairgarden/indicators](https://github.com/fairgarden/indicators)
- `@fairgarden/monolith` 0.1.0-alpha.0 added, from [fairgarden/monolith](https://github.com/fairgarden/monolith)
- `@fairgarden/policy` 0.1.0-alpha.0 added, from [fairgarden/policy](https://github.com/fairgarden/policy)
