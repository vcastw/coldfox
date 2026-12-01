# ColdFox security

## Reporting a security problem

**Please do not open a public issue.** Use GitHub's private report: go to the
**Security** tab → **Report a vulnerability**. We will answer as soon as we can.

Problems in Firefox itself (the page engine, JavaScript, networking) should go to Mozilla
at <https://www.mozilla.org/security/>; ColdFox gets the fix when it updates its Firefox
base. Report here anything ColdFox changes: settings, built-in extensions, build scripts,
CI and releases.

## What protects you, and how we know it works

Each row is one place where something could go wrong, what we do about it, and the test
or check that proves it.

| Where | What we do | How it is proven |
|---|---|---|
| Downloading Firefox's source code | The checksum list (`SHA512SUMS`) must be signed by Mozilla's release key, kept in `keys/` with its fingerprint fixed in `scripts/fetch.sh`; then the file's SHA-512 must match. Anything wrong stops the build. | Tested by hand: a tampered `SHA512SUMS` and a valid signature from another key are both refused. `tests/lint.sh` checks that `keys/` holds the fixed key. |
| CI and releases | GitHub Actions pinned to exact versions (SHA); minimum permissions (`contents: read`); only the release job can write. The Android APK is signed in a separate job with no third-party code, in the `release` environment; a release without the project key, or with a debug-signed APK, is refused (`release-check` and `apksigner verify`). Releases carry a provenance attestation (Sigstore) and are published by a `v*` tag or a manual run with `release_tag` (name validated, passed as an environment variable). The release job only downloads the final files (`coldfox-*`), checks each `.sha256` before renaming (`scripts/release-assets.sh`), and publishes only after all files are uploaded. | `tests/lint.sh` refuses unpinned actions, workflow inputs written directly into `run:`, unsigned files named `coldfox-*`, and a release that does not depend on `release-check`. `tests/test-release.sh` checks that a tampered package, a missing `.sha256` or an incomplete release is refused. To check a download: `gh attestation verify <file> -R vcastw/coldfox`. |
| Data collection | Telemetry, studies, crash reports and ad attribution are off and locked; the telemetry sender and crash reporter are not built. | `tests/check-runtime.py` starts the browser and checks every pref (and lock) and policy. |
| Background connections | Only servers listed, with a reason, in `tests/allowed-hosts.txt`. | `tests/check-network.py` records every connection of a fresh, idle profile for 2 minutes and fails on any unknown server. Runs in CI. |
| Built-in extensions | uBlock Origin, Privacy Badger, Decentraleyes and Bitwarden (password manager, replacing Firefox's) from Mozilla's store (AMO), with Mozilla's signature required; the user can remove them. | `tests/check-extensions.py` checks they are installed, enabled, signed and allowed in private windows. |
| Saved credentials | Firefox's password manager and card autofill are off and locked by policy: the profile keeps no passwords or cards for malware or an extension to read. The three search engines (Startpage, Brave Search, DuckDuckGo) only over HTTPS. | `tests/lint.sh` refuses a `policies.json` with passwords/cards on, a default search engine that does not exist, or one without HTTPS; `tests/check-runtime.py` checks in the browser that only the three search engines appear and which is the default. |
| Getting started page | A privileged `chrome://` page with no outside content: its security policy (CSP) allows only `chrome:`, and nothing comes from the web; it only changes browser settings (protection, search engine, default browser) when the person clicks. | `tests/lint.sh` checks every file in `ui/` is registered; `tests/check-runtime.py` checks in the built ColdFox that the page exists and the theme is active. |
| Certificate pinning | Strict mode (`security.cert_pinning.enforcement_level = 2`): Mozilla's servers refuse even certificates you installed by hand. | `tests/check-runtime.py` (pref value). Proven in practice: a proxy that intercepts HTTPS cannot pretend to be `addons.mozilla.org`. |
| Late security fixes | `.github/workflows/versao-nova.yml` checks every day the Firefox version of the latest release against Mozilla's, and opens an issue (or starts the release, with `AUTO_RELEASE=true`). | `tests/test-release.sh` covers the version comparison and the next tag. |
| New-version notice | `ui/atualizacoes/ColdFoxAtualizacoes.sys.mjs` (`patches/0006`) asks `api.github.com` once a day for the latest release, with no cookies or referrer. From the answer it only uses `tag_name`, and only if it looks like `vX.Y(.Z)`; the Download button always opens the fixed page `github.com/vcastw/coldfox/releases/latest`, never a link from the answer. Only release builds (which know their own tag) ask. On by default; the person can turn it off. | `tests/lint.sh` checks it is registered and copied, that the link is fixed, that the pref is on and not locked, and that `api.github.com` is declared; `tests/check-runtime.py` checks in the built ColdFox the version comparison (newer, equal, older, malformed). Tested by hand with fake answers: a malformed tag and a foreign `html_url` are ignored. |
| Fewer programs shipped | `pingsender` (sends telemetry when closing) is not built (`patches/0002`); `application.ini` says `Vendor=ColdFox` (`patches/0003`). | `scripts/package.sh` refuses a Linux package with `pingsender` or another Vendor (`tests/test-package.sh`). |

## Known weak spots

We prefer to tell you than to hide them.

- **No automatic updates.** The biggest risk: ColdFox only gets security fixes when a new
  release is published and you install it. The daily new-version check shortens the delay
  on the project side and the in-browser notice tells you, but you still install it
  yourself. The notice trusts GitHub: someone who controls this repository (or GitHub)
  could hide a new version or announce a fake number, but cannot change where Download
  leads. GitHub (Microsoft) sees your IP address once a day. Android has no notice yet. With `AUTO_RELEASE=true`, a
  release goes out without a human reviewing it (the source and CI checks still apply).
- **Google Safe Browsing is off.** Less protection against phishing and malware; uBlock
  Origin's lists cover only part of it.
- **Mozilla downloads depend on Mozilla.** The key in `keys/` is the root of trust: if
  Mozilla changes it, the build stops until someone checks the new key another way.
- **MozillaBuild (Windows) has no fixed checksum.** The Windows job downloads the
  "Latest" installer without checking its hash.
- **Linux installer (`scripts/install-linux.sh`).** The SHA-256 comes from the same
  release as the package: it catches a broken download, not a tampered release. Only the
  provenance attestation catches that, and the script only checks it when a logged-in `gh`
  is available (it warns when it cannot). The script's download path has no automatic test.
- **`release` environment has no protection rule.** The workflow already uses it;
  restricting it (require approval; only `main` and `v*` tags) is a repository setting in
  Settings → Environments. Manual releases run from `main`.
- **Windows and macOS are not code-signed** (needs a paid certificate or approval; README,
  Signing). The provenance attestation covers where the file came from, but the operating
  system does not check it.
- **The Android key is a file in a secret.** It lives in the `release` environment, which
  has no protection rule yet: anyone who can change a workflow on `main` could use it. The
  debug-key refusal only truly runs in CI, during a release.
- **Android:** changes are edits to Fenix's code (`scripts/prepare-android.sh`) and there
  is no automatic runtime test (network, extensions) on a device or emulator. Built-in
  extensions are approved without a prompt only when the app asked for them and the
  downloaded ID matches (`android/DefaultAddons.kt`).
- **Passwords depend on Bitwarden.** Your vault lives outside the profile, in your
  Bitwarden account (or your own server). The extension reads and fills fields on every
  page, so a malicious version published on AMO would affect everyone. It also contacts
  `api.bitwarden.com` when it starts, even without an account. Safeguards: AMO only,
  signature required, "Recommended" extension (reviewed by Mozilla on every update).
- **Android still uses only DuckDuckGo** and saves passwords: the three search engines,
  Bitwarden and turning off password/card saving are desktop-only for now.
- **Company networks that inspect HTTPS** cannot reach Mozilla's servers (side effect of
  strict pinning). Conscious workaround: set the pref to `1`.

## Before every release (`v*` tag)

1. `tests/lint.sh` with no errors.
2. On each testable platform's app: `tests/check-runtime.py`, `tests/check-extensions.py`
   and `tests/check-network.py`.
3. Firefox base on the newest version with security fixes (`version`, `version-android`).
4. Review with the `security-audit` skill of what changed since the last release
   (`git diff <previous-tag>`), focusing on `scripts/`, `.github/workflows/` and `settings/`.
5. After publishing: `gh attestation verify` on one file per platform.
