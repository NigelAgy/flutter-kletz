# Git Commit & Merge Guidelines

> **Summary**
>
> - **Commit style:** Conventional Commits (recommended, not enforced)
> - **Branch rules:** **Mandatory** (enforced via GitLab Push Rules)
> - **Flow:** `feature|fix|hotfix` → **dev** → \*\*main`
> - **MRs:** ≥ **1 approval**, **CI green**, **squash & merge**
> - **No Draft MRs**; open only when ready for review

---

## 1) Commit Rules (recommended)

**Format**

```
type: short summary

[optional body: why/how, links]
[optional footer: Refs: #<issue-id>]
[optional footer: BREAKING CHANGE: …]
```

**Types (pick one)**

- `feat` — new user-facing functionality
- `fix` — a bug fix
- `docs` — documentation-only changes
- `style` — formatting, no logic
- `refactor` — code change without feature/bug impact
- `perf` — performance improvement
- `test` — add/adjust tests
- `build` — build system, dependencies
- `ci` — CI configuration
- `chore` — housekeeping
- `revert` — revert a previous commit

**Examples (exact messages)**

```
feat: add Google login flow
fix: prevent crash when zipcode is missing
chore: rename utils folder for clarity
```

---

## 2) Branch Rules (mandatory)

**Create a branch when you:**

- start a **new feature** → `feature/...`
- fix a **bug** → `fix/...`
- apply a **production hotfix** → `hotfix/...`
- prepare a **release** → `release/...`

**Naming (required)**

```
feature/<kebab-slug>-<issueId>
fix/<kebab-slug>-<issueId>
hotfix/<kebab-slug>-<issueId>
release/<major.minor.patch>
```

**Examples**

```  
feature/google-login-123
fix/orders-zipcode-null-456
hotfix/checkout-crash-789
```

**GitLab enforcement (Push Rules → Branch name regex)**

```regex
^(?:(?:feature|fix|hotfix)\/[a-z0-9]+(?:-[a-z0-9]+)*-\d+|release\/\d+\.\d+\.\d+)$
```

---

## 3) Ticket IDs — where to find them

- In **Issues**: each issue shows `#<id>` next to its title
- In the URL: `.../-/issues/<id>`

Use the ID in:

- **Branch**: `feature/<slug>-<issueId>`
- **MR body**: `Closes #<issueId>` (auto-links & closes on merge)
- (Optional) **Commit body**: `Refs: #<issueId>`

---

## 4) Merge Request (MR) Workflow

**Open an MR when:** implementation is ready for review (builds/tests pass).

**MR must include**

- **What / Why / How** (short)
- **Ticket link**: `Closes #<id>` + direct issue URL
- **Tests** updated; **screenshots** (FE) or **API/OpenAPI diff** (BE) if relevant
- Any **breaking changes** or **migration/rollback** notes

**Conditions to merge**

- ✅ At least **1 approval**
- ✅ **CI pipeline green**
- ✅ All review threads **resolved**
- ✅ **Squash & merge**

**Flow policy**

- Merge **feature/fix → `dev`** via MR
- Merge **`dev` → `main`** via MR (**only from `dev`**)

---

## 5) GitLab Settings (enforcement)

**Protected branches**

- `main`
  - _Allowed to push:_ No one
  - _Allowed to merge:_ Maintainers (or chosen role)
- `dev`
  - _Allowed to push:_ No one (force MR into `dev`)
  - _Allowed to merge:_ Developers + Maintainers

**MR requirements**

- `Settings → Merge requests → Approvals` → Minimum **1**
- `Settings → General → Merge requests`
  - **Require successful pipeline**: enabled
  - **Squash commits**: **Always**

**Branch regex**

- `Settings → Repository → Push Rules → Branch name regex` → use the regex above

**Optional CI guard to enforce “only dev → main”**

```yaml
# .gitlab-ci.yml
stages: [guard, lint, test, build]

enforce-main-source:
  stage: guard
  rules:
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event" && $CI_MERGE_REQUEST_TARGET_BRANCH_NAME == "main"'
  script: |
    if [ "$CI_MERGE_REQUEST_SOURCE_BRANCH_NAME" != "dev" ]; then
      echo "❌ Only merges from 'dev' into 'main' are allowed."
      exit 1
    fi
    echo "✅ dev → main rule satisfied."
```

---

## 6) Minimal MR Template

> Save as `/.gitlab/merge_request_templates/Default.md` and set as default in  
> **Project → Settings → Merge requests → Default description template**

```md
## What

- …

## Why

- …

## How

- …

## Ticket

- Closes #<id>
- Link: https://gitlab.com/<group>/<project>/-/issues/<id>

## Checks

- [ ] CI green
- [ ] Tests added/updated
- [ ] No breaking changes (or documented)
```
