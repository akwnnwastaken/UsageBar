# Changelog

All notable changes to UsageBar are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project aims to
follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Releases before v1.5.2 are listed on the
[Releases](https://github.com/akwnnwastaken/UsageBar/releases) page.

## [Unreleased]

## macOS 2.5.3 (unpublished)

### Changed
- macOS: the bottom of the menu is a compact bar with labelled buttons for language, **Start at login** and **Diagnostics** (copies the diagnostics summary), above a caption line with the last update time and version. The separate **Refresh now** row is gone; refresh with the circular-arrow button on the first card. **Usage history** sits with the other settings, above the provider rows.
- macOS: menünün altı derli toplu bir çubuk oldu: dil, **Açılışta başlat** ve **Tanılama** (tanılama özetini kopyalar) yazılı düğmeleri, altında son güncelleme saati ve sürüm satırı. Ayrı **Şimdi yenile** satırı kaldırıldı; yenilemek için ilk karttaki dairesel ok düğmesini kullanın. **Kullanım geçmişi** diğer ayarlarla birlikte, sağlayıcı satırlarının üstünde.
- macOS: the menu uses a softer, rounded and slightly bolder type. **Show in menu bar** is a capsule selector, and the refresh and quit icons are a little bolder.
- macOS: menü daha yumuşak, yuvarlatılmış ve bir tık kalın yazı kullanır. **Üst çubukta göster** kapsül şeklinde bir seçici oldu; yenile ve çıkış simgeleri biraz kalınlaştı.

### Fixed
- macOS: changing a setting (language, colors, refresh interval, history, provider options, launch at login) no longer closes the menu.
- macOS: bir ayarı değiştirmek (dil, renkler, yenileme aralığı, geçmiş, sağlayıcı seçenekleri, açılışta başlatma) artık menüyü kapatmaz.

## macOS 2.5.2 - 2026-11-12

The first macOS release signed with Apple Developer ID and notarized by Apple. It includes the macOS changes from the unpublished 2.5.0 and 2.5.1 candidates.

### Removed
- macOS: retire Mobile Sync and the iPhone companion source, including widgets,
  pairing and the snapshot listener. See [cleanup for older installations](docs/retired-mobile-sync.md).
- macOS: Mobil Eşitleme, iPhone eşlikçi kaynak kodu, widget'lar, eşleştirme ve
  dinleyici kaldırıldı. [Eski kurulumlar için temizlik](docs/retired-mobile-sync.md#türkçe).

### Changed
- macOS: turning off **Show details** hides mini charts and their summaries while keeping remaining quota and reset times visible.
- macOS: **Ayrıntıları göster** kapalıyken mini grafikler ve özetleri gizlenir, kalan kota ve sıfırlanma zamanları görünür kalır.

### Fixed
- macOS: recognize the official standalone Codex CLI installed through `~/.local/bin/codex`. Validate the command link, versioned package path, ownership and permissions before launching it.
- macOS: `~/.local/bin/codex` üzerinden kurulan resmî bağımsız Codex CLI tanınır. Başlatmadan önce komut bağlantısı, sürümlü paket yolu, sahiplik ve izinler doğrulanır.

- macOS: retain valid quota readings and skip invalid reset data when a provider returns malformed numbers.
- macOS: sağlayıcı hatalı sayısal değer döndürdüğünde geçerli kota ölçümleri korunur ve geçersiz sıfırlama verisi atlanır.

- macOS: use the temporary signing Keychain for Developer ID certificate-chain lookup, then restore the runner’s original search list.
- macOS: Developer ID sertifika zinciri için geçici Anahtar Zinciri kullanılır. İşlem sonunda runner’ın önceki arama listesi geri yüklenir.

### Security
- macOS: check access control lists (ACLs) on Codex and Claude executable paths, symlinks and parent directories, and reject grants that allow changing path entries, file contents or permissions.
- macOS: Codex ve Claude komut yollarında, sembolik bağlantılarda ve üst klasörlerde erişim denetim listeleri (ACL) kontrol edilir; yol girdilerini, dosya içeriğini veya izinleri değiştirmeye izin veren yetkiler reddedilir.

## Windows 2.5.0 (unpublished)

### Changed
- Windows: build and package with the supported .NET 10 LTS runtime.
- Windows: derleme ve paketleme, desteği süren .NET 10 LTS çalışma zamanını kullanır.

## [2.4.0] - 2026-10-27

### Added
- macOS and Windows: optional rolling seven-day usage recording, off by default,
  with a separate chart for each provider’s overall weekly quota, dated hover and keyboard
  inspection, and its own clear action. Mini charts and mobile snapshots are
  unchanged; only successful raw readings are stored locally and expire after
  seven days.
- macOS ve Windows: varsayılan olarak kapalı, sürekli kayan yedi günlük kullanım
  kaydı; sağlayıcı seçimi, genel haftalık kota, tarihli fare/klavye incelemesi ve bağımsız
  temizleme seçeneği olan ayrı grafik. Mini grafikler ve mobil görüntüler
  değişmez; sadece başarılı ham ölçümler yerel tutulur, yedi gün sonra elenir.

### Fixed
- Windows: preserve the inspected reading and keyboard focus during automatic
  provider rotation; keep the selected date when fresh history arrives.
- Windows: otomatik sağlayıcı geçişinde incelenen ölçüm ve klavye odağı korunur;
  yeni geçmiş geldiğinde seçilen tarih korunur.

## [2.3.6] - 2026-10-14

### Changed
- macOS: Finder's Get Info window now shows the copyright and license line
  (`Copyright © 2026 Ahmed Tuğra Kasem. MIT License.`).
- macOS: Finder'ın Bilgi Al penceresi artık telif hakkı ve lisans satırını
  gösteriyor (`Copyright © 2026 Ahmed Tuğra Kasem. MIT License.`).
- Windows: the app and installer version metadata carry the same copyright
  line instead of `UsageBar contributors`; the publisher name is unchanged.
- Windows: uygulama ve kurulum sürüm bilgisi `UsageBar contributors` yerine
  aynı telif hakkı satırını taşıyor; yayıncı adı değişmedi.

## [2.3.5] - 2026-10-14

### Changed
- macOS: the app's bundle identifier is now `com.akwnnwastaken.usagebar`
  (formerly `local.codex.usagebar`). On the first launch after updating,
  UsageBar copies its preferences — provider connections, settings and usage
  history — from the former identifier once, so nothing has to be set up
  again. The former preferences are left untouched. If **Launch at login** was
  on, check it after updating and turn it on again if needed.
- macOS: uygulamanın paket kimliği artık `com.akwnnwastaken.usagebar`
  (önceden `local.codex.usagebar`). Güncellemeden sonraki ilk açılışta UsageBar
  tercihlerini — sağlayıcı bağlantıları, ayarlar ve kullanım geçmişi — eski
  kimlikten bir kez kopyalar; hiçbir şeyi yeniden kurmak gerekmez. Eski
  tercihlere dokunulmaz. **Oturum açılışında başlat** açıksa güncellemeden
  sonra kontrol edin ve gerekirse yeniden açın.

### Documentation
- README: new "What UsageBar accesses" section listing, per platform, every
  command run, path checked, Keychain item, file, defaults domain and registry
  key involved.

### Notes
- **Windows 2.3.5 is a version-synchronization release.** Its behaviour is
  unchanged from 2.3.4; the bundle-identifier change and preference copy are
  macOS-only.
- **Windows 2.3.5 yalnızca sürüm eşitleme yayınıdır.** Davranışı 2.3.4 ile
  aynıdır; paket kimliği değişikliği ve tercih kopyalama yalnızca macOS içindir.

## [2.3.4] - 2026-10-09

### Changed
- macOS menu bar only: Claude Code and Codex prefer ordinary weekly below
  10% remaining, unless five-hour has strictly less remaining (ties select
  weekly). At 10% or above, the existing provider policy selects a non-weekly
  headline; when none is eligible, weekly is the fallback with its actual
  remaining percentage. Menu cards, history and phone/mobile snapshots keep
  their existing policy. Windows behaviour is unchanged.
- Yalnızca macOS menü çubuğu: Claude Code ve Codex, haftalık kalan %10'un
  altındaysa haftalığı seçer; beş saatlik kalan kesin olarak daha düşükse onu
  gösterir (eşitlikte haftalık). %10 ve üzerinde mevcut sağlayıcı kuralı
  haftalık dışı başlığı seçer; uygun başlık yoksa haftalık gerçek kalan
  yüzdesiyle gösterilir. Menü kartları, geçmiş ve telefon/mobil anlık
  görüntülerinin mevcut kuralı korunur. Windows davranışı değişmez.

### Notes
- **Windows 2.3.4 is a version-synchronization release.** Its behaviour is
  unchanged from 2.3.3; the weekly menu-bar change is macOS-only.
- **Windows 2.3.4 yalnızca sürüm eşitleme yayınıdır.** Davranışı 2.3.3 ile
  aynıdır; haftalık menü çubuğu değişikliği yalnızca macOS içindir.

## [2.3.3] - 2026-10-07

### Changed
- macOS releases are now built on GitHub's `macos-26` runner with Xcode 26.6
  (macOS 26.5 SDK, Swift 6.3) instead of `macos-15` / Xcode 16.4 (macOS 15.5
  SDK). UsageBar no longer runs in older-SDK compatibility mode on macOS 26 and
  later; it still supports macOS 13 and later. Features are unchanged from
  2.3.2, and Mobile Sync stays hidden.

### Notes
- **Windows 2.3.3 is a version-synchronization release.** It reports 2.3.3 so
  both platforms share one number; its behaviour is unchanged from 2.3.2.
- Test-only: the Tailscale runner lifetime tests no longer race shell start-up.

## [2.3.2] - 2026-10-07

### Changed
- macOS: **Mobile Sync is hidden in this release.** UsageBar shows no Mobile
  Sync menu, opens no listener, publishes no snapshot and runs no Tailscale
  command. The code and its tests remain, and an existing pairing stays in the
  Keychain, so it can return in a later release without pairing again.
- macOS: the signed-out Claude message now also points to the **Sign in to
  Claude…** button below it.

### Added
- macOS UsageBar works with only the Claude app installed. When no Claude Code
  CLI is found, it uses the Claude Code that the Claude app downloads for itself
  (newest version under `~/Library/Application Support/Claude/claude-code`),
  only if its app bundle has a valid Developer ID signature from Anthropic. An
  installed CLI is still preferred, so existing setups are unchanged.
- macOS: when Claude Code is signed out, a **Sign in to Claude…** item under
  the Claude card runs `claude auth login`, which opens the Anthropic sign-in
  page in the browser (no Terminal needed). UsageBar never handles the
  credentials; the run is bounded to five minutes and Claude refreshes when it
  ends. Turkish and English.

### Fixed
- macOS: multi-line status rows (for example the stale "last good data" line
  above a two-line sign-in message) are no longer clipped after two lines.
- macOS UsageBar now says when Claude Code is signed out instead of showing
  "Could not read Claude usage". A signed-out Claude Code answers `/usage` with
  only a cost summary, so when no usage can be read UsageBar checks
  `claude auth status --json` (reading only its `loggedIn` flag) and shows
  "Claude Code is not signed in — Run in Terminal: claude auth login" (Turkish
  and English).
- Windows UsageBar applies the same check through both the native and the WSL
  Claude Code adapters, so a signed-out Claude Code shows its existing sign-in
  guidance instead of "Could not read Claude usage".

## [2.3.1] - 2026-10-06

### Fixed
- macOS UsageBar now finds the Codex CLI that newer ChatGPT app builds bundle
  at `/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex`.
  This location is checked first; the earlier ChatGPT app location and the
  standalone Codex CLI locations are still checked afterwards, as before. The
  new location goes through the same executable trust checks as the others.

### Notes
- **Windows 2.3.1 is a version-synchronization release.** It reports 2.3.1 so
  both platforms share one number; its behaviour is unchanged from 2.3.0.

## [2.3.0] - 2026-09-23

### Added
- **UsageBar Mobile**, an iPhone companion, now lives in this repository. It is
  distributed as source that you build and sign with your own Apple account — a
  free Personal Team is enough — and there is no App Store listing and no
  generic `.ipa`. It shows the same remaining-usage numbers the Mac is showing,
  with Home Screen and Lock Screen widgets and Control Center controls.
- **Mobile Sync** in macOS UsageBar. The desktop app now serves its own
  display-filtered snapshot to a paired iPhone, so no separate Mac application
  is needed. It appears under the lower menu controls with its own status,
  **Enable Mobile Sync**, **Pair iPhone…** and **Revoke Paired iPhone**.
  It is **disabled by default**: until it is enabled UsageBar opens no listener,
  runs no Tailscale command and stores no mobile credential.
- **QR pairing.** The code in the QR is one-time and short-lived; it carries no
  long-lived credential, address or identity. The Mac stores only digests of the
  bearer and of the paired Tailscale identity, and every refusal is an identical
  generic `401`. Revoking on the Mac makes the phone forget the connection on its
  next fetch.
- **Private Tailscale transport.** The listener binds `127.0.0.1:18642` and
  nothing else, reached through a `tailscale serve` mapping you configure
  yourself. UsageBar never configures Tailscale — it may only read
  `tailscale status --json` — and Tailscale Funnel is never used. There is no
  cloud backend of any kind.

### Notes
- **Mobile Sync is off by default.** After upgrading, and until it is enabled,
  UsageBar opens no listener, runs no Tailscale command and stores no mobile
  credential.
- **Windows 2.3.0 is a version-synchronization release.** It reports 2.3.0 so
  both platforms share one number; its behaviour is unchanged from 2.2.0. The
  phone host is macOS only, and Windows cannot host UsageBar Mobile.
- The iPhone companion source in this repository is versioned separately and
  stays at **0.1.0** for this release. It is wire-compatible with UsageBar 2.3.0.
- Anyone who paired with the standalone **UsageBar Mobile Host 0.1.0** pairs once
  more. UsageBar uses its own preference and its own Keychain entry and migrates
  nothing from that separate application, deliberately. The iPhone app itself
  does not need rebuilding or reinstalling.

## [2.2.0] - 2026-09-21

### Changed
- The macOS menu opens in a compact form. Provider cards, connection actions
  and the usage information stay immediately visible at the top of the menu,
  with no separate header above them; the settings, provider management,
  language, launch-at-login, refresh, diagnostics and version rows sit behind
  a small chevron control below the provider area and expand inline when it is
  clicked. The section starts collapsed on each launch and keeps its state
  while the app runs.
- Two quick controls sit at the right end of the first provider card's title
  row: a **refresh** icon that runs the ordinary refresh for every eligible
  provider (unavailable while a refresh is in flight or when nothing is being
  collected, exactly like **Refresh now**), and a native **power** icon that
  replaces the bottom **Quit UsageBar** row and still quits the app. When no
  provider is connected the same controls appear on a small row above the
  connection actions.

## [2.1.1] - 2026-09-19

### Fixed
- Claude Code model-specific weekly limits reported by `/usage` (for example
  `Current week (Opus)` beside `Current week (all models)`) are now preserved
  and shown as their own detail row — **Weekly · Opus** / **Haftalık · Opus** —
  with their own history series instead of being silently dropped, on both
  macOS and Windows. The ordinary weekly row keeps meaning the all-models
  limit whatever order Claude prints the rows in, the menu-bar/tray value is
  unchanged (five-hour, then the all-models weekly), and existing history keys
  are untouched.

## [2.1.0] - 2026-09-17

### Added
- Each connected provider has a **Show details** toggle — macOS in the
  provider's management submenu beside **Collect usage**, Windows in Settings
  and in the tray menu. Hiding details collapses that provider's card to its
  heading: usage-window values, remaining percentages, reset times, history
  summaries and charts are not drawn. The provider stays connected, keeps
  collecting while collection is enabled, keeps recording history and keeps its
  cached readings, and it remains eligible for the menu-bar/tray value, the
  provider selector and auto-rotation. The paused marker and one concise
  operational issue line stay visible where they apply.
- Detail visibility is a separate preference from **Collect usage**; either can
  change without affecting the other. It is stored per provider, defaults to
  visible, persists across a restart, and is preserved by a disconnect and
  reconnect.

### Internal
- The macOS security acceptance gate and the Windows wiring tests pin the
  runtime decision sites (refresh planning, eligibility, status selection) and
  the provider identity behind each detail-visibility control, so a hidden
  provider cannot be folded into a collection or status decision.

## [2.0.1] - 2026-09-01

### Added
- Usage collection can be paused per provider without disconnecting it. Each
  connected provider has a **Collect usage** toggle — macOS in the provider's
  management row, Windows in Settings and in the tray menu. A paused provider
  stays connected and configured; nothing is re-authenticated to resume.
- The paused state persists across a restart, per provider.
- Detailed views on both platforms now show a window's reset instant as a local
  clock time beside the countdown that was already there —
  `Sıfırlama: 18:45 · 3sa 12dk` / `Resets: 6:45 PM · 3h 12m`. The menu-bar and
  tray summaries stay relative-only.
- Diagnostics report `connected` and `collecting` as separate facts, so a
  deliberately paused provider is no longer indistinguishable from a connected
  one that stopped producing data.

### Changed
- Resuming a provider collects immediately, or coalesces into exactly one
  follow-up when a refresh is already running.
- The menu-bar/tray value and auto-rotation follow the providers actually being
  collected. Pausing the selected provider falls through to another one **without
  rewriting the stored selection**, so resuming brings that choice straight back,
  and auto-rotation goes dormant rather than losing its preference.
- When every connected provider is paused, UsageBar says so — macOS keeps `%—`
  with a "Usage collection paused" tooltip and Windows gains an explicit paused
  tray state — instead of the misleading "Connect a provider first". Refresh
  controls are disabled while nothing is eligible.
- A paused provider is not presented as an active collection failure. Its
  retained error stays in the model untouched; only the presentation defers to
  the paused marker until a new reading says otherwise.
- Cached readings, displayed values and recorded history are retained while a
  provider is paused, under the unchanged 24-hour retention rules.

### Fixed
- A read still in flight can no longer change what is shown after its provider
  was paused, resumed, disconnected or reconnected. Each provider carries a
  generation counter captured at launch, so a stale answer is discarded whole —
  no cached reading, no freshness change, no measurement.
- Corrected a pre-existing defect where a fetch in flight during a disconnect
  could bring the removed provider back.
- The display-noise filter and the usage-history recorder now advance only from
  measurements a refresh newly accepted, never from the usage cache. Previously
  one provider's refresh could re-confirm a rise nobody measured again, and a
  provider that was not read could gain history samples it never produced.

## [2.0.0] - 2026-07-27

### Added
- Usage-history charts on macOS and Windows now support native hover inspection:
  the pointer snaps by timestamp to the nearest displayed recorded sample,
  displays its local time and remaining percentage, and draws a vertical guide
  and highlighted point. Leaving the chart restores the normal range/change
  summary. Values are never interpolated, and each graph has independent hover
  state.

### Fixed
- The Windows Codex JSON-RPC handshake now derives its client version from the
  authoritative application assembly version instead of retaining a stale
  1.9.0 fallback.

### Internal
- The security acceptance gate scans `Sources` for forbidden patterns with
  `grep` (POSIX-guaranteed) instead of `rg`, through a helper that fails closed
  on a scan error or a missing tool. The previous `if rg …; then` form silently
  passed whenever `rg` could not run, so those scans could be skipped entirely.
- Repaired the CHANGELOG comparison links: added the `[1.8.0]` and `[1.9.0]`
  definitions and pointed `[Unreleased]` at `v1.9.0`.

## [1.9.0] - 2026-07-24

### Added
- App icon (`UsageBar.icns`), shown in Finder, Get Info, and app lists.

### Changed
- The 24-hour history chart now restarts at each reset: it is drawn from the
  most recent reset onward (a large upward jump back toward ~100%), so each quota
  period is a distinct arc instead of one continuous line with reset markers.
  Once Claude's five-hour window resets, the chart starts over from ~100%. The
  label, start/end values, and net change describe the current window; recorded
  history stays full and raw.

## [1.8.0] - 2026-07-24

### Added
- The menu shows a disabled version row (`Version X.Y.Z (build N)`) above Quit,
  so the running version is visible without opening Finder → Get Info.

### Changed
- The menu-bar value now withholds any remaining-percentage rise below the reset
  threshold until it persists across several readings, not just exact +1 rounding
  jumps. This hides the Claude "stale server snapshot" rebound (e.g. remaining
  33% then 38%) that occurs when a freshly spawned reader gets a cached usage
  snapshot lagging the live value. Resets (a large jump back toward ~100%) still
  display immediately, and recorded history stays raw.

## [1.7.0] - 2026-07-24

### Added
- Provider disconnect: each connected provider has a "Disconnect" menu item.
  Disconnecting drops that provider's live usage and status selection, turns off
  auto-rotate when fewer than two providers remain, and keeps the usage history
  (use "Clear history" to remove it).

### Fixed
- Codex quota checks no longer crash (SIGABRT / exit 134) when a fetch is
  stopped: the process is now reaped before its termination status is read.
- A Codex fetch that hits its deadline is reported as `codex_timed_out` instead
  of `codex_command_failed` (the non-zero status came from UsageBar's own signal).
- Claude reset countdowns roll forward in the reset's own time zone, fixing
  off-by-one-day/hour errors when the Mac's time zone differs or the roll crosses
  a daylight-saving boundary.

### Internal
- Extracted the usage models, history models, summary selection, and the whole
  `UsageParser` into `UsageBarCore` (behavior-preserving); the XCTest suite grew
  from 15 to 27 cases. Added a pinned `macos-14` CI job, an explicit `swift test`
  step, and workflow timeouts.

## [1.6.0] - 2026-07-24

### Changed
- Claude usage is now read with `claude -p "/usage"` (plain-text print mode)
  instead of scraping the interactive `/usage` TUI. The reader no longer registers
  a session in Claude's history ("Recents"), consumes no model quota, and drops
  all of the terminal-scrape fragility (Enter/CR handling, the "login" banner
  false-positive, cursor-move space-collapse, and the pty height requirement).

### Added
- Selectable refresh interval (1, 2, or 5 minutes; default 5) in the menu.
- The menu refreshes when reopened with data older than 30 seconds (was 60).
- `--diagnose-claude-live` reports which windows carried a parsed reset time
  (`five-hour+reset,weekly+reset`), so a reset-parsing regression is visible.

### Fixed
- The menu-bar / menu percentage no longer flickers upward from an integer
  rounding boundary (e.g. 41 ↔ 42): a one-point rise is withheld until it
  persists across three readings. The recorded history stays raw.

### Removed
- The pty `/usage` scrape, the native `forkpty` launcher, and the `rate_limits`
  status-line reader (which never populated for an idle reader session).

## [1.5.3] - 2026-07-23

### Fixed
- Raised the reader's pseudo-terminal to 60 rows so the full `/usage` panel
  renders and the **weekly** "Resets" line is captured (at 24 rows it fell below
  the fold and the weekly reset was intermittent).

## [1.5.2] - 2026-07-23

### Fixed
- Submit `/usage` with a carriage return (`\r`); Claude Code 2.1.x no longer
  treats LF as Enter once its TUI is in raw mode.
- Do not treat the startup banner's "login" changelog text as a not-logged-in
  verdict; the state is decided only after the `/usage` attempts.
- Parse whole-hour reset times ("Resets 5pm", "Resets Jul 26 at 10pm") and
  re-insert separators lost to the panel's cursor-move spacing.

[Unreleased]: https://github.com/akwnnwastaken/UsageBar/compare/v2.4.0...HEAD
[2.4.0]: https://github.com/akwnnwastaken/UsageBar/compare/v2.3.6...v2.4.0
[2.3.6]: https://github.com/akwnnwastaken/UsageBar/compare/v2.3.5...v2.3.6
[2.3.5]: https://github.com/akwnnwastaken/UsageBar/compare/v2.3.4...v2.3.5
[2.3.4]: https://github.com/akwnnwastaken/UsageBar/compare/v2.3.3...v2.3.4
[2.3.3]: https://github.com/akwnnwastaken/UsageBar/compare/v2.3.2...v2.3.3
[2.3.2]: https://github.com/akwnnwastaken/UsageBar/compare/v2.3.1...v2.3.2
[2.3.1]: https://github.com/akwnnwastaken/UsageBar/compare/v2.3.0...v2.3.1
[2.3.0]: https://github.com/akwnnwastaken/UsageBar/compare/v2.2.0...v2.3.0
[2.2.0]: https://github.com/akwnnwastaken/UsageBar/compare/v2.1.1...v2.2.0
[2.1.1]: https://github.com/akwnnwastaken/UsageBar/compare/v2.1.0...v2.1.1
[2.1.0]: https://github.com/akwnnwastaken/UsageBar/compare/v2.0.1...v2.1.0
[2.0.1]: https://github.com/akwnnwastaken/UsageBar/compare/v2.0.0...v2.0.1
[2.0.0]: https://github.com/akwnnwastaken/UsageBar/compare/v1.9.0...v2.0.0
[1.9.0]: https://github.com/akwnnwastaken/UsageBar/compare/v1.8.0...v1.9.0
[1.8.0]: https://github.com/akwnnwastaken/UsageBar/compare/v1.7.0...v1.8.0
[1.7.0]: https://github.com/akwnnwastaken/UsageBar/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/akwnnwastaken/UsageBar/compare/v1.5.3...v1.6.0
[1.5.3]: https://github.com/akwnnwastaken/UsageBar/compare/v1.5.2...v1.5.3
[1.5.2]: https://github.com/akwnnwastaken/UsageBar/releases/tag/v1.5.2
