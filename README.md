<p align="center"><img src="branding/logo.png" width="128" alt="ColdFox logo"></p>

# ColdFox

**ColdFox is a web browser.** It is the app you use to visit websites, like Chrome, Safari
or Firefox. ColdFox is built from Firefox, but it is **cleaner, lighter and more private**:
it does not send information about you to anyone, it blocks ads and trackers, and it does
not use Google, Microsoft or other big tech companies unless you choose to.

Think of it like this: Firefox is a house that comes with lots of extra things plugged
in — some useful, some that watch what you do. ColdFox is the same strong house, with the
watching things unplugged and good locks already on the doors.

## Download

Pick your computer or phone and click the link. You always get the newest version.

| Device | Download |
|---|---|
| **Windows** 10 or 11 (64-bit) | [**Installer (.exe)**](https://github.com/vcastw/coldfox/releases/latest/download/coldfox-windows-x86_64-setup.exe) · [portable version, no install (.zip)](https://github.com/vcastw/coldfox/releases/latest/download/coldfox-windows-x86_64.zip) |
| **Mac** with an Apple chip (M1 or newer) | [**Disk image (.dmg)**](https://github.com/vcastw/coldfox/releases/latest/download/coldfox-macos-arm64.dmg) |
| **Linux** (x86_64) | [**Package (.tar.xz)**](https://github.com/vcastw/coldfox/releases/latest/download/coldfox-linux-x86_64.tar.xz) or the [one-command installer](#linux) |
| **Android** phone (arm64) | [**App (.apk)**](https://github.com/vcastw/coldfox/releases/latest/download/coldfox-android-arm64-v8a.apk) |

Not sure which one? Most Windows PCs, Macs from 2021 or later and Android phones from the
last few years are the ones above. Every version ever released is on the
[Releases](https://github.com/vcastw/coldfox/releases) page.

> **Project status:** early. It works and every version is tested automatically before it
> is published (see [Platforms](#platforms)), but it is young. Expect small rough edges.

## Install

### Windows

1. Download the **Installer (.exe)** and open it.
2. Windows will show a blue box saying "Windows protected your PC". This happens because
   the app is not signed with a paid certificate (see [Signing](#signing)). Click
   **More info**, then **Run anyway**.
3. Follow the installer. ColdFox appears in your Start menu.

No installation wanted? Download the **.zip**, unzip it, and open `coldfox.exe`.

### Mac

1. Download the **.dmg** and open it.
2. Drag **ColdFox** into the **Applications** folder.
3. Before opening it the first time, open the **Terminal** app, paste this line and press
   Enter (Apple blocks apps that are not registered with them, and this tells your Mac it
   is OK):

   ```bash
   xattr -dr com.apple.quarantine /Applications/ColdFox.app
   ```

4. Open ColdFox from Applications.

### Linux

<a id="linux"></a>The installer downloads the newest version, checks that the file is not
broken, installs it in your home folder (no admin password needed), and adds ColdFox to
your app menu and a `coldfox` command. Run it again any time to update. Download it (you
can read it first if you like) and run it:

```bash
curl -fLO https://raw.githubusercontent.com/vcastw/coldfox/main/scripts/install-linux.sh
```

```bash
bash install-linux.sh
```

By hand: `tar -xf coldfox-linux-x86_64.tar.xz`, then run `./coldfox/coldfox` from any folder.

### Android

1. Download the **.apk** on your phone and open it.
2. Your phone will ask if it can install apps from this source. Say **yes** (allow).
3. Tap **Install**.

New versions install on top of the old one and keep your data. The other `.apk` files in
each release are for very old 32-bit phones (`armeabi-v7a`) and emulators (`x86_64`).

## Using ColdFox

### The first time you open it

- A **Getting started** page opens. In five steps you can bring your bookmarks and history
  from another browser, make ColdFox your default browser, choose how strict the protection
  is, pick your search engine, and keep or turn off the new-version notice. You can skip it and do this later. (For now this page
  is in Portuguese; an English version is planned.)
- In the first few seconds online, ColdFox installs four helpers (extensions) from
  Mozilla's official store: **uBlock Origin**, **Privacy Badger**, **Decentraleyes** and
  **Bitwarden**. You can remove any of them (see [Built-in extensions](#built-in-extensions)).
- ColdFox has its own profile. It does not touch your other browsers and does not copy
  anything from them unless you ask.

### Everyday use

| I want to… | How |
|---|---|
| Search the web | Type in the box at the top or on the new tab page and press Enter. |
| Use a different search engine just once | Type `@brave`, `@ddg` or `@startpage`, a space, and your search. |
| Change my default search engine | Menu (☰) → **Settings** → **Search**. |
| See my tabs | They are on the **left side**. Pinned tabs are the small squares at the top. |
| Put tabs back on top, like old Firefox | Menu (☰) → **Settings** → **General** → **Browser layout** → **Horizontal tabs**. |
| Browse without saving history | Menu (☰) → **New private window**. |
| Save and fill passwords | Click the **Extensions** button (puzzle piece) in the toolbar, choose **Bitwarden**, and create a free account or log in. |
| Bring bookmarks from another browser | Menu (☰) → **Bookmarks** → **Manage bookmarks** → **Import and Backup**. |
| Switch between light and dark | ColdFox copies your computer's setting. Change light/dark mode in your system settings and ColdFox follows. |
| Go back to Firefox's normal look | Menu (☰) → **Add-ons and themes** → **Themes** → choose another theme. |
| Fix a website that looks broken | Click the shield 🛡 next to the address and turn protection off **for that site only**. |

### Search engines

There are three, and none of them tracks you:

| Search engine | What it is |
|---|---|
| **Startpage** (default) | Private searches with very relevant results (it asks Google for you, without telling Google who you are). |
| **Brave Search** | Results from its own independent index. |
| **DuckDuckGo** | A popular private search engine. |

## Staying up to date

ColdFox **does not update itself**. This is important: an old browser is the biggest
security risk there is. But it **tells you** when a new version is out:

- Once a day, ColdFox asks GitHub "what is the newest ColdFox?". If yours is older, a bar
  appears at the top of the window: *"ColdFox v0.3 is out, with security fixes"*, with a
  **Download** button.
- Click **Download**, install the new version over the old one, and you are done. Your
  bookmarks, history and settings stay.
- **This is on by default, and you can turn it off:** click **Don't remind me** on the bar,
  or untick it on the Getting started page.
- What GitHub sees: that a computer at your internet address asked about the newest
  ColdFox, once a day. Nothing else is sent (no cookies, no ID). GitHub belongs to
  Microsoft.

Want an email too? On this GitHub page, click **Watch** → **Custom** → tick **Releases** →
**Apply**.

Behind the scenes, a robot checks every day whether Mozilla released a new Firefox, so the
project knows when to publish a new ColdFox.

## How it works

ColdFox is **not a copy of all of Firefox's code**. This repository only holds a small
"recipe" — a list of changes — that is applied on top of Firefox's official source code
before it is built. That keeps it small and easy to check (projects like LibreWolf and
Mullvad Browser work the same way).

The recipe changes four kinds of things:

1. **Settings** — hundreds of switches, each with a note explaining why (`settings/coldfox.js`).
2. **Rules** — which search engines exist, which extensions come installed, what is turned
   off for good (`settings/policies.json`).
3. **Look** — the name, logo, light and dark theme and pages (`branding/`, `ui/`).
4. **Small code changes** — only when there is no other way (`patches/`).

Then a computer at GitHub builds the app for every system, **tests the finished app** (all
the settings, the extensions, and every internet connection it makes), and only then
publishes it.

## What is different from Firefox

**It does not collect data about you**
- No telemetry (usage reports), no studies, no crash reports, no ad tracking. These are
  turned off **and locked**, so they cannot come back by accident.
- The code that sends usage reports is not even built into the app.

**No big tech by default**
- Search with Startpage, Brave Search or DuckDuckGo. Google, Bing, Amazon, eBay,
  Perplexity and Wikipedia are removed from the list.
- No Google Safe Browsing, no Google video-DRM plugin, no Cisco video codec, no Cloudflare
  DNS. Location (if a site asks and you allow it) uses BeaconDB instead of Google. If you
  turn on encrypted DNS, it uses Quad9 (a Swiss non-profit that blocks malware sites).
- No Firefox account or sync unless you turn it on.
- Firefox's password and credit-card saving is off. **Bitwarden** takes its place.

**Clean and simple**
- The new tab shows only the logo and a search box. No news, weather, sponsored tiles,
  pop-up offers, AI chatbot or Mozilla welcome screens.
- A light theme and a dark theme with soft ice-blue colors (ColdFox follows your
  computer: light when your system is light, dark when it is dark), tabs on the side, and a small dock of buttons at
  the bottom of the sidebar (history, bookmarks).

**Safer**
- HTTPS-only (always uses the secure version of websites), strict tracking protection,
  protection against "fingerprinting" (identifying you by your device), Global Privacy
  Control ("do not sell my data" signal), no local IP leaks in video calls, and fake-looking
  web addresses shown in their real form.
- Extensions must be signed by Mozilla. Unlike some other forks, ColdFox **keeps** this and
  Firefox's other safety walls.

**Lighter**
- Parts nobody needs are left out of the build (usage-report sender, crash reporter,
  built-in updater, parental controls, Wi-Fi scanning, and on Windows two background
  services).
- Less running in the background, less memory used for the "back" button, and sleeping
  tabs freed when memory runs low.

Honest note about speed: settings cannot work miracles. ColdFox is faster mostly because it
does less in the background and blocks ads and trackers before they load.

## Built-in extensions

Installed from Mozilla's official store the first time you go online, allowed in private
windows too. All are marked **"Recommended"** by Mozilla (checked by Mozilla on every
update). Remove any of them in Menu (☰) → **Add-ons and themes**.

| Extension | What it does |
|---|---|
| [uBlock Origin](https://addons.mozilla.org/firefox/addon/ublock-origin/) | Blocks ads, trackers and dangerous websites. |
| [Privacy Badger](https://addons.mozilla.org/firefox/addon/privacy-badger17/) (by EFF) | Learns which sites follow you around and blocks them; tells sites "do not sell my data". |
| [Decentraleyes](https://addons.mozilla.org/firefox/addon/decentraleyes/) | Keeps common website building blocks on your computer, so big servers don't see every site you visit. |
| [Bitwarden](https://addons.mozilla.org/firefox/addon/bitwarden-password-manager/) | Free, open-source password manager. Your passwords are locked with a key only you have. When it starts, it contacts Bitwarden's server even if you have no account. |

On Android, uBlock Origin, Privacy Badger and Decentraleyes are installed the first time
you open the app (see [Platform notes](#platform-notes)).

## Connections it still makes (and why)

"Zero connections" would be a lie, so here is the truth. We open ColdFox with a fresh
profile, leave it alone for 2 minutes, and record every server it talks to. This runs
automatically on every change (`tests/check-network.py`); the full list with reasons is in
`tests/allowed-hosts.txt`.

| Server | Why | How to stop it |
|---|---|---|
| `firefox.settings.services.mozilla.com` | Security lists: revoked certificates, dangerous extensions, trackers. **Download only.** | Pref `services.settings.server` (not recommended) |
| `addons.mozilla.org`, `versioncheck-bg.addons.mozilla.org` | Install the built-in extensions and get their security updates | Remove the extension; pref `extensions.update.enabled` |
| GitHub, jsDelivr, GitLab and others in the list | uBlock Origin's block lists | uBlock Origin's settings |
| `www.eff.org` | Privacy Badger's data | Remove the extension |
| `api.bitwarden.com` | Bitwarden loads its server settings when it starts, even without an account | Remove the extension or use your own server |
| `api.github.com` | New-version check, once a day (only in published releases, not test builds) | **Don't remind me** on the bar, or pref `coldfox.update.notify` |

In the same test, normal Firefox talked to 13 places, including three Google services, Cisco,
a location service, studies, accounts, push notifications and captive-portal checks.

## Good to know before you use it

Every choice has a cost. Here is what you give up, and how to get it back:

- **No Google Safe Browsing.** One less warning layer against fake and dangerous sites.
  uBlock Origin's lists cover part of it, not all. To turn it back on: Settings → Privacy &
  Security → **Block dangerous and deceptive content**, and restore the
  `browser.safebrowsing.provider.google*` prefs.
- **No automatic updates.** ColdFox tells you when a new version is out, but you must
  download and install it yourself (see
  [Staying up to date](#staying-up-to-date)). If you will not do that, use
  [only the settings](#use-only-the-settings-on-a-normal-firefox) on a normal Firefox instead.
- **Firefox does not save passwords or cards.** Nothing to steal from the browser profile.
  Use Bitwarden (built in) or another password manager. To bring Firefox's saving back,
  remove `PasswordManagerEnabled`, `OfferToSaveLogins` and `AutofillCreditCardEnabled`
  from `policies.json`.
- **DRM is off.** Netflix, Spotify and similar sites will not play until you turn on
  "Play DRM-controlled content" in Settings.
- **No background push.** Website notifications only arrive while the site's tab is open
  (`dom.push.connection.enabled`).
- **No Cisco H.264 codec.** Video calls use VP8/VP9; a few old services need H.264
  (`media.gmp-manager.updateEnabled`).
- **Company networks that inspect secure traffic** cannot reach Mozilla's servers
  (extension store, security lists) because ColdFox refuses fake certificates for them. If
  you trust that network, set `security.cert_pinning.enforcement_level` to `1`.

## Check your download (optional)

Each release has a file called `SHA256SUMS` (fingerprints of every file) and a signed
proof that the file was built by this project's GitHub robot, not by someone else.

```bash
sha256sum -c --ignore-missing SHA256SUMS
```

```bash
gh attestation verify coldfox-<file> -R vcastw/coldfox
```

## Questions

**Is it free?** Yes, and open source.

**Is it made by Mozilla?** No. It is an independent project built on Firefox. It is not
connected to or approved by Mozilla.

**Will my websites work?** Almost all of them. If one looks broken, click the shield 🛡
next to the address and turn protection off for that site.

**Where are my passwords?** Firefox's own password saving is off. Open Bitwarden and make
a free account, or use any password manager you like.

**How do I uninstall it?** Like any app: Windows → Settings → Apps; Mac → drag it from
Applications to the Trash; Linux → delete `~/.local/opt/coldfox`; Android → hold the icon →
Uninstall.

**I found a security problem.** Please do not open a public issue. See [SECURITY.md](SECURITY.md).

---

## For developers

### Platforms

| Platform | Based on | Package | Status |
|---|---|---|---|
| Linux x86_64 | Firefox ESR | `.tar.xz` | **Built and tested in CI** (prefs, policies, extensions and network on the final app) |
| Windows x86_64 | Firefox ESR | `.zip` + `.exe` installer | **Built and tested in CI** (same tests) |
| macOS (Apple Silicon) | Firefox ESR | `.dmg` | **Built and tested in CI** (same tests) |
| Android (arm64) | Firefox stable (there is no ESR for Android) | `.apk` | **Built in CI**; not tested on a device |

ESR is Firefox's "Extended Support Release": fewer feature changes, regular security fixes.

### Repository layout

| Path | What it is |
|---|---|
| `version`, `version-android` | Firefox version to build (`esr-latest` / `release-latest`, or a fixed version) |
| `mozconfig` | Build options for all platforms |
| `settings/coldfox.js` | Default and locked prefs, each with the reason |
| `settings/policies.json` | Desktop policies (search engines, built-in extensions, AI, messages) |
| `branding/` | Name and logo (`logo.png`); icons, wordmarks, About window and installer images are generated from it by `tools/gen-branding.py` |
| `ui/` | ColdFox theme, sidebar and in-content CSS, and the Getting started page; copied into the source by `scripts/prepare.sh` |
| `patches/` | Source code changes (last resort) |
| `scripts/` | Download source, prepare, build, package |
| `tests/` | Static lint and runtime tests on a real browser |

Code comments, commit messages and `CLAUDE.md` are in Brazilian Portuguese.

### Use only the settings on a normal Firefox

The quickest way to get ColdFox's behavior on desktop while keeping Mozilla's official
automatic updates:

```bash
scripts/apply-config.sh /usr/lib/firefox                      # Linux
scripts/apply-config.sh /Applications/Firefox.app             # macOS
scripts/apply-config.sh "/c/Program Files/Mozilla Firefox"    # Windows (Git Bash, as administrator)
```

This copies two files into the Firefox install: `browser/defaults/preferences/coldfox.js`
and `distribution/policies.json`. Delete them to undo. Firefox updates may remove them.
You do not get the theme, logo or removed components this way.

### Build

Each desktop platform is built on its own system; Android builds on Linux or macOS.
Needs about 40 GB of disk, 16 GB of RAM, Python 3, `curl`, `patch` and `make` (on Windows,
everything inside the [MozillaBuild](https://wiki.mozilla.org/MozillaBuild) shell).

```bash
make fetch      # download Firefox source and check its signature and SHA-512
make prepare    # apply branding, prefs, policies, patches and mozconfig
make build      # mach bootstrap + build + package (1 hour to several hours)
make package    # collect packages in dist/ with SHA-256
```

For Android, add `TARGET=android` to each command (`make TARGET=android fetch` …).

Variables: `COLDFOX_FAST_BUILD=1` (no LTO, less RAM), `COLDFOX_PGO=1` (PGO),
`COLDFOX_SKIP_BOOTSTRAP=1` (toolchain already installed),
`COLDFOX_ANDROID_ABI=aarch64|armv7|x86_64`.

The GitHub Actions **Build** workflow builds all four platforms. To publish a release,
push a `vX.Y` tag or run the workflow with `release_tag` filled in. Files are published
without the version in their name (`scripts/release-assets.sh`), so the
[Download](#download) links work for every release; each file's Firefox version is in the
release notes. Set the repository variable `AUTO_RELEASE=true` to let the daily
**Versão nova do Firefox** workflow start a release by itself instead of opening an issue.

### Platform notes

**Windows** — the installer is not signed, so SmartScreen warns "unrecognized app".

**macOS** — not signed or notarized by Apple; needs the `xattr` command from [Install](#mac).

**Android** — a different app (Fenix). Changes live in `scripts/prepare-android.sh`, and
each one fails the build if Mozilla's code changes, instead of half-applying:
- Telemetry (Glean), marketing (Adjust), crash reports (Sentry) and Play Integrity are
  removed at build time; telemetry and studies switches start off.
- Built-in extensions are installed from Mozilla's store on first launch, without a prompt
  only for the ones the app itself asked for (`android/DefaultAddons.kt`). Once removed,
  they do not come back.
- DuckDuckGo as default search, Google Safe Browsing off, strict tracking protection, HTTPS
  in all tabs and GPC; no sponsored shortcuts, Pocket, Firefox Suggest or search
  suggestions; no Mozilla intro screens or Terms of Use.
- Prefs from `settings/coldfox.js` go into GeckoView; `policies.json` does not exist on Android.
- Name, ID (`io.github.coldfox`), icon and wordmarks are ColdFox's. Some "Firefox" text
  remains on secondary screens (sync, translations) and alternative icons.
- Every release APK is signed with the project key; without it there is no release
  (see [Signing](#signing)).

### Signing

| Platform | Status | What is missing |
|---|---|---|
| Android | **Signed with the project key.** A release without the key, or with a debug key, is refused. | Only the one-time setup below. |
| Windows | Not signed: SmartScreen warns "unrecognized app". | A code-signing certificate. Open-source projects can apply to the free [SignPath Foundation](https://signpath.org/) program; paid ones start at a few dozen dollars a year. |
| macOS | Not signed or notarized: needs the `xattr` command from [Install](#mac). | An Apple Developer Program account (US$ 99/year); there is no free option. |
| Linux | Not applicable (`.tar.xz` has no system signing). | — |

On every platform, each release file has a provenance attestation (Sigstore) proving it
came from this repository's workflow — see [Check your download](#check-your-download-optional).

**Android key (once, by the maintainer)** — on a computer with Java and a logged-in `gh`:

```bash
tools/gerar-chave-android.sh
```

It creates the keystore in `~/coldfox-chave-android` and saves the secrets
`ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD` and `ANDROID_KEY_ALIAS` in the
repository's `release` environment (without `gh`, it shows what to paste in Settings →
Environments). **Keep that folder safe and out of git:** whoever has the key can publish
updates as ColdFox, and whoever loses it can never update the installed app again. The
certificate fingerprint appears in the `android-sign` job summary of each release.

### Tests

```bash
tests/lint.sh                                   # pref format, JSON, pinned actions, Mozilla key, shellcheck, release and installer
tests/check-runtime.py /path/to/coldfox         # starts the browser headless and checks every pref and policy
tests/check-extensions.py /path/to/coldfox      # built-in extensions installed, enabled and signed
tests/check-network.py /path/to/coldfox         # every connection in 2 idle minutes is in tests/allowed-hosts.txt
```

CI runs all of them on every push (on official Firefox ESR with ColdFox's settings) and,
every week, downloads the newest source (desktop and Android) to check that patches still
apply. Security controls and known gaps: [SECURITY.md](SECURITY.md).

### Status and roadmap

Done and verified:
- [x] All prefs and policies accepted by a running Firefox ESR (`tests/check-runtime.py`)
- [x] Desktop and Android source download and preparation
- [x] **All four platforms build on GitHub Actions**; on Linux, macOS and Windows the
  finished app is tested (prefs, extensions, network) before publishing
- [x] Source download refuses an invalid signature or a different key (tested)
- [x] Release APK always signed with the project key
- [x] Releases with fixed download links, `SHA256SUMS` and provenance attestation
- [x] Daily check for a new Firefox version (warning issue or automatic release)
- [x] New-version notice inside the browser (desktop; on by default, can be turned off)

To do:
- [ ] Getting started page in English (today it is in Portuguese)
- [ ] Android: remaining "Firefox" text and alternative icons; test on a real device;
  same search engines and Bitwarden as desktop
- [ ] macOS: disk image background and volume icon
- [ ] Remove Normandy and Health Report from the build (today: off and locked by pref)
- [ ] Code signing on Windows and macOS (see [Signing](#signing))
- [ ] Linux arm64, macOS Intel, Flatpak/AppImage
- [ ] Published speed and memory measurements against standard Firefox

## License and trademarks

Code under the [Mozilla Public License 2.0](LICENSE). ColdFox is an independent project,
**not affiliated with or endorsed by Mozilla**. "Firefox" and "Mozilla" are trademarks of
the Mozilla Foundation.
