import AppKit
import Darwin
import Foundation
import Security
import ServiceManagement
import UsageBarCore
import UsageBarProcessLauncher

enum AppMetadata {
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "development"
    }

    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "development"
    }
}

struct Localizer {
    let language: AppLanguage

    private func pick(_ turkish: String, _ english: String) -> String {
        language == .turkish ? turkish : english
    }

    var usageTooltip: String { pick("Codex ve Claude Code kullanımı", "Codex and Claude Code usage") }
    var connectFirst: String { pick("Önce bir sağlayıcı bağlayın", "Connect a provider first") }
    var refreshing: String { pick("Yenileniyor…", "Refreshing…") }
    var noData: String { pick("Henüz veri yok", "No data yet") }
    var connectCodex: String { pick("Codex'e bağlan", "Connect Codex") }
    var connectClaude: String { pick("Claude Code'a bağlan", "Connect Claude Code") }
    var disconnectCodex: String { pick("Codex bağlantısını kaldır", "Disconnect Codex") }
    var disconnectClaude: String { pick("Claude Code bağlantısını kaldır", "Disconnect Claude Code") }
    /// The per-provider collection toggle. Unchecking it *is* the pause action,
    /// so there is no separate pause verb.
    var collectUsage: String { pick("Kullanımı topla", "Collect usage") }
    /// The per-provider presentation toggle. It hides the detailed body only —
    /// the provider keeps collecting, so this is never a second pause verb.
    var showDetails: String { pick("Ayrıntıları göster", "Show details") }
    /// Marks a provider that is still connected but not being collected.
    var paused: String { pick("Duraklatıldı", "Paused") }
    /// Shown instead of `connectFirst` when providers are connected but every
    /// one of them is paused — the user has nothing to connect, only to resume.
    var collectionPaused: String { pick("Kullanım toplama duraklatıldı", "Usage collection paused") }
    var refreshNow: String { pick("Şimdi yenile", "Refresh now") }
    var quit: String { pick("UsageBar'dan çık", "Quit UsageBar") }
    /// Accessibility label and tooltip of the icon-only disclosure control that
    /// reveals or hides the menu's settings and utility rows.
    var showControls: String { pick("Denetimleri göster", "Show controls") }
    var hideControls: String { pick("Denetimleri gizle", "Hide controls") }
    var showInMenuBar: String { pick("Üst çubukta göster", "Show in menu bar") }
    var languageTitle: String { pick("Dil", "Language") }
    var usageColorsTitle: String { pick("Kullanım renkleri", "Usage colors") }
    var usageColorsEnabled: String { pick("Renkleri kullan", "Use colors") }
    var menuBarAppearance: String { pick("Üst çubuk görünümü", "Menu bar appearance") }
    var showResetInMenuBar: String { pick("Sıfırlanma süresini göster", "Show reset countdown") }
    var automatic: String { pick("Otomatik", "Auto") }
    var usageHistoryTitle: String { pick("Kullanım geçmişi", "Usage history") }
    var showUsageHistory: String { pick("24 saatlik mini grafiği göster", "Show 24-hour mini chart") }
    var recordWeeklyHistory: String { pick("Son 7 günlük geçmişi kaydet", "Record rolling 7-day history") }
    var openWeeklyHistory: String { pick("7 günlük grafiği aç…", "Open 7-day chart…") }
    var weeklyHistoryTitle: String { pick("Haftalık kullanım", "Weekly usage") }
    var clearWeeklyHistory: String { pick("7 günlük geçmişi temizle", "Clear 7-day history") }
    var weeklyHistoryHelp: String {
        pick("Uygulama açıkken genel haftalık kotanın başarılı ölçümleri kaydedilir; 7 günden eskiler otomatik silinir. Sıfırlamalar dahildir.",
             "Successful overall weekly quota readings are recorded while the app runs; readings older than 7 days expire automatically. Resets are included.")
    }
    var weeklyHistoryEmpty: String {
        pick("Bu sağlayıcı için henüz haftalık kayıt yok. Kaydı açtıktan sonraki ölçümler burada görünecek.",
             "No weekly readings for this provider yet. Readings after you enable recording will appear here.")
    }
    var weeklyHistoryRecording: String { pick("Kaydediliyor", "Recording") }
    var weeklyHistoryPaused: String { pick("Kayıt kapalı", "Recording off") }
    var historyRemaining: String { pick("Haftalık kalan", "Weekly remaining") }
    var historyLocal: String { pick("Bu cihazda · Son 7 gün", "On this device · Last 7 days") }
    var historySeries: String { pick("Sağlayıcı", "Provider") }
    var historySample: String { pick("Kayıt seç (ok tuşları)", "Select reading (arrow keys)") }

    func historyDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: language == .turkish ? "tr_TR" : "en_US")
        formatter.dateFormat = language == .turkish ? "d MMM HH:mm" : "MMM d, h:mm a"
        return formatter.string(from: date)
    }

    var clearUsageHistory: String { pick("Mini grafik geçmişini temizle", "Clear mini-chart history") }
    var copyDiagnostics: String { pick("Tanılama özetini kopyala", "Copy diagnostics") }
    var launchAtLogin: String { pick("Mac açılışında başlat", "Launch at login") }
    var launchAtLoginShort: String { pick("Açılışta başlat", "Start at login") }
    var diagnosticsShort: String { pick("Tanılama", "Diagnostics") }
    var copied: String { pick("Kopyalandı", "Copied") }
    var copyDiagnosticsHelp: String {
        pick(
            "Hata bildirirken paylaşmak için tanılama özetini (sürüm, macOS, sağlayıcı durumu) panoya kopyalar",
            "Copies a diagnostics summary (version, macOS, provider status) to share when reporting a problem"
        )
    }
    var loginItemFailed: String { pick("Başlangıç ayarı değiştirilemedi", "Could not change login item") }
    var loginItemNeedsApproval: String { pick("onay gerekli", "approval required") }

    var fiveHours: String { pick("5 saat", "5 hours") }
    var weekly: String { pick("Haftalık", "Weekly") }

    func usageWindowLabel(_ window: UsageWindow, position: Int) -> String {
        switch window.kind {
        case .fiveHour:
            return fiveHours
        case .weekly:
            return weekly
        case .weeklyScoped(let scope):
            // Model names are proper nouns; only the "Weekly" part is localized.
            return "\(weekly) · \(UsageWindowKind.weeklyScopeDisplayName(scope))"
        case .duration(let minutes):
            let days = minutes / (24 * 60)
            let hours = (minutes % (24 * 60)) / 60
            let remainingMinutes = minutes % 60
            var parts: [String] = []
            if days > 0 { parts.append(pick("\(days) gün", "\(days) days")) }
            if hours > 0 { parts.append(pick("\(hours) saat", "\(hours) hours")) }
            if remainingMinutes > 0 { parts.append(pick("\(remainingMinutes) dk", "\(remainingMinutes) min")) }
            return parts.isEmpty ? pick("Kullanım penceresi", "Usage window") : parts.joined(separator: " ")
        case .unknown:
            return pick("Kullanım penceresi \(position + 1)", "Usage window \(position + 1)")
        }
    }

    func usageHistoryRange(_ duration: TimeInterval) -> String {
        if duration < 60 {
            return pick("İlk kayıt", "First sample")
        }

        let totalMinutes = Int(duration) / 60
        if totalMinutes < 60 {
            return pick("Son \(totalMinutes) dk", "Last \(totalMinutes)m")
        }

        let totalHours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if totalHours < 24 {
            let suffix = minutes > 0 ? pick(" \(minutes) dk", " \(minutes)m") : ""
            return pick("Son \(totalHours) sa", "Last \(totalHours)h") + suffix
        }

        let days = totalHours / 24
        let hours = totalHours % 24
        let suffix = hours > 0 ? pick(" \(hours) sa", " \(hours)h") : ""
        return pick("Son \(days) gün", "Last \(days)d") + suffix
    }

    func usageHistorySummary(_ model: UsageHistoryChartModel) -> String {
        guard let first = model.displaySamples.first, let last = model.displaySamples.last else { return noData }
        let firstPercent = language == .turkish
            ? "%\(first.remainingPercent)"
            : "\(first.remainingPercent)%"
        guard let delta = model.delta else {
            return pick("Başlangıç: \(firstPercent)", "Start: \(firstPercent)")
        }

        let lastPercent = language == .turkish
            ? "%\(last.remainingPercent)"
            : "\(last.remainingPercent)%"
        let signedDelta = delta > 0 ? "+\(delta)" : "\(delta)"
        return pick(
            "\(firstPercent) → \(lastPercent) · değişim \(signedDelta)",
            "\(firstPercent) → \(lastPercent) · change \(signedDelta)"
        )
    }

    /// Clock and reset wording lives in `UsageBarCore` so it can be asserted
    /// directly. The language remains the only input and the machine's own time
    /// zone is still used, so what the menu shows is unchanged.
    private var timeText: TimePresentation { TimePresentation(language: language) }

    /// Local time in the selected language's usual form: `19:22` in Turkish,
    /// `7:22 PM` in English.
    func localTime(_ date: Date) -> String {
        timeText.clock(date)
    }

    /// Replaces the history summary while the pointer hovers a recorded sample.
    func usageHistoryHover(recordedAt: Date, remainingPercent: Int) -> String {
        "\(localTime(recordedAt)) · \(remaining(remainingPercent))"
    }
    var codexNotFoundTitle: String { pick("Codex bulunamadı", "Codex not found") }
    var codexNotFoundMessage: String {
        pick(
            "Önce ChatGPT veya Codex komut satırı uygulamasını kurup hesabınıza giriş yapın.",
            "Install ChatGPT or the Codex CLI and sign in first."
        )
    }
    var codexUntrustedTitle: String { pick("Codex güvenli değil", "Codex is not trusted") }
    var codexUntrustedMessage: String {
        pick(
            "Codex çalıştırılabilir dosyasının sahibi, izinleri veya gerçek yolu güvenli bulunmadı. Codex'i resmi kaynaktan yeniden kurun.",
            "The Codex executable has an unsafe owner, permissions, or resolved path. Reinstall Codex from an official source."
        )
    }
    var claudeNotFoundTitle: String { pick("Claude Code bulunamadı", "Claude Code not found") }
    var claudeNotFoundMessage: String {
        pick(
            "Claude uygulamasını ya da Claude Code'u kurup hesabınıza giriş yapın.",
            "Install the Claude app or Claude Code and sign in first."
        )
    }
    var claudeSignIn: String { pick("Claude'a giriş yap…", "Sign in to Claude…") }
    var claudeSignInWaiting: String {
        pick("Tarayıcıda giriş bekleniyor…", "Waiting for sign-in in your browser…")
    }
    var claudeUntrustedTitle: String { pick("Claude Code güvenli değil", "Claude Code is not trusted") }
    var claudeUntrustedMessage: String {
        pick(
            "Claude Code çalıştırılabilir dosyasının sahibi, izinleri veya gerçek yolu güvenli bulunmadı. Claude Code'u resmi kaynaktan yeniden kurun.",
            "The Claude Code executable has an unsafe owner, permissions, or resolved path. Reinstall Claude Code from an official source."
        )
    }
    var connectClaudeTitle: String { pick("Claude Code'a bağlanılsın mı?", "Connect Claude Code?") }
    var connectClaudeMessage: String {
        pick(
            "UsageBar yalnızca Claude Code'un mevcut giriş durumunu ve yapılandırılmış kullanım sınırlarını izole bir oturumda okuyacak. macOS, Claude Code kimliği için Anahtar Zinciri izni sorabilir. Bu pencerede bir kez 'Her Zaman İzin Ver' seçilebilir. Disk, ağ diski, ekran, erişilebilirlik veya otomasyon izni gerekmez.",
            "UsageBar will read only Claude Code's current sign-in status and structured usage limits in an isolated session. macOS may request Keychain access for the Claude Code credential; you can choose 'Always Allow' once. Disk, network volume, screen recording, accessibility, and automation access are not required."
        )
    }
    var connect: String { pick("Bağlan", "Connect") }
    var cancel: String { pick("Vazgeç", "Cancel") }
    var ok: String { pick("Tamam", "OK") }

    func remaining(_ percent: Int) -> String {
        pick("%\(percent) kaldı", "\(percent)% remaining")
    }

    func remainingTooltip(provider: String, percent: Int) -> String {
        pick("\(provider): %\(percent) kaldı", "\(provider): \(percent)% remaining")
    }

    func waitingForUsage(provider: String) -> String {
        pick("\(provider) kullanım bilgisi bekleniyor", "Waiting for \(provider) usage")
    }

    func alertPresetTitle(_ preset: UsageAlertPreset) -> String {
        let name: String
        switch preset {
        case .late: name = pick("Geç", "Late")
        case .balanced: name = pick("Dengeli", "Balanced")
        case .early: name = pick("Erken", "Early")
        }
        return pick(
            "\(name) — turuncu %\(preset.warningThreshold), kırmızı %\(preset.criticalThreshold)",
            "\(name) — orange \(preset.warningThreshold)%, red \(preset.criticalThreshold)%"
        )
    }

    var refreshIntervalTitle: String {
        pick("Yenileme aralığı", "Refresh interval")
    }

    func refreshIntervalOption(_ interval: UsageRefreshInterval) -> String {
        let minutes = interval.minutes
        return pick(
            "\(minutes) dakika",
            minutes == 1 ? "1 minute" : "\(minutes) minutes"
        )
    }

    /// The detailed reset line — local clock time and countdown for the same
    /// instant — or `nil` when the window reports no reset at all.
    func resetDisplay(_ resetsAt: Date?, now: Date = Date()) -> String? {
        timeText.resetLine(resetsAt, now: now)
    }

    func lastUpdated(_ time: String) -> String {
        pick("Son güncelleme: \(time)", "Last updated: \(time)")
    }

    func appVersion(_ version: String, _ build: String) -> String {
        pick("Sürüm \(version) (yapı \(build))", "Version \(version) (build \(build))")
    }

    func staleData(lastSuccessfulTime: String, issue: ProviderIssue) -> String {
        pick(
            "Son iyi veri: \(lastSuccessfulTime)\n\(self.issue(issue))",
            "Last good data: \(lastSuccessfulTime)\n\(self.issue(issue))"
        )
    }

    func staleTooltip(provider: String, percent: Int) -> String {
        pick(
            "\(provider): %\(percent) kaldı (eski veri)",
            "\(provider): \(percent)% remaining (stale)"
        )
    }

    /// The countdown on its own. This is what the menu bar shows; the detailed
    /// menu uses `resetDisplay(_:now:)`, which adds the clock time.
    func relativeReset(_ date: Date, now: Date = Date()) -> String {
        timeText.relativeReset(date, now: now)
    }

    func issue(_ issue: ProviderIssue) -> String {
        switch issue {
        case .refreshing: return refreshing
        case .noData: return noData
        case .codexUsageUnavailable:
            return pick("Codex kullanım bilgisi alınamadı", "Could not retrieve Codex usage")
        case .codexLimitMissing:
            return pick("Codex kullanım sınırı bulunamadı", "Codex usage limit not found")
        case .codexNotFound:
            return codexNotFoundTitle
        case .codexUntrustedExecutable:
            return codexUntrustedTitle
        case .codexTimedOut:
            return pick("Codex yanıtı zaman aşımına uğradı", "Codex response timed out")
        case .codexEmptyResponse:
            return pick("Codex kullanım yanıtı boş", "Codex returned an empty usage response")
        case .codexIncompatible:
            return pick("Codex sürümü güvenli kullanım sorgusuyla uyumlu değil", "This Codex version is incompatible with the safe usage query")
        case .codexCommandFailed:
            return pick("Codex kullanım komutu başarısız oldu", "The Codex usage command failed")
        case .codexLaunchFailed(let reason):
            return pick("Codex başlatılamadı: \(reason)", "Could not start Codex: \(reason)")
        case .claudeNotFound:
            return claudeNotFoundTitle
        case .claudeUntrustedExecutable:
            return claudeUntrustedTitle
        case .claudeNotLoggedIn:
            return pick(
                "Claude Code'a giriş yapılmamış\nTerminal'de çalıştırın: claude auth login\nya da aşağıdan Claude'a giriş yapın",
                "Claude Code is not signed in\nRun in Terminal: claude auth login\nor use the Sign in to Claude button"
            )
        case .claudeUsageUnreadable:
            return pick("Claude kullanım yüzdesi okunamadı", "Could not read Claude usage")
        case .claudeUsageTimedOut:
            return pick("Claude kullanım sorgusu zaman aşımına uğradı", "Claude usage query timed out")
        case .claudeLaunchFailed(let reason):
            return pick("Claude Code başlatılamadı: \(reason)", "Could not start Claude Code: \(reason)")
        case .outputTooLarge(let provider):
            return pick("\(provider) çok fazla çıktı üretti", "\(provider) produced too much output")
        }
    }
}

enum ExecutableLookup {
    case found(String)
    case untrusted
    case missing

    var path: String? {
        guard case .found(let path) = self else { return nil }
        return path
    }
}

enum ExecutableLocator {
    private struct Candidate {
        let path: String
        let allowedRoot: String
        /// When set, the executable's enclosing app bundle must also carry a
        /// valid Developer ID signature from this team.
        var requiredTeam: String? = nil
    }

    static func codex() -> ExecutableLookup {
        let system = firstTrusted([
            Candidate(
                path: "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex",
                allowedRoot: "/Applications/ChatGPT.app"
            ),
            Candidate(
                path: "/Applications/ChatGPT.app/Contents/Resources/codex",
                allowedRoot: "/Applications/ChatGPT.app"
            ),
            Candidate(path: "/opt/homebrew/bin/codex", allowedRoot: "/opt/homebrew"),
            Candidate(path: "/usr/local/bin/codex", allowedRoot: "/usr/local")
        ])
        if case .found = system { return system }
        let local = localCodex(in: NSHomeDirectory())
        if case .missing = local { return system }
        return local
    }

    static func localCodex(in home: String) -> ExecutableLookup {
        let local = home + "/.local"
        let command = local + "/bin/codex"
        if let path = standaloneCodex(command: command, home: home) {
            return .found(path)
        }
        return firstTrusted([Candidate(path: command, allowedRoot: local)])
    }

    private static func standaloneCodex(command: String, home: String) -> String? {
        let files = FileManager.default
        let codexHome = home + "/.codex"
        let packages = codexHome + "/packages"
        let standalone = packages + "/standalone"
        let releases = standalone + "/releases"
        let current = standalone + "/current"
        let executableSuffix = "/bin/codex"

        func ownedItem(_ path: String, type: FileAttributeType, writableMask: Int = 0o022) -> Bool {
            guard
                let attributes = try? files.attributesOfItem(atPath: path),
                attributes[.type] as? FileAttributeType == type,
                let owner = attributes[.ownerAccountID] as? NSNumber,
                owner.uint32Value == 0 || owner.uint32Value == getuid(),
                let mode = attributes[.posixPermissions] as? NSNumber
            else { return false }
            return mode.intValue & writableMask == 0
        }

        // The installer owns only the command and current symlinks. Every
        // directory leading to the selected release must be a real directory.
        guard
            [home, home + "/.local", home + "/.local/bin", codexHome, packages, standalone, releases]
                .allSatisfy({ ownedItem($0, type: .typeDirectory) }),
            ownedItem(command, type: .typeSymbolicLink, writableMask: 0),
            hasTrustedACLs(along: command),
            let destination = try? files.destinationOfSymbolicLink(atPath: command)
        else { return nil }

        let release: String
        if destination == current + executableSuffix {
            guard
                ownedItem(current, type: .typeSymbolicLink, writableMask: 0),
                hasTrustedACL(at: current),
                let target = try? files.destinationOfSymbolicLink(atPath: current)
            else { return nil }
            release = target.hasPrefix("/") ? target : standalone + "/" + target
        } else {
            guard destination.hasSuffix(executableSuffix) else { return nil }
            release = String(destination.dropLast(executableSuffix.count))
        }

        let prefix = releases + "/"
        guard release.hasPrefix(prefix) else { return nil }
        let version = String(release.dropFirst(prefix.count))
        guard
            version.range(
                of: #"\A[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?-aarch64-apple-darwin\z"#,
                options: .regularExpression
            ) != nil,
            ownedItem(release, type: .typeDirectory),
            ownedItem(release + "/bin", type: .typeDirectory),
            ownedItem(release + executableSuffix, type: .typeRegular)
        else { return nil }
        return trustedExecutable(at: release + executableSuffix, allowedRoot: releases)
    }

    static func claude() -> ExecutableLookup {
        firstTrusted([
            Candidate(path: "/opt/homebrew/bin/claude", allowedRoot: "/opt/homebrew"),
            Candidate(path: "/usr/local/bin/claude", allowedRoot: "/usr/local"),
            Candidate(
                path: NSString(string: "~/.claude/bin/claude").expandingTildeInPath,
                allowedRoot: NSString(string: "~/.claude").expandingTildeInPath
            ),
            Candidate(
                path: NSString(string: "~/.claude/local/claude").expandingTildeInPath,
                allowedRoot: NSString(string: "~/.claude").expandingTildeInPath
            ),
            Candidate(
                path: NSString(string: "~/.local/bin/claude").expandingTildeInPath,
                allowedRoot: NSString(string: "~/.local").expandingTildeInPath
            )
        ] + claudeDesktopCandidates())
    }

    /// The Claude Code that Claude.app downloads for itself, so UsageBar works
    /// with only the Claude app installed. It comes after every standalone CLI,
    /// so an existing terminal setup keeps being used exactly as before.
    private static func claudeDesktopCandidates() -> [Candidate] {
        let fileManager = FileManager.default
        let root = NSString(
            string: "~/Library/Application Support/Claude/claude-code"
        ).expandingTildeInPath
        guard
            let versions = try? fileManager.contentsOfDirectory(atPath: root),
            let newest = ClaudeDesktopBundle.newestVersion(in: versions),
            let builds = try? fileManager.contentsOfDirectory(atPath: root + "/" + newest)
        else { return [] }
        return builds
            .filter { !$0.hasPrefix(".") }
            .sorted()
            .map { build in
                Candidate(
                    path: "\(root)/\(newest)/\(build)/claude.app/Contents/MacOS/claude",
                    allowedRoot: root,
                    requiredTeam: ClaudeDesktopBundle.teamIdentifier
                )
            }
    }

    private static func firstTrusted(_ candidates: [Candidate]) -> ExecutableLookup {
        var rejectedCandidate = false
        for candidate in candidates where FileManager.default.fileExists(atPath: candidate.path) {
            if let trustedPath = trustedExecutable(
                at: candidate.path,
                allowedRoot: candidate.allowedRoot
            ), candidate.requiredTeam.map({ isSigned(appContaining: trustedPath, byTeam: $0) }) ?? true {
                return .found(trustedPath)
            }
            rejectedCandidate = true
        }
        return rejectedCandidate ? .untrusted : .missing
    }

    /// Validates the app bundle that contains `executablePath`
    /// (`…/name.app/Contents/MacOS/name`) against a Developer ID requirement for
    /// `team`. The location is user-writable, so ownership checks alone are not
    /// enough to trust it.
    private static func isSigned(appContaining executablePath: String, byTeam team: String) -> Bool {
        let bundle = URL(fileURLWithPath: executablePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        guard bundle.pathExtension == "app" else { return false }

        var code: SecStaticCode?
        var requirement: SecRequirement?
        let text = "anchor apple generic and certificate leaf[subject.OU] = \"\(team)\""
        guard
            SecStaticCodeCreateWithPath(bundle as CFURL, [], &code) == errSecSuccess,
            let code,
            SecRequirementCreateWithString(text as CFString, [], &requirement) == errSecSuccess,
            let requirement
        else { return false }
        let flags = SecCSFlags(rawValue: kSecCSCheckAllArchitectures | kSecCSStrictValidate)
        return SecStaticCodeCheckValidity(code, flags, requirement) == errSecSuccess
    }

    static func trustedExecutable(at path: String, allowedRoot: String) -> String? {
        let fileManager = FileManager.default
        let resolvedPath = URL(fileURLWithPath: path)
            .standardizedFileURL
            .resolvingSymlinksInPath()
            .path
        let resolvedRoot = URL(fileURLWithPath: allowedRoot)
            .standardizedFileURL
            .resolvingSymlinksInPath()
            .path
        guard resolvedPath == resolvedRoot || resolvedPath.hasPrefix(resolvedRoot + "/") else {
            return nil
        }
        guard fileManager.isExecutableFile(atPath: resolvedPath) else { return nil }
        guard
            let attributes = try? fileManager.attributesOfItem(atPath: resolvedPath),
            attributes[.type] as? FileAttributeType == .typeRegular,
            let owner = attributes[.ownerAccountID] as? NSNumber,
            owner.int32Value == 0 || owner.int32Value == getuid(),
            let permissions = attributes[.posixPermissions] as? NSNumber,
            permissions.intValue & 0o022 == 0
        else { return nil }

        var directory = URL(fileURLWithPath: resolvedPath).deletingLastPathComponent()
        let rootURL = URL(fileURLWithPath: resolvedRoot)
        while directory.path.hasPrefix(resolvedRoot) {
            guard
                let directoryAttributes = try? fileManager.attributesOfItem(atPath: directory.path),
                let directoryPermissions = directoryAttributes[.posixPermissions] as? NSNumber,
                directoryPermissions.intValue & 0o002 == 0
            else { return nil }
            if directory.path == rootURL.path { break }
            let parent = directory.deletingLastPathComponent()
            guard parent.path != directory.path else { return nil }
            directory = parent
        }
        guard
            hasTrustedACLs(along: resolvedPath),
            path == resolvedPath || hasTrustedACLs(along: path)
        else { return nil }
        return resolvedPath
    }

    private static func hasTrustedACLs(along path: String) -> Bool {
        var item = path
        while hasTrustedACL(at: item) {
            if item == "/" { return true }
            item = (item as NSString).deletingLastPathComponent
        }
        return false
    }

    private static let mutationACLMask: acl_permset_mask_t = [
        ACL_WRITE_DATA, ACL_APPEND_DATA, ACL_DELETE, ACL_DELETE_CHILD,
        ACL_WRITE_ATTRIBUTES, ACL_WRITE_EXTATTRIBUTES, ACL_WRITE_SECURITY, ACL_CHANGE_OWNER
    ].reduce(0) { $0 | acl_permset_mask_t($1.rawValue) }

    private static func hasTrustedACL(at path: String) -> Bool {
        guard let security = filesec_init() else { return false }
        defer { filesec_free(security) }
        var metadata = stat()
        guard lstatx_np(path, &metadata, security) == 0 else { return false }
        var acl: acl_t?
        guard filesec_get_property(security, FILESEC_ACL, &acl) == 0 else {
            return errno == ENOENT
        }
        guard let acl else { return false }
        defer { acl_free(UnsafeMutableRawPointer(acl)) }

        // Treat write grants as unsafe without relying on local or directory-service group membership.
        var entry: acl_entry_t?
        var index = ACL_FIRST_ENTRY
        while acl_get_entry(acl, Int32(index.rawValue), &entry) == 0 {
            index = ACL_NEXT_ENTRY
            var tag = ACL_UNDEFINED_TAG
            guard acl_get_tag_type(entry, &tag) == 0 else { return false }
            if tag == ACL_EXTENDED_DENY { continue }
            var mask: acl_permset_mask_t = 0
            guard
                tag == ACL_EXTENDED_ALLOW,
                acl_get_permset_mask_np(entry, &mask) == 0,
                mask & mutationACLMask == 0
            else { return false }
        }
        // Darwin reports end of ACL entries as EINVAL.
        return errno == EINVAL
    }
}

/// Keeps provider CLIs away from the folder that UsageBar was launched from.
/// In particular, Claude Code normally discovers project files, hooks, MCP
/// servers and integrations from its current directory. That discovery can
/// make macOS attribute unrelated Desktop/Documents/network-volume access to
/// UsageBar. Quota checks only need the user's local login, so they run from a
/// private temporary directory with a deliberately small environment.
private enum ProviderProcessContext {
    static let environment: [String: String] = {
        let inherited = ProcessInfo.processInfo.environment
        var value: [String: String] = [
            "HOME": NSHomeDirectory(),
            "PATH": [
                "/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin",
                "/usr/sbin", "/sbin"
            ].joined(separator: ":"),
            "TERM": "xterm-256color",
            "TMPDIR": FileManager.default.temporaryDirectory.path
        ]
        for key in ["USER", "LOGNAME", "LANG", "LC_ALL", "LC_CTYPE"] {
            if let inheritedValue = inherited[key] {
                value[key] = inheritedValue
            }
        }
        return value
    }()

    static func prepare(_ process: Process) throws -> URL {
        let template = FileManager.default.temporaryDirectory
            .appendingPathComponent("com.akwnnwastaken.usagebar.XXXXXXXX")
        var path = template.path.utf8CString
        let directory = try path.withUnsafeMutableBufferPointer { buffer -> URL in
            guard let base = buffer.baseAddress, let created = mkdtemp(base) else {
                throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
            }
            return URL(fileURLWithPath: String(cString: created), isDirectory: true)
        }
        process.currentDirectoryURL = directory
        process.environment = environment
        return directory
    }
}

private enum ProviderProcessLauncher {
    static func configure(
        _ process: Process,
        executable: String,
        arguments: [String]
    ) {
        let launcher = Bundle.main.executableURL?.path
            ?? ProcessInfo.processInfo.arguments[0]
        process.executableURL = URL(fileURLWithPath: launcher)
        process.arguments = ["--process-group-launcher", executable] + arguments
    }
}

private enum ProviderProcessLimits {
    static let maxOutputBytes = 2 * 1_024 * 1_024
    private static let terminationGrace: TimeInterval = 1

    static func stop(_ process: Process) {
        let processIdentifier = process.processIdentifier
        guard processIdentifier > 0 else { return }
        stop(processIdentifier: processIdentifier)
        if process.isRunning {
            Darwin.kill(processIdentifier, SIGKILL)
        }
        // Reap the child so a later `terminationStatus` read is safe. Without
        // this, reading `terminationStatus` before Foundation observes the exit
        // traps (SIGABRT, exit 134). The process group was already signalled, so
        // this returns promptly. Runs on a background queue, never the UI thread.
        process.waitUntilExit()
    }

    static func stop(processIdentifier: pid_t) {
        guard processIdentifier > 0 else { return }
        Darwin.kill(-processIdentifier, SIGTERM)
        let deadline = Date().addingTimeInterval(terminationGrace)
        while processGroupExists(processIdentifier), Date() < deadline {
            Thread.sleep(forTimeInterval: 0.02)
        }
        if processGroupExists(processIdentifier) {
            Darwin.kill(-processIdentifier, SIGKILL)
        }
    }

    private static func processGroupExists(_ processIdentifier: pid_t) -> Bool {
        if Darwin.kill(-processIdentifier, 0) == 0 { return true }
        return errno != ESRCH
    }
}

private final class BoundedDataCapture {
    private let limit: Int
    private let lock = NSLock()
    private var data = Data()
    private var exceeded = false

    init(limit: Int) {
        self.limit = max(0, limit)
    }

    @discardableResult
    func append(_ chunk: Data) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard !chunk.isEmpty else { return !exceeded }

        let remaining = max(0, limit - data.count)
        if chunk.count > remaining {
            data.append(chunk.prefix(remaining))
            exceeded = true
        } else {
            data.append(chunk)
        }
        return !exceeded
    }

    func snapshot() -> (data: Data, exceeded: Bool) {
        lock.lock()
        defer { lock.unlock() }
        return (data, exceeded)
    }
}

private enum PipeDrainer {
    static func start(
        _ pipe: Pipe,
        capture: BoundedDataCapture,
        dataAvailable: DispatchSemaphore? = nil
    ) -> DispatchGroup {
        start(
            pipe.fileHandleForReading,
            capture: capture,
            dataAvailable: dataAvailable
        )
    }

    static func start(
        _ fileHandle: FileHandle,
        capture: BoundedDataCapture,
        dataAvailable: DispatchSemaphore? = nil
    ) -> DispatchGroup {
        let group = DispatchGroup()
        group.enter()
        DispatchQueue.global(qos: .utility).async {
            defer { group.leave() }
            while true {
                do {
                    guard
                        let chunk = try fileHandle.read(upToCount: 16 * 1_024),
                        !chunk.isEmpty
                    else { return }
                    capture.append(chunk)
                    dataAvailable?.signal()
                } catch {
                    return
                }
            }
        }
        return group
    }
}

final class CodexUsageFetcher {
    private static let responseTimeout: TimeInterval = 15

    /// The exact bytes UsageBar writes to the Codex app server, announcing the
    /// running application's version. Kept as a single production entry point so
    /// the packaged `--self-test` can inspect what the app really sends: the
    /// announced version must follow `AppMetadata` — and therefore `Info.plist` —
    /// never a literal that a release bump would leave stale.
    static var handshakePayload: String {
        CodexHandshake.requestPayload(appVersion: AppMetadata.version)
    }

    func fetch(completion: @escaping (ProviderUsage) -> Void) {
        DispatchQueue.global(qos: .utility).async {
            let executable: String
            switch ExecutableLocator.codex() {
            case .found(let path):
                executable = path
            case .untrusted:
                completion(.unavailable("Codex", .codexUntrustedExecutable))
                return
            case .missing:
                completion(.unavailable("Codex", .codexNotFound))
                return
            }

            let process = Process()
            let input = Pipe()
            let output = Pipe()
            let errors = Pipe()
            // UsageBar only needs the account quota RPC. Disabling unrelated
            // app/plugin features avoids background catalog scans and their
            // associated file/network access.
            ProviderProcessLauncher.configure(process, executable: executable, arguments: [
                "app-server", "--stdio",
                "--disable", "apps",
                "--disable", "plugins",
                "--disable", "remote_plugin",
                "--disable", "plugin_sharing"
            ])
            process.standardInput = input
            process.standardOutput = output
            process.standardError = errors
            do {
                let directory = try ProviderProcessContext.prepare(process)
                defer { try? FileManager.default.removeItem(at: directory) }
                try process.run()
                let captured = BoundedDataCapture(limit: ProviderProcessLimits.maxOutputBytes)
                let errorCapture = BoundedDataCapture(limit: 64 * 1_024)
                let dataAvailable = DispatchSemaphore(value: 0)
                let outputDrainer = PipeDrainer.start(
                    output,
                    capture: captured,
                    dataAvailable: dataAvailable
                )
                let errorDrainer = PipeDrainer.start(errors, capture: errorCapture)
                let messages = Self.handshakePayload
                try? input.fileHandleForWriting.write(contentsOf: Data(messages.utf8))

                let deadline = Date().addingTimeInterval(Self.responseTimeout)
                var parsedUsage: ProviderUsage?
                var didTimeout = false
                while true {
                    if Date() >= deadline { didTimeout = true; break }
                    let snapshot = captured.snapshot()
                    if snapshot.exceeded { break }
                    parsedUsage = Self.response(from: snapshot.data)
                    if parsedUsage != nil || !process.isRunning { break }
                    _ = dataAvailable.wait(timeout: .now() + .milliseconds(100))
                }

                input.fileHandleForWriting.closeFile()
                // stop() reaps the process, so `terminationStatus` below is safe.
                ProviderProcessLimits.stop(process)
                _ = outputDrainer.wait(timeout: .now() + .seconds(1))
                _ = errorDrainer.wait(timeout: .now() + .seconds(1))

                let finalSnapshot = captured.snapshot()
                let final = parsedUsage ?? Self.response(from: finalSnapshot.data)
                let outcome = CodexFetchOutcome.classify(
                    hasUsage: final != nil,
                    outputExceeded: finalSnapshot.exceeded || errorCapture.snapshot().exceeded,
                    incompatible: Self.isIncompatible(errorCapture.snapshot().data),
                    didTimeout: didTimeout,
                    terminationStatus: process.terminationStatus
                )
                switch outcome {
                case .usage:
                    completion(final ?? .unavailable("Codex", .codexEmptyResponse))
                case .outputTooLarge:
                    completion(.unavailable("Codex", .outputTooLarge("Codex")))
                case .incompatible:
                    completion(.unavailable("Codex", .codexIncompatible))
                case .timedOut:
                    completion(.unavailable("Codex", .codexTimedOut))
                case .commandFailed:
                    completion(.unavailable("Codex", .codexCommandFailed))
                case .emptyResponse:
                    completion(.unavailable("Codex", .codexEmptyResponse))
                }
            } catch {
                ProviderProcessLimits.stop(process)
                completion(.unavailable("Codex", .codexLaunchFailed(error.localizedDescription)))
            }
        }
    }

    private static func response(from data: Data) -> ProviderUsage? {
        for line in data.split(separator: 0x0A) {
            if let usage = UsageParser.codexResponse(from: Data(line)) { return usage }
        }
        return nil
    }

    private static func isIncompatible(_ errorData: Data) -> Bool {
        let message = String(decoding: errorData, as: UTF8.self).lowercased()
        let mentionsDisabledFlag = message.contains("--disable")
        let signalsUnknownOption = message.contains("unexpected argument")
            || message.contains("unknown option")
            || message.contains("unrecognized option")
        return mentionsDisabledFlag && signalsUnknownOption
    }

}

final class ClaudeUsageFetcher {
    private static let usageTimeout: TimeInterval = 15

    func fetch(completion: @escaping (ProviderUsage) -> Void) {
        DispatchQueue.global(qos: .utility).async {
            let executable: String
            switch ExecutableLocator.claude() {
            case .found(let path):
                executable = path
            case .untrusted:
                completion(.unavailable("Claude Code", .claudeUntrustedExecutable))
                return
            case .missing:
                completion(.unavailable("Claude Code", .claudeNotFound))
                return
            }

            let process = Process()
            let output = Pipe()
            let errors = Pipe()
            // Read usage non-interactively with `-p /usage`. Print mode prints
            // the usage summary as plain text and exits; with
            // --no-session-persistence it registers no session (so it leaves no
            // Claude "Recents" entry) and writes no transcript. `/usage` is a
            // local slash command, so it does not consume model quota. The
            // isolation flags keep project settings, hooks, Chrome, MCP and
            // tools out of the quota check while leaving local auth available.
            ProviderProcessLauncher.configure(process, executable: executable, arguments: [
                "-p", "/usage",
                "--no-session-persistence",
                "--setting-sources", "",
                "--no-chrome",
                "--strict-mcp-config",
                "--tools", ""
            ])
            process.standardInput = FileHandle.nullDevice
            process.standardOutput = output
            process.standardError = errors
            do {
                let directory = try ProviderProcessContext.prepare(process)
                defer { try? FileManager.default.removeItem(at: directory) }
                try process.run()
                let captured = BoundedDataCapture(limit: ProviderProcessLimits.maxOutputBytes)
                let errorCapture = BoundedDataCapture(limit: 64 * 1_024)
                let dataAvailable = DispatchSemaphore(value: 0)
                let outputDrainer = PipeDrainer.start(
                    output,
                    capture: captured,
                    dataAvailable: dataAvailable
                )
                let errorDrainer = PipeDrainer.start(errors, capture: errorCapture)

                // Print mode emits its whole output then exits, so wait for the
                // process to finish (bounded by the deadline) and parse the
                // complete text once. This avoids accepting a partially-written
                // line that would drop the weekly window.
                let deadline = Date().addingTimeInterval(Self.usageTimeout)
                while process.isRunning && Date() < deadline {
                    if captured.snapshot().exceeded { break }
                    _ = dataAvailable.wait(timeout: .now() + .milliseconds(100))
                }

                ProviderProcessLimits.stop(process)
                _ = outputDrainer.wait(timeout: .now() + .seconds(1))
                _ = errorDrainer.wait(timeout: .now() + .seconds(1))

                let snapshot = captured.snapshot()
                guard !snapshot.exceeded else {
                    completion(.unavailable("Claude Code", .outputTooLarge("Claude Code")))
                    return
                }
                let finalText = String(decoding: snapshot.data, as: UTF8.self)
                let final = UsageParser.claudePrintUsage(finalText)
                if final.error == nil {
                    completion(final)
                } else if case .claudeNotLoggedIn? = final.error {
                    completion(.unavailable("Claude Code", .claudeNotLoggedIn))
                } else if Date() >= deadline {
                    completion(.unavailable("Claude Code", .claudeUsageTimedOut))
                } else if Self.isSignedOut(executable: executable) {
                    completion(.unavailable("Claude Code", .claudeNotLoggedIn))
                } else {
                    completion(.unavailable("Claude Code", .claudeUsageUnreadable))
                }
            } catch {
                ProviderProcessLimits.stop(process)
                completion(.unavailable("Claude Code", .claudeLaunchFailed(error.localizedDescription)))
            }
        }
    }

    private static let authStatusTimeout: TimeInterval = 5

    /// A signed-out Claude Code answers `/usage` with only a cost summary and no
    /// login wording, so an unreadable result is checked against
    /// `claude auth status --json`. Only its `loggedIn` flag is read; the output
    /// is discarded. Any failure here means "unknown", never "signed out".
    private static func isSignedOut(executable: String) -> Bool {
        let process = Process()
        let output = Pipe()
        let errors = Pipe()
        ProviderProcessLauncher.configure(process, executable: executable, arguments: [
            "auth", "status", "--json"
        ])
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = output
        process.standardError = errors
        guard let directory = try? ProviderProcessContext.prepare(process) else { return false }
        defer { try? FileManager.default.removeItem(at: directory) }

        do {
            try process.run()
        } catch {
            ProviderProcessLimits.stop(process)
            return false
        }
        let captured = BoundedDataCapture(limit: ProviderProcessLimits.maxOutputBytes)
        let errorCapture = BoundedDataCapture(limit: 64 * 1_024)
        let dataAvailable = DispatchSemaphore(value: 0)
        let outputDrainer = PipeDrainer.start(output, capture: captured, dataAvailable: dataAvailable)
        let errorDrainer = PipeDrainer.start(errors, capture: errorCapture)

        let deadline = Date().addingTimeInterval(authStatusTimeout)
        while process.isRunning && Date() < deadline {
            if captured.snapshot().exceeded { break }
            _ = dataAvailable.wait(timeout: .now() + .milliseconds(100))
        }

        ProviderProcessLimits.stop(process)
        _ = outputDrainer.wait(timeout: .now() + .seconds(1))
        _ = errorDrainer.wait(timeout: .now() + .seconds(1))

        let snapshot = captured.snapshot()
        guard !snapshot.exceeded else { return false }
        return UsageParser.claudeAuthSignedIn(snapshot.data) == false
    }

}

/// Runs `claude auth login` so Claude Code can be signed in without Terminal.
/// Claude Code opens the Anthropic sign-in page in the default browser and
/// finishes on its own once the browser hands the result back; UsageBar never
/// sees a credential. The output is drained and discarded.
final class ClaudeSignIn {
    /// Long enough to sign in by hand in the browser, but finite.
    private static let timeout: TimeInterval = 300

    private let lock = NSLock()
    private var running = false
    private var processIdentifier: pid_t = 0

    var isRunning: Bool {
        lock.lock()
        defer { lock.unlock() }
        return running
    }

    /// Starts one sign-in; `completion` runs on the main queue when it ends,
    /// however it ends. A second call while one is pending does nothing.
    func start(completion: @escaping () -> Void) {
        lock.lock()
        guard !running else {
            lock.unlock()
            return
        }
        running = true
        lock.unlock()

        DispatchQueue.global(qos: .userInitiated).async {
            defer {
                self.lock.lock()
                self.running = false
                self.processIdentifier = 0
                self.lock.unlock()
                DispatchQueue.main.async(execute: completion)
            }
            guard case .found(let executable) = ExecutableLocator.claude() else { return }

            let process = Process()
            let output = Pipe()
            let errors = Pipe()
            ProviderProcessLauncher.configure(process, executable: executable, arguments: [
                "auth", "login", "--claudeai"
            ])
            process.standardInput = FileHandle.nullDevice
            process.standardOutput = output
            process.standardError = errors
            guard let directory = try? ProviderProcessContext.prepare(process) else { return }
            defer { try? FileManager.default.removeItem(at: directory) }

            do {
                try process.run()
            } catch {
                ProviderProcessLimits.stop(process)
                return
            }
            self.lock.lock()
            self.processIdentifier = process.processIdentifier
            self.lock.unlock()

            let captured = BoundedDataCapture(limit: ProviderProcessLimits.maxOutputBytes)
            let errorCapture = BoundedDataCapture(limit: 64 * 1_024)
            let outputDrainer = PipeDrainer.start(output, capture: captured)
            let errorDrainer = PipeDrainer.start(errors, capture: errorCapture)

            let deadline = Date().addingTimeInterval(Self.timeout)
            while process.isRunning && Date() < deadline {
                if captured.snapshot().exceeded { break }
                Thread.sleep(forTimeInterval: 0.25)
            }
            ProviderProcessLimits.stop(process)
            _ = outputDrainer.wait(timeout: .now() + .seconds(1))
            _ = errorDrainer.wait(timeout: .now() + .seconds(1))
        }
    }

    /// Stops a pending sign-in, e.g. when UsageBar quits.
    func cancel() {
        lock.lock()
        let identifier = processIdentifier
        lock.unlock()
        ProviderProcessLimits.stop(processIdentifier: identifier)
    }
}

final class UsageSparklineView: NSView {
    private let model: UsageHistoryChartModel
    /// The one place chart coordinates are computed. Keeping it in UsageBarCore
    /// means the drawing and the hover selection cannot drift apart, and both
    /// can be tested without AppKit.
    private let geometry: UsageHistoryChartGeometry
    private let lineColor: NSColor
    private let isWeeklyChart: Bool
    private var trackingArea: NSTrackingArea?
    private var hoveredSample: UsageHistorySample?

    /// Reports the sample the pointer snapped to, or `nil` when the pointer
    /// leaves the chart. Assigned after construction so the menu row can update
    /// its own summary label and this view's accessibility value without
    /// capturing the view strongly. The chart reports samples only; the menu
    /// layer decides how to localize them.
    var onHoveredSampleChanged: ((UsageHistorySample?) -> Void)?

    init(frame frameRect: NSRect, samples: [UsageHistorySample], lineColor: NSColor, startsAtLatestReset: Bool = true) {
        let model = UsageHistoryChartModel(samples: samples, startsAtLatestReset: startsAtLatestReset)
        self.model = model
        geometry = UsageHistoryChartGeometry(model: model)
        self.lineColor = lineColor
        isWeeklyChart = !startsAtLatestReset
        super.init(frame: frameRect)
        setAccessibilityElement(true)
        setAccessibilityRole(.image)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    /// Derived from the current bounds on every use, so a resize or a
    /// backing-scale change can never leave stale coordinates behind.
    private var chartRect: NSRect { geometry.chartRect(in: bounds) }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let chartRect = self.chartRect
        if !isWeeklyChart {
            NSColor.secondaryLabelColor.withAlphaComponent(0.08).setFill()
            NSBezierPath(roundedRect: chartRect, xRadius: 4, yRadius: 4).fill()
        }
        guard let last = model.displaySamples.last else { return }

        NSColor.secondaryLabelColor.withAlphaComponent(0.12).setStroke()
        let guide = NSBezierPath()
        for fraction: CGFloat in isWeeklyChart ? [0, 0.5, 1] : [0.5] {
            let y = chartRect.minY + fraction * chartRect.height
            guide.move(to: NSPoint(x: chartRect.minX, y: y))
            guide.line(to: NSPoint(x: chartRect.maxX, y: y))
        }
        guide.lineWidth = 0.5
        guide.stroke()

        // The hover guide is drawn under the line so the graph stays readable.
        let hoveredPoint = hoveredSample.map { geometry.point(for: $0, in: chartRect) }
        if let hoveredPoint {
            NSColor.secondaryLabelColor.withAlphaComponent(0.4).setStroke()
            let hoverGuide = NSBezierPath()
            hoverGuide.move(to: NSPoint(x: hoveredPoint.x, y: chartRect.minY))
            hoverGuide.line(to: NSPoint(x: hoveredPoint.x, y: chartRect.maxY))
            hoverGuide.lineWidth = 0.75
            hoverGuide.stroke()
        }

        let path = NSBezierPath()
        for (index, sample) in model.displaySamples.enumerated() {
            let samplePoint = geometry.point(for: sample, in: chartRect)
            if index == 0 { path.move(to: samplePoint) } else { path.line(to: samplePoint) }
        }
        if isWeeklyChart, let first = model.displaySamples.first, model.displaySamples.count > 1,
           let area = path.copy() as? NSBezierPath {
            area.line(to: NSPoint(x: geometry.point(for: last, in: chartRect).x, y: chartRect.minY))
            area.line(to: NSPoint(x: geometry.point(for: first, in: chartRect).x, y: chartRect.minY))
            area.close()
            lineColor.withAlphaComponent(0.07).setFill()
            area.fill()
        }
        lineColor.setStroke()
        path.lineWidth = isWeeklyChart ? 2 : 1.75
        path.lineJoinStyle = .round
        path.lineCapStyle = .round
        path.stroke()

        let latestPoint = geometry.point(for: last, in: chartRect)
        let dotRect = NSRect(x: latestPoint.x - 2, y: latestPoint.y - 2, width: 4, height: 4)
        lineColor.setFill()
        NSBezierPath(ovalIn: dotRect).fill()

        if let hoveredPoint {
            let hoverRect = NSRect(x: hoveredPoint.x - 3, y: hoveredPoint.y - 3, width: 6, height: 6)
            lineColor.setFill()
            NSBezierPath(ovalIn: hoverRect).fill()
        }
    }

    // MARK: - Pointer hover

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea {
            removeTrackingArea(trackingArea)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseMoved, .mouseEnteredAndExited, .activeAlways],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        updateHover(with: event)
    }

    override func mouseMoved(with event: NSEvent) {
        updateHover(with: event)
    }

    override func mouseExited(with event: NSEvent) {
        setHoveredSample(nil)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        // The menu can close without delivering mouseExited; without this the
        // summary would still show the hovered value when it reopens.
        if window == nil {
            setHoveredSample(nil)
        }
    }

    func clearHover() {
        setHoveredSample(nil)
    }

    private func updateHover(with event: NSEvent) {
        // AppKit's only job here: turn the window location into view
        // coordinates. Which sample that refers to is decided by the geometry.
        let location = convert(event.locationInWindow, from: nil)
        setHoveredSample(geometry.hoveredSample(at: location, in: bounds))
    }

    private func setHoveredSample(_ sample: UsageHistorySample?) {
        guard sample != hoveredSample else { return }
        hoveredSample = sample
        needsDisplay = true
        onHoveredSampleChanged?(sample)
    }
}

/// The lower menu's soft type: SF Pro Rounded, a step heavier than regular.
enum MenuTypography {
    static func rounded(_ size: CGFloat, _ weight: NSFont.Weight = .medium) -> NSFont {
        let base = NSFont.systemFont(ofSize: size, weight: weight)
        return base.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor: $0, size: size) } ?? base
    }
}

/// A settings submenu row. AppKit closes a menu on every click of a plain
/// item, which made each settings change close the whole menu; this row runs
/// its item's action itself, so a change leaves the menu open. Rows that open
/// a window or a confirmation pass `keepsMenuOpen: false` and close it first,
/// as a plain item would. Title, state and enablement are read from the
/// enclosing item at draw time, so a rebuild only has to replace the item.
final class SoftMenuRowView: NSView {
    private let keepsMenuOpen: Bool
    private let role: NSAccessibility.Role

    init(item: NSMenuItem, keepsMenuOpen: Bool, role: NSAccessibility.Role) {
        self.keepsMenuOpen = keepsMenuOpen
        self.role = role
        let titleWidth = (item.title as NSString).size(withAttributes: [.font: MenuTypography.rounded(13)]).width
        super.init(frame: NSRect(x: 0, y: 0, width: ceil(titleWidth) + 46, height: 22))
        autoresizingMask = [.width]
    }

    required init?(coder: NSCoder) { nil }

    override func draw(_ dirtyRect: NSRect) {
        guard let item = enclosingMenuItem else { return }
        let highlighted = item.isHighlighted && item.isEnabled
        if highlighted {
            NSColor.selectedContentBackgroundColor.setFill()
            NSBezierPath(roundedRect: bounds.insetBy(dx: 5, dy: 0), xRadius: 5, yRadius: 5).fill()
        }
        let color: NSColor = !item.isEnabled ? .tertiaryLabelColor
            : highlighted ? .selectedMenuItemTextColor : .labelColor
        let attributes: [NSAttributedString.Key: Any] = [.font: MenuTypography.rounded(13), .foregroundColor: color]
        if item.state == .on {
            ("✓" as NSString).draw(at: NSPoint(x: 10, y: 3), withAttributes: attributes)
        }
        (item.title as NSString).draw(at: NSPoint(x: 26, y: 3), withAttributes: attributes)
    }

    override func mouseUp(with event: NSEvent) {
        // Releasing outside the row cancels, as it does for a plain item.
        guard bounds.contains(convert(event.locationInWindow, from: nil)) else { return }
        perform()
    }

    @discardableResult
    private func perform() -> Bool {
        guard let item = enclosingMenuItem, item.isEnabled, let action = item.action else { return false }
        if keepsMenuOpen {
            // The action rebuilds the menu, which releases this row mid-call.
            withExtendedLifetime((self, item)) { _ = NSApp.sendAction(action, to: item.target, from: item) }
        } else {
            var root = item.menu
            while let parent = root?.supermenu { root = parent }
            root?.cancelTracking()
            // Run after tracking ends, like a plain item: windows and alerts
            // presented inside the tracking loop stay undrawn.
            DispatchQueue.main.async { _ = NSApp.sendAction(action, to: item.target, from: item) }
        }
        return true
    }

    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { role }
    override func accessibilityLabel() -> String? { enclosingMenuItem?.title }
    override func accessibilityValue() -> Any? { role == .button ? nil : (enclosingMenuItem?.state == .on ? 1 : 0) }
    override func isAccessibilityEnabled() -> Bool { enclosingMenuItem?.isEnabled ?? false }
    override func accessibilityPerformPress() -> Bool { perform() }
}

/// A round, softly filled button for the menu's bottom bar.
final class SoftCapsuleButton: NSButton {
    var fillColor: NSColor = .quaternaryLabelColor { didSet { needsDisplay = true } }

    override func draw(_ dirtyRect: NSRect) {
        (isHighlighted ? NSColor.tertiaryLabelColor : fillColor).setFill()
        let radius = bounds.height / 2
        NSBezierPath(roundedRect: bounds, xRadius: radius, yRadius: radius).fill()
        super.draw(dirtyRect)
    }
}

/// A capsule segmented control: a soft track with a capsule under the chosen
/// segment. Each segment is a radio button, so VoiceOver reads the choice.
final class SoftSegmentedControl: NSView {
    private(set) var selectedSegment: Int
    private weak var target: AnyObject?
    private let action: Selector
    private var segments: [SoftSegmentButton] = []

    init(frame: NSRect, labels: [String], selectedSegment: Int, target: AnyObject, action: Selector) {
        self.selectedSegment = selectedSegment
        self.target = target
        self.action = action
        super.init(frame: frame)
        setAccessibilityElement(true)
        setAccessibilityRole(.radioGroup)
        let inset: CGFloat = 3
        let width = (frame.width - inset * 2) / CGFloat(max(labels.count, 1))
        for (index, label) in labels.enumerated() {
            // The convenience initializer, as for the menu's other buttons: a
            // button set up from init(frame:) was measured widening the open menu.
            let segment = SoftSegmentButton(title: label, target: self, action: #selector(choose(_:)))
            segment.isBordered = false
            segment.font = MenuTypography.rounded(12, .semibold)
            segment.setAccessibilityRole(.radioButton)
            segment.tag = index
            segment.frame = NSRect(x: inset + width * CGFloat(index), y: inset, width: width, height: frame.height - inset * 2)
            addSubview(segment)
            segments.append(segment)
        }
        updateSelection()
    }

    required init?(coder: NSCoder) { nil }

    @objc private func choose(_ sender: NSButton) {
        guard sender.tag != selectedSegment else { return }
        selectedSegment = sender.tag
        updateSelection()
        NSApp.sendAction(action, to: target, from: self)
    }

    private func updateSelection() {
        segments.forEach { $0.isChosen = $0.tag == selectedSegment }
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.quaternaryLabelColor.setFill()
        NSBezierPath(roundedRect: bounds, xRadius: bounds.height / 2, yRadius: bounds.height / 2).fill()
    }
}

final class SoftSegmentButton: NSButton {
    var isChosen = false {
        didSet {
            contentTintColor = isChosen ? .labelColor : .secondaryLabelColor
            setAccessibilityValue(isChosen ? 1 : 0)
            needsDisplay = true
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        if isChosen {
            NSColor.tertiaryLabelColor.setFill()
            NSBezierPath(roundedRect: bounds, xRadius: bounds.height / 2, yRadius: bounds.height / 2).fill()
        }
        super.draw(dirtyRect)
    }
}

/// Rebuilding the menu while one of its submenus is open must not remove that
/// submenu's owner: the open submenu would close under the pointer.
enum MenuReconciler {
    /// `menu` holds `oldCount` old items followed by freshly built ones. Drops
    /// the old items. When `kept` (an old item whose submenu is open) has a
    /// fresh counterpart — same position among submenu owners — `kept` stays,
    /// takes the counterpart's place, title and rows, and the counterpart goes.
    static func replaceOldItems(in menu: NSMenu, oldCount: Int, keeping kept: NSMenuItem?) {
        let old = Array(menu.items.prefix(oldCount))
        let fresh = Array(menu.items.dropFirst(oldCount))
        let oldOwners = old.filter { $0.submenu != nil }
        let freshOwners = fresh.filter { $0.submenu != nil }
        guard
            let kept,
            let ordinal = oldOwners.firstIndex(where: { $0 === kept }),
            oldOwners.count == freshOwners.count,
            let keptSubmenu = kept.submenu,
            let freshSubmenu = freshOwners[ordinal].submenu
        else {
            old.forEach(menu.removeItem)
            return
        }
        let counterpart = freshOwners[ordinal]
        kept.title = counterpart.title
        kept.attributedTitle = counterpart.attributedTitle
        kept.image = counterpart.image
        let rows = freshSubmenu.items
        freshSubmenu.removeAllItems()
        keptSubmenu.removeAllItems()
        rows.forEach(keptSubmenu.addItem)

        for item in old where item !== kept { menu.removeItem(item) }
        // `kept` is first now; the fresh items built before its counterpart move ahead of it.
        for (index, item) in fresh.prefix(while: { $0 !== counterpart }).enumerated() {
            menu.removeItem(item)
            menu.insertItem(item, at: index)
        }
        menu.removeItem(counterpart)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private enum PreferenceKey {
        static let codexConnected = "provider.codex.connected"
        static let claudeConnected = "provider.claude.connected"
        static let selectedProvider = "status.selected.provider"
        static let language = "app.language"
        static let usageColorsEnabled = "status.usage.colors.enabled"
        static let usageAlertPreset = "status.usage.alert.preset"
        static let showResetInMenuBar = "status.reset.countdown.visible"
        static let autoRotateProviders = "status.providers.auto.rotate"
        static let refreshInterval = "status.refresh.interval"
        static let usageHistoryEnabled = "usage.history.enabled"
        static let weeklyHistoryEnabled = "usage.history.weekly.enabled"
        static let weeklyHistoryData = "usage.history.weekly.samples.v1"
        static let usageHistoryData = "usage.history.samples.v2"
        static let legacyUsageHistoryData = "usage.history.samples.v1"
        static let legacyCodexEnabled = "provider.codex.enabled"
        static let legacyClaudeEnabled = "provider.claude.enabled"
        // Collection state is a different family from the legacy keys above and
        // is read existence-aware; both names live in `UsageBarCore` so the app
        // and the tests covering that read cannot drift apart.
        static let codexCollectionEnabled = ProviderCollectionPreference.codexKey
        static let claudeCollectionEnabled = ProviderCollectionPreference.claudeKey
        // Detail visibility is a presentation preference and a third family
        // again: it is read existence-aware, is never migrated from any of the
        // keys above, and never decides whether a provider is read.
        static let codexDetailsVisible = ProviderDetailVisibilityPreference.codexKey
        static let claudeDetailsVisible = ProviderDetailVisibilityPreference.claudeKey
    }

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let menu: NSMenu = {
        let menu = NSMenu()
        menu.autoenablesItems = false
        return menu
    }()
    private let codexFetcher = CodexUsageFetcher()
    private let claudeFetcher = ClaudeUsageFetcher()
    private let claudeSignIn = ClaudeSignIn()
    private var usages: [String: ProviderUsage] = [:]
    private var lastUpdated: Date?
    private var isRefreshing = false
    private var refreshTimer: Timer?
    private var statusPresentationTimer: Timer?
    private var rotatingProviderIndex = 0
    private var usageHistory: [String: [UsageHistorySample]] = [:]
    private var weeklyHistory: [String: [UsageHistorySample]] = [:]
    private let weeklyHistoryWindow = WeeklyHistoryWindowController()
    private var displayFilter = UsageDisplayFilterState()

    /// One counter per provider, bumped whenever its connection or collection
    /// state changes. A read carries the value it launched with, so a result
    /// that outlives the state it was started under can be told apart from a
    /// current one — which current eligibility alone cannot do.
    private var providerGenerations: [String: Int] = [:]
    private var pendingRefreshAfterEnable = PendingCollectionRefresh()

    /// The providers the menu-bar selector was last built from, in segment
    /// order. The click handler resolves against this rather than rebuilding the
    /// list, so a segment always means the provider it was drawn for.
    private var selectorProviderNames: [String] = []

    /// The measurements this refresh cycle has accepted so far. Written only by
    /// the acceptance callbacks and read once at completion, all on the main
    /// queue, and emptied at both ends of the cycle so nothing can leak into
    /// the next one.
    private var acceptedMeasurements: [String: ProviderUsage] = [:]

    /// Whether the menu's lower controls are revealed. Session state only: it
    /// starts collapsed on every launch, is never persisted, and is mutated by
    /// the disclosure control alone, so a routine rebuild — refresh, language
    /// change — keeps whatever the user last chose. It decides what is drawn
    /// and nothing else.
    private var menuDisclosure = MenuDisclosureState()

    private var language: AppLanguage {
        get {
            guard let raw = UserDefaults.standard.string(forKey: PreferenceKey.language) else {
                return AppLanguage.preferred(from: Locale.preferredLanguages)
            }
            return AppLanguage(rawValue: raw)
                ?? AppLanguage.preferred(from: Locale.preferredLanguages)
        }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: PreferenceKey.language) }
    }

    private var text: Localizer { Localizer(language: language) }

    private var usageColorsEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: PreferenceKey.usageColorsEnabled) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: PreferenceKey.usageColorsEnabled)
        }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.usageColorsEnabled) }
    }

    private var usageAlertPreset: UsageAlertPreset {
        get {
            guard let raw = UserDefaults.standard.string(forKey: PreferenceKey.usageAlertPreset) else {
                return .balanced
            }
            return UsageAlertPreset(rawValue: raw) ?? .balanced
        }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: PreferenceKey.usageAlertPreset) }
    }

    private var refreshInterval: UsageRefreshInterval {
        get {
            UsageRefreshInterval.resolved(
                from: UserDefaults.standard.string(forKey: PreferenceKey.refreshInterval)
            )
        }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: PreferenceKey.refreshInterval) }
    }

    private var usageAlertPolicy: UsageAlertPolicy {
        UsageAlertPolicy(isEnabled: usageColorsEnabled, preset: usageAlertPreset)
    }

    private var showResetInMenuBar: Bool {
        get { UserDefaults.standard.bool(forKey: PreferenceKey.showResetInMenuBar) }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.showResetInMenuBar) }
    }

    private var autoRotateProviders: Bool {
        get { UserDefaults.standard.bool(forKey: PreferenceKey.autoRotateProviders) }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.autoRotateProviders) }
    }

    private var usageHistoryEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: PreferenceKey.usageHistoryEnabled) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: PreferenceKey.usageHistoryEnabled)
        }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.usageHistoryEnabled) }
    }

    private var weeklyHistoryEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: PreferenceKey.weeklyHistoryEnabled) }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.weeklyHistoryEnabled) }
    }

    private var codexConnected: Bool {
        get { UserDefaults.standard.bool(forKey: PreferenceKey.codexConnected) }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.codexConnected) }
    }

    private var claudeConnected: Bool {
        get { UserDefaults.standard.bool(forKey: PreferenceKey.claudeConnected) }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.claudeConnected) }
    }

    /// Whether UsageBar may collect for Codex. A provider the user has paused
    /// stays connected, so this is independent of `codexConnected`; an absent
    /// preference means enabled (see `ProviderCollectionPreference`).
    private var codexCollectionEnabled: Bool {
        get {
            ProviderCollectionPreference.isCollectionEnabled(
                in: UserDefaults.standard,
                forKey: PreferenceKey.codexCollectionEnabled
            )
        }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.codexCollectionEnabled) }
    }

    private var claudeCollectionEnabled: Bool {
        get {
            ProviderCollectionPreference.isCollectionEnabled(
                in: UserDefaults.standard,
                forKey: PreferenceKey.claudeCollectionEnabled
            )
        }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.claudeCollectionEnabled) }
    }

    /// Whether Codex's detailed body is drawn. Purely a presentation choice:
    /// it is independent of `codexConnected` and of `codexCollectionEnabled`,
    /// and an absent preference means visible (see
    /// `ProviderDetailVisibilityPreference`).
    private var codexDetailsVisible: Bool {
        get {
            ProviderDetailVisibilityPreference.areDetailsVisible(
                in: UserDefaults.standard,
                forKey: PreferenceKey.codexDetailsVisible
            )
        }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.codexDetailsVisible) }
    }

    private var claudeDetailsVisible: Bool {
        get {
            ProviderDetailVisibilityPreference.areDetailsVisible(
                in: UserDefaults.standard,
                forKey: PreferenceKey.claudeDetailsVisible
            )
        }
        set { UserDefaults.standard.set(newValue, forKey: PreferenceKey.claudeDetailsVisible) }
    }

    private func connected(_ providerName: String) -> Bool {
        providerName == "Codex" ? codexConnected : claudeConnected
    }

    private func collectionEnabled(_ providerName: String) -> Bool {
        providerName == "Codex" ? codexCollectionEnabled : claudeCollectionEnabled
    }

    private func detailsVisible(_ providerName: String) -> Bool {
        providerName == "Codex" ? codexDetailsVisible : claudeDetailsVisible
    }

    private func generation(of providerName: String) -> Int {
        providerGenerations[providerName] ?? 0
    }

    /// Invalidates every read of this provider that is already in flight. Always
    /// called as part of the same synchronous state change, so a read launched
    /// afterwards captures the new value and one launched before keeps the old.
    private func bumpGeneration(for providerName: String) {
        providerGenerations[providerName] = generation(of: providerName) + 1
    }

    /// The one runtime path that pauses or resumes collection for a provider.
    /// The connection, the cached readings, the displayed values and the
    /// recorded history all survive a pause; only the half-proven rise does not.
    private func setCollectionEnabled(_ enabled: Bool, forProvider providerName: String) {
        guard collectionEnabled(providerName) != enabled else { return }
        if providerName == "Codex" {
            codexCollectionEnabled = enabled
        } else {
            claudeCollectionEnabled = enabled
        }
        bumpGeneration(for: providerName)

        guard enabled else {
            displayFilter.clearPendingRise(forProvider: providerName)
            return
        }
        if pendingRefreshAfterEnable.requestCollection(isRefreshing: isRefreshing) {
            refresh()
        }
    }

    /// The one runtime path that shows or hides a provider's detailed body.
    ///
    /// Deliberately far smaller than `setCollectionEnabled`: nothing about the
    /// provider's lifecycle changes here. It stores the preference and redraws
    /// the menu, and that is the whole transition. No read is launched, no
    /// generation is bumped, no cache, history, filter state, selection or
    /// rotation preference is touched — a provider whose details the user just
    /// hid is collecting exactly as it was a moment earlier.
    private func setDetailsVisible(_ visible: Bool, forProvider providerName: String) {
        guard detailsVisible(providerName) != visible else { return }
        if providerName == "Codex" {
            codexDetailsVisible = visible
        } else {
            claudeDetailsVisible = visible
        }
        rebuildMenu()
    }

    /// Both providers' connection and collection state, in menu order.
    private var providerCollectionStates: [ProviderCollectionState] {
        [
            ProviderCollectionState(
                name: "Codex",
                connected: codexConnected,
                collectionEnabled: codexCollectionEnabled
            ),
            ProviderCollectionState(
                name: "Claude Code",
                connected: claudeConnected,
                collectionEnabled: claudeCollectionEnabled
            )
        ]
    }

    /// What the user manages: still listed, still disconnectable and still
    /// resumable while paused.
    private var connectedProviderNames: [String] {
        ProviderStatusPolicy.connectedNames(providerCollectionStates)
    }

    /// What is actually being collected — the only providers the menu bar may
    /// speak for or rotate through.
    private var eligibleProviderNames: [String] {
        ProviderStatusPolicy.eligibleNames(providerCollectionStates)
    }

    private var selectedProviderName: String? {
        get {
            let saved = UserDefaults.standard.string(forKey: PreferenceKey.selectedProvider)
            if let saved, connectedProviderNames.contains(saved) { return saved }
            return connectedProviderNames.first
        }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue, forKey: PreferenceKey.selectedProvider)
            } else {
                UserDefaults.standard.removeObject(forKey: PreferenceKey.selectedProvider)
            }
        }
    }

    private var statusProviderName: String? {
        ProviderStatusPolicy.activeProviderName(
            eligible: eligibleProviderNames,
            selected: selectedProviderName,
            autoRotate: autoRotateProviders,
            rotatingIndex: rotatingProviderIndex
        )
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Before anything reads or writes a preference: the connection
        // fallback below would otherwise record "not connected" for an
        // upgrade whose real choices still sit under the former identifier.
        // Gated here as well, so an unbundled build never even reads the
        // former domain.
        let bundleIdentifier = Bundle.main.bundleIdentifier
        if bundleIdentifier == LegacyBundlePreferenceMigration.currentBundleIdentifier {
            let defaults = UserDefaults.standard
            LegacyBundlePreferenceMigration.run(
                defaults: defaults,
                currentDomain: defaults.persistentDomain(
                    forName: LegacyBundlePreferenceMigration.currentBundleIdentifier
                ) ?? [:],
                legacyDomain: defaults.persistentDomain(
                    forName: LegacyBundlePreferenceMigration.legacyDomain
                ),
                bundleIdentifier: bundleIdentifier
            )
        }
        migrateLegacyPreferences()
        let defaults = UserDefaults.standard
        let storedHistory = defaults.data(forKey: PreferenceKey.usageHistoryData)
            ?? defaults.data(forKey: PreferenceKey.legacyUsageHistoryData)
        usageHistory = UsageHistoryModel.sanitized(
            UsageHistoryModel.decode(storedHistory),
            now: Date()
        )
        persistUsageHistory()
        weeklyHistory = UsageHistoryModel.sanitized(
            UsageHistoryModel.decode(defaults.data(forKey: PreferenceKey.weeklyHistoryData), weekly: true),
            now: Date(), weekly: true
        )
        persistWeeklyHistory()
        NSApp.setActivationPolicy(.accessory)
        menu.delegate = self
        statusItem.menu = menu
        statusItem.button?.title = "%—"
        statusItem.button?.toolTip = text.usageTooltip
        rebuildMenu()
        refresh()
        configureRefreshTimer()
        configureStatusPresentationTimer()
    }

    private func configureRefreshTimer() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(
            withTimeInterval: refreshInterval.seconds,
            repeats: true
        ) { [weak self] _ in
            self?.refresh()
        }
    }

    func menuWillOpen(_ menu: NSMenu) {
        if UsageRefreshPolicy.shouldRefreshOnMenuOpen(lastUpdated: lastUpdated, now: Date()) {
            refresh()
        }
    }

    func menuDidClose(_ menu: NSMenu) {
        // The menu is not rebuilt on every open, so a graph left hovered when
        // the menu closed would otherwise reopen showing the hovered value
        // instead of its range/change summary.
        for item in menu.items {
            guard let view = item.view else { continue }
            for graph in view.subviews.compactMap({ $0 as? UsageSparklineView }) {
                graph.clearHover()
            }
        }
    }

    @objc private func refresh() {
        guard !isRefreshing else { return }

        // Decided before any refreshing state is set: a cycle that reads nobody
        // must not look like a refresh at all — no spinner, no timestamp, no
        // completion. Retention still runs, so pausing everything does not stop
        // the 24-hour clock.
        let plan = [
            (
                provider: "Codex",
                action: ProviderCollectionPolicy.action(
                    connected: codexConnected,
                    collectionEnabled: codexCollectionEnabled
                )
            ),
            (
                provider: "Claude Code",
                action: ProviderCollectionPolicy.action(
                    connected: claudeConnected,
                    collectionEnabled: claudeCollectionEnabled
                )
            )
        ]
        guard ProviderCollectionPolicy.collectsUsage(plan.map(\.action)) else {
            maintainUsageHistoryRetention(at: Date())
            return
        }

        isRefreshing = true
        acceptedMeasurements = [:]
        rebuildMenu()

        let group = DispatchGroup()
        launch(plan[0].action, provider: plan[0].provider, in: group) { [codexFetcher] completion in
            codexFetcher.fetch(completion: completion)
        }
        launch(plan[1].action, provider: plan[1].provider, in: group) { [claudeFetcher] completion in
            claudeFetcher.fetch(completion: completion)
        }

        group.notify(queue: .main) { [weak self] in
            guard let self else { return }
            self.isRefreshing = false
            // Consumed before the follow-up starts, so the follow-up cannot
            // re-arm itself and loop.
            let followUpRequested = self.pendingRefreshAfterEnable.consume()

            let updateDate = Date()
            self.lastUpdated = updateDate
            let measurements = self.acceptedMeasurements
            self.acceptedMeasurements = [:]
            self.recordUsageHistory(of: measurements, at: updateDate)
            self.advanceDisplayedRemaining(with: measurements)
            self.updateStatusTitle()
            self.rebuildMenu()

            if followUpRequested { self.refresh() }
        }
    }

    /// Carries out one provider's part of the plan. Both providers go through
    /// here so a paused one can never fall into the disconnected branch and
    /// lose the readings the pause is meant to keep.
    private func launch(
        _ action: ProviderCollectionAction,
        provider providerName: String,
        in group: DispatchGroup,
        fetch: (@escaping (ProviderUsage) -> Void) -> Void
    ) {
        switch action {
        case .collect:
            let launchGeneration = generation(of: providerName)
            group.enter()
            fetch { [weak self] usage in
                DispatchQueue.main.async {
                    self?.acceptFetchedUsage(
                        usage,
                        from: providerName,
                        launchGeneration: launchGeneration
                    )
                    group.leave()
                }
            }
        case .retainCache:
            break
        case .dropCache:
            usages.removeValue(forKey: providerName)
        }
    }

    /// Applies a finished read — unless the provider moved on while it ran.
    ///
    /// A read that was launched, then had its provider paused, disconnected or
    /// reconnected, is discarded whole: no cached reading, no freshness change,
    /// no measurement for the display filter or the history.
    private func acceptFetchedUsage(
        _ fetched: ProviderUsage,
        from providerName: String,
        launchGeneration: Int,
        at date: Date = Date()
    ) {
        // The launch decides whose state is checked. A result naming a
        // different provider is a broken contract, not something to validate
        // against whatever it claims to be.
        guard fetched.name == providerName else { return }
        guard ProviderCollectionPolicy.shouldAccept(
            connected: connected(providerName),
            collectionEnabled: collectionEnabled(providerName),
            launchGeneration: launchGeneration,
            currentGeneration: generation(of: providerName)
        ) else { return }

        if fetched.error == nil, !fetched.windows.isEmpty {
            let measurement = fetched.markedSuccessful(at: date)
            usages[providerName] = measurement
            acceptedMeasurements[providerName] = measurement
            return
        }
        if let issue = fetched.error,
           let previous = usages[providerName],
           !previous.windows.isEmpty,
           previous.lastSuccessfulAt != nil {
            usages[providerName] = .stale(from: previous, issue: issue)
            return
        }
        usages[providerName] = fetched
    }

    private func updateStatusTitle() {
        if let statusProviderName,
           let summary = MenuBarUsageSummaryCalculator.summary(for: statusProviderName, in: displayUsages) {
            var title = "%\(summary.remainingPercent)"
            if showResetInMenuBar, let resetsAt = summary.resetsAt {
                title += " · \(text.relativeReset(resetsAt))"
            }
            let level = usageAlertPolicy.level(for: summary.remainingPercent)
            statusItem.button?.title = ""
            statusItem.button?.attributedTitle = NSAttributedString(
                string: title,
                attributes: [
                    .font: NSFont.systemFont(ofSize: NSFont.systemFontSize, weight: .semibold),
                    .foregroundColor: statusColor(for: level)
                ]
            )
            statusItem.button?.image = providerIcon(for: summary.providerName, size: 16)
            statusItem.button?.imagePosition = .imageLeading
            statusItem.button?.imageScaling = .scaleProportionallyDown
            if usages[summary.providerName]?.isStale == true {
                statusItem.button?.toolTip = text.staleTooltip(
                    provider: summary.providerName,
                    percent: summary.remainingPercent
                )
            } else {
                statusItem.button?.toolTip = text.remainingTooltip(
                    provider: summary.providerName,
                    percent: summary.remainingPercent
                )
            }
        } else {
            statusItem.button?.attributedTitle = NSAttributedString(string: "")
            statusItem.button?.title = "%—"
            statusItem.button?.image = statusProviderName.flatMap { providerIcon(for: $0, size: 16) }
            let idleReason = ProviderStatusPolicy.idleReason(
                connectedCount: connectedProviderNames.count,
                eligibleCount: eligibleProviderNames.count
            )
            switch idleReason {
            case .allCollectionPaused:
                statusItem.button?.toolTip = text.collectionPaused
            case .noProviderConnected:
                statusItem.button?.toolTip = text.connectFirst
            case nil:
                statusItem.button?.toolTip = statusProviderName.map { text.waitingForUsage(provider: $0) }
                    ?? text.connectFirst
            }
        }
    }

    private func configureStatusPresentationTimer() {
        statusPresentationTimer?.invalidate()
        statusPresentationTimer = nil

        // Rotation runs over the providers actually being collected. Pausing one
        // of two makes it dormant without touching the preference, and it starts
        // again by itself when the second provider resumes.
        let shouldRotate = ProviderStatusPolicy.rotationIsActive(
            autoRotate: autoRotateProviders,
            eligibleCount: eligibleProviderNames.count
        )
        guard shouldRotate || showResetInMenuBar else { return }
        let interval: TimeInterval = shouldRotate ? ProviderRotation.interval : 60
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            guard let self else { return }
            let eligibleCount = self.eligibleProviderNames.count
            if ProviderStatusPolicy.rotationIsActive(
                autoRotate: self.autoRotateProviders,
                eligibleCount: eligibleCount
            ) {
                self.rotatingProviderIndex = ProviderRotation.nextIndex(
                    after: self.rotatingProviderIndex,
                    providerCount: eligibleCount
                )
            }
            self.updateStatusTitle()
        }
        RunLoop.main.add(timer, forMode: .common)
        statusPresentationTimer = timer
    }

    /// Records the measurements this cycle accepted, then applies retention.
    /// A provider that was not read — paused, disconnected, failed, or simply
    /// not part of this cycle — contributes nothing.
    private func recordUsageHistory(of measurements: [String: ProviderUsage], at date: Date) {
        if weeklyHistoryEnabled {
            weeklyHistory = UsageHistoryRecorder.recording(weeklyHistory, measurements: measurements, at: date, weekly: true)
            persistWeeklyHistory()
        } else {
            retainWeeklyHistory(at: date)
        }
        guard usageHistoryEnabled else { return }
        usageHistory = UsageHistoryRecorder.recording(
            usageHistory,
            measurements: measurements,
            at: date
        )
        persistUsageHistory()
    }

    /// Retention for a tick that collected nothing: everything paused, or usage
    /// history just switched back on. It prunes what has aged out and does not
    /// create a sample, because nothing was measured.
    private func maintainUsageHistoryRetention(at date: Date) {
        retainWeeklyHistory(at: date)
        updateWeeklyHistoryWindow()
        guard usageHistoryEnabled else { return }
        let retained = UsageHistoryModel.sanitized(usageHistory, now: date)
        guard retained != usageHistory else { return }
        usageHistory = retained
        persistUsageHistory()
        rebuildMenu()
    }

    private func historyKey(providerName: String, windowKind: UsageWindowKind) -> String {
        UsageHistoryRecorder.seriesKey(providerName: providerName, windowKind: windowKind)
    }

    /// Gösterilecek kalan yüzdeleri günceller. Yalnızca yenileme tamamlandığında
    /// ve yalnızca bu turda kabul edilen ölçümlerle çağrılmalıdır; önbelleğin
    /// tamamı verilirse bekletme mantığı tek bir ölçümü birden çok kez sayar.
    private func advanceDisplayedRemaining(with measurements: [String: ProviderUsage]) {
        for (providerName, usage) in measurements where usage.error == nil {
            for window in usage.windows {
                displayFilter.advance(
                    key: historyKey(providerName: providerName, windowKind: window.kind),
                    raw: remainingPercent(of: window)
                )
            }
        }
    }

    private func remainingPercent(of window: UsageWindow) -> Int {
        min(100, max(0, 100 - window.usedPercent))
    }

    /// Menü ve üst çubuk için yumuşatılmış kopya. Geçmiş kaydı ham `usages`
    /// üzerinden yapılır, bu dönüşüm yalnızca gösterimi etkiler.
    private var displayUsages: [String: ProviderUsage] {
        usages.mapValues { usage in
            guard usage.error == nil else { return usage }
            return usage.replacingWindows(usage.windows.map { window in
                let key = historyKey(providerName: usage.name, windowKind: window.kind)
                guard let displayed = displayFilter.displayedValue(forKey: key),
                      displayed != remainingPercent(of: window)
                else { return window }
                return UsageWindow(
                    kind: window.kind,
                    usedPercent: 100 - displayed,
                    resetsAt: window.resetsAt,
                    durationMinutes: window.durationMinutes
                )
            })
        }
    }

    private func persistUsageHistory() {
        guard let data = UsageHistoryModel.encode(usageHistory) else { return }
        UserDefaults.standard.set(data, forKey: PreferenceKey.usageHistoryData)
        UserDefaults.standard.removeObject(forKey: PreferenceKey.legacyUsageHistoryData)
    }

    private func persistWeeklyHistory() {
        guard let data = UsageHistoryModel.encode(weeklyHistory) else { return }
        UserDefaults.standard.set(data, forKey: PreferenceKey.weeklyHistoryData)
    }

    private func retainWeeklyHistory(at date: Date) {
        let retained = UsageHistoryModel.sanitized(weeklyHistory, now: date, weekly: true)
        guard retained != weeklyHistory else { return }
        weeklyHistory = retained
        persistWeeklyHistory()
    }

    private func updateWeeklyHistoryWindow() {
        guard weeklyHistoryWindow.window?.isVisible == true else { return }
        weeklyHistoryWindow.update(history: weeklyHistory, text: text, recording: weeklyHistoryEnabled)
    }

    private func migrateLegacyPreferences() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: PreferenceKey.codexConnected) == nil {
            let legacy = defaults.object(forKey: PreferenceKey.legacyCodexEnabled) != nil
                && defaults.bool(forKey: PreferenceKey.legacyCodexEnabled)
            defaults.set(legacy, forKey: PreferenceKey.codexConnected)
        }
        if defaults.object(forKey: PreferenceKey.claudeConnected) == nil {
            let legacy = defaults.object(forKey: PreferenceKey.legacyClaudeEnabled) != nil
                && defaults.bool(forKey: PreferenceKey.legacyClaudeEnabled)
            defaults.set(legacy, forKey: PreferenceKey.claudeConnected)
        }
        if defaults.string(forKey: PreferenceKey.selectedProvider) == nil {
            selectedProviderName = connectedProviderNames.first
        }
    }

    /// The menu in two halves. The upper half — every connected provider's
    /// card, the first of them carrying the quick refresh and quit controls on
    /// its title row, and the connection actions for the rest — is always
    /// there. Everything below the disclosure row is built the same way it
    /// always was, but only while `menuDisclosure` reveals it; nothing about a
    /// provider is decided down there.
    private func rebuildMenu() {
        updateWeeklyHistoryWindow()
        // The item whose submenu is open is kept in place, so a change made in
        // that submenu (or a refresh finishing meanwhile) leaves it open.
        guard let openSubmenuOwner = menu.items.first(where: {
            $0.submenu != nil && ($0.isHighlighted || $0.submenu?.highlightedItem != nil)
        }) else {
            menu.removeAllItems()
            appendMenuItems()
            return
        }
        let oldCount = menu.items.count
        appendMenuItems()
        MenuReconciler.replaceOldItems(in: menu, oldCount: oldCount, keeping: openSubmenuOwner)
    }

    private func appendMenuItems() {
        let connectedNames = connectedProviderNames
        if connectedNames.isEmpty {
            addQuickControlsRow()
        }
        for (index, providerName) in connectedNames.enumerated() {
            if index > 0 { menu.addItem(.separator()) }
            let fallback: ProviderIssue = isRefreshing ? .refreshing : .noData
            let usage = displayUsages[providerName] ?? .unavailable(providerName, fallback)
            addProvider(
                usage,
                collectionEnabled: collectionEnabled(providerName),
                detailsVisible: detailsVisible(providerName),
                hostsQuickControls: index == 0
            )
            if providerName == "Claude Code", collectionEnabled(providerName),
               case .claudeNotLoggedIn? = usage.error {
                addClaudeSignInItem()
            }
        }

        if !codexConnected || !claudeConnected {
            if !connectedNames.isEmpty { menu.addItem(.separator()) }
            if !codexConnected {
                addConnectionItem(
                    title: text.connectCodex,
                    providerName: "Codex",
                    action: #selector(connectCodex)
                )
            }
            if !claudeConnected {
                addConnectionItem(
                    title: text.connectClaude,
                    providerName: "Claude Code",
                    action: #selector(connectClaude)
                )
            }
        }

        menu.addItem(.separator())
        addDisclosureControl()
        guard menuDisclosure.revealsLowerControls else { return }

        if !connectedNames.isEmpty {
            addProviderSelector()
            addMenuBarAppearanceSettings()
            addUsageColorSettings()
            addRefreshIntervalSettings()
        }
        addUsageHistorySettings()
        if !connectedNames.isEmpty {
            menu.addItem(.separator())
            addProviderManagementItems(connectedNames)
        }
        menu.addItem(.separator())
        addFooterBar()
    }

    /// The bottom bar: language, launch at login and diagnostics as soft
    /// labelled pills, with the last update time and version in a caption row
    /// beneath them. Buttons in a view row act without closing the menu.
    private func addFooterBar() {
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 276, height: 54))
        var nextX: CGFloat = 12
        func place(_ button: SoftCapsuleButton, titles: [String]) {
            // Wide enough for every title it can show, so a swap never clips.
            let width = titles.map { title -> CGFloat in
                button.title = title
                return button.intrinsicContentSize.width
            }.max() ?? 0
            button.title = titles[0]
            // Measured to fit both languages inside 276 pt, "Kopyalandı" included.
            button.frame = NSRect(x: nextX, y: 24, width: ceil(width) + 10, height: 24)
            container.addSubview(button)
            nextX = button.frame.maxX + 4
        }

        let isTurkish = language == .turkish
        let languageButton = softButton(
            symbolName: "globe",
            label: "\(text.languageTitle): \(isTurkish ? "Türkçe" : "English")",
            action: #selector(toggleLanguage)
        )
        place(languageButton, titles: [isTurkish ? "TR" : "EN"])

        let loginStatus = SMAppService.mainApp.status
        let loginSuffix = loginStatus == .requiresApproval ? " (\(text.loginItemNeedsApproval))" : ""
        let loginButton = softButton(
            symbolName: loginStatus == .enabled ? "checkmark.circle.fill"
                : loginStatus == .requiresApproval ? "exclamationmark.circle" : "circle",
            label: text.launchAtLogin + loginSuffix,
            action: #selector(toggleLaunchAtLogin)
        )
        let loginTint: NSColor? = loginStatus == .enabled ? .systemGreen
            : loginStatus == .requiresApproval ? .systemOrange : nil
        if let loginTint {
            loginButton.contentTintColor = loginTint
            loginButton.fillColor = loginTint.withAlphaComponent(0.2)
        }
        loginButton.setAccessibilityRole(.checkBox)
        loginButton.setAccessibilityValue(loginStatus == .enabled ? 1 : loginStatus == .requiresApproval ? 2 : 0)
        place(loginButton, titles: [text.launchAtLoginShort])

        let diagnosticsButton = softButton(
            symbolName: "doc.on.doc",
            label: text.copyDiagnostics,
            action: #selector(copyDiagnostics(_:))
        )
        diagnosticsButton.toolTip = text.copyDiagnosticsHelp
        place(diagnosticsButton, titles: [text.diagnosticsShort, text.copied])

        let status: String
        switch (isRefreshing, lastUpdated) {
        case (true, let time?): status = "\(text.refreshing) · \(formattedTime(time))"
        case (true, nil): status = text.refreshing
        case (false, let time?): status = text.lastUpdated(formattedTime(time))
        case (false, nil): status = ""
        }
        let version = text.appVersion(AppMetadata.version, AppMetadata.build)
        for (line, alignment) in [(status, NSTextAlignment.left), (version, .right)] where !line.isEmpty {
            let label = NSTextField(labelWithString: line)
            label.font = MenuTypography.rounded(10)
            label.textColor = .tertiaryLabelColor
            label.alignment = alignment
            label.lineBreakMode = .byTruncatingTail
            label.frame = NSRect(x: 14, y: 5, width: 248, height: 14)
            container.addSubview(label)
        }

        let item = NSMenuItem()
        item.view = container
        menu.addItem(item)
    }

    private func softButton(symbolName: String, label: String, action: Selector) -> SoftCapsuleButton {
        let configuration = NSImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: label)?
            .withSymbolConfiguration(configuration) ?? NSImage()
        image.isTemplate = true
        let button = SoftCapsuleButton(image: image, target: self, action: action)
        button.isBordered = false
        button.imagePosition = .imageLeading
        button.imageHugsTitle = true
        button.font = MenuTypography.rounded(11, .semibold)
        button.contentTintColor = .secondaryLabelColor
        button.toolTip = label
        button.setAccessibilityLabel(label)
        return button
    }

    /// A lower-menu root row in the same rounded type as its submenu rows.
    private func soften(_ item: NSMenuItem) {
        item.attributedTitle = NSAttributedString(string: item.title, attributes: [.font: MenuTypography.rounded(13)])
    }

    /// Adds `item` to `submenu` as a soft row. Settings changes keep the menu
    /// open; rows that open a window or a confirmation pass `keepsMenuOpen: false`.
    private func addSoftRow(
        _ item: NSMenuItem,
        to submenu: NSMenu,
        keepsMenuOpen: Bool = true,
        role: NSAccessibility.Role = .checkBox
    ) {
        item.view = SoftMenuRowView(item: item, keepsMenuOpen: keepsMenuOpen, role: role)
        submenu.addItem(item)
    }

    /// Whether a refresh can be started right now: not while one is in
    /// flight, and not while every connected provider is paused — the action
    /// would launch no provider, so it must not look available. The quick
    /// refresh control reads this, so it never offers a refresh that would
    /// launch nothing.
    private var canRefreshNow: Bool {
        !isRefreshing && !eligibleProviderNames.isEmpty
    }

    /// Where the quick controls begin: the refresh control at this x, the
    /// power control after it, both ending at the card's 12 pt right inset.
    private static let quickControlsLeft: CGFloat = 226

    /// The menu's two quick actions — refresh, then power — right-aligned on
    /// the row whose vertical centre is `centerY`. They live on the first
    /// provider card's title row (or on the small row that stands in for it
    /// when nothing is connected) so no header pushes the status area down.
    /// Both act on the whole app: refresh runs the ordinary refresh cycle for
    /// every eligible provider, power quits UsageBar — the same action the
    /// bottom "Quit UsageBar" row used to send, not a dismissal of the menu.
    private func addQuickControls(to container: NSView, centerY: CGFloat) {
        let refreshButton = menuIconButton(
            symbolName: "arrow.clockwise",
            label: isRefreshing ? text.refreshing : text.refreshNow,
            action: #selector(refresh),
            weight: .bold
        )
        refreshButton.isEnabled = canRefreshNow
        refreshButton.frame = NSRect(x: Self.quickControlsLeft, y: centerY - 9, width: 18, height: 18)
        container.addSubview(refreshButton)

        let quitButton = menuIconButton(symbolName: "power", label: text.quit, action: #selector(quit), weight: .bold)
        quitButton.frame = NSRect(x: 276 - 12 - 18, y: centerY - 9, width: 18, height: 18)
        container.addSubview(quitButton)
    }

    /// The stand-in for the first card's title row while no provider is
    /// connected: there is no status to push down, and quitting must stay
    /// reachable. Refresh is disabled here because nothing is eligible.
    private func addQuickControlsRow() {
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 276, height: 22))
        addQuickControls(to: container, centerY: 11)

        let item = NSMenuItem()
        item.view = container
        menu.addItem(item)
    }

    /// The row between the status area and the collapsible controls. The
    /// chevron is the whole visible control; its symbol and accessibility text
    /// follow `menuDisclosure`, so a rebuild always draws the current state.
    private func addDisclosureControl() {
        let revealed = menuDisclosure.revealsLowerControls
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 276, height: 20))
        let button = menuIconButton(
            symbolName: menuDisclosure.chevronSymbolName,
            label: revealed ? text.hideControls : text.showControls,
            action: #selector(toggleMenuDisclosure)
        )
        button.frame = NSRect(x: (276 - 60) / 2, y: 1, width: 60, height: 18)
        container.addSubview(button)

        let item = NSMenuItem()
        item.view = container
        menu.addItem(item)
    }

    /// A borderless, icon-only button for a menu row: the native template
    /// rendering of one SF Symbol, with the given text as both its accessibility
    /// label and its tooltip. The image initializer is deliberate: it is the
    /// form the menu's 276 pt width was physically verified with, while a button
    /// set up from `init(frame:)` was measured widening the open menu.
    private func menuIconButton(
        symbolName: String,
        label: String,
        action: Selector,
        weight: NSFont.Weight = .semibold
    ) -> NSButton {
        let configuration = NSImage.SymbolConfiguration(pointSize: 11, weight: weight)
        let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: label)?
            .withSymbolConfiguration(configuration) ?? NSImage()
        image.isTemplate = true
        let button = NSButton(image: image, target: self, action: action)
        button.isBordered = false
        button.imagePosition = .imageOnly
        button.setButtonType(.momentaryPushIn)
        button.contentTintColor = .secondaryLabelColor
        button.toolTip = label
        button.setAccessibilityLabel(label)
        return button
    }

    /// Rebuilding is the same live update the menu already gets when a refresh
    /// starts or finishes while it is open, so the lower controls open and
    /// close in place beneath the chevron.
    @objc private func toggleMenuDisclosure() {
        menuDisclosure.toggle()
        rebuildMenu()
    }

    private func addProviderSelector() {
        let providerNames = connectedProviderNames
        // The segment→provider mapping is captured here and read back by the
        // click handler. Recomputing the list at click time would index into a
        // different list if the provider set changed after the control was
        // built, and the click would land on the wrong provider.
        selectorProviderNames = providerNames
        let supportsAutomatic = providerNames.count > 1
        let providerLabels = providerNames.map { $0 == "Claude Code" ? "Claude" : $0 }
        let labels = supportsAutomatic ? [text.automatic] + providerLabels : providerLabels
        let container = NSView(frame: NSRect(x: 0, y: 0, width: 276, height: 58))

        let label = NSTextField(labelWithString: text.showInMenuBar)
        label.font = MenuTypography.rounded(11, .semibold)
        label.textColor = .secondaryLabelColor
        label.frame = NSRect(x: 12, y: 37, width: 252, height: 16)
        container.addSubview(label)

        let selectedSegment: Int
        if supportsAutomatic && autoRotateProviders {
            selectedSegment = 0
        } else {
            let providerIndex = providerNames.firstIndex(of: selectedProviderName ?? "") ?? 0
            selectedSegment = providerIndex + (supportsAutomatic ? 1 : 0)
        }
        let selector = SoftSegmentedControl(
            frame: NSRect(x: 12, y: 7, width: 252, height: 28),
            labels: labels,
            selectedSegment: selectedSegment,
            target: self,
            action: #selector(selectStatusProvider(_:))
        )
        selector.setAccessibilityLabel(text.showInMenuBar)
        container.addSubview(selector)

        let item = NSMenuItem()
        item.view = container
        menu.addItem(item)
    }

    private func addMenuBarAppearanceSettings() {
        let rootItem = NSMenuItem(title: text.menuBarAppearance, action: nil, keyEquivalent: "")
        let submenu = manuallyEnabledMenu()
        let resetItem = NSMenuItem(
            title: text.showResetInMenuBar,
            action: #selector(toggleResetInMenuBar),
            keyEquivalent: ""
        )
        resetItem.target = self
        resetItem.state = showResetInMenuBar ? .on : .off
        addSoftRow(resetItem, to: submenu)
        rootItem.submenu = submenu
        soften(rootItem)
        menu.addItem(rootItem)
    }

    private func addUsageColorSettings() {
        let rootItem = NSMenuItem(title: text.usageColorsTitle, action: nil, keyEquivalent: "")
        let submenu = manuallyEnabledMenu()

        let enabledItem = NSMenuItem(
            title: text.usageColorsEnabled,
            action: #selector(toggleUsageColors),
            keyEquivalent: ""
        )
        enabledItem.target = self
        enabledItem.state = usageColorsEnabled ? .on : .off
        addSoftRow(enabledItem, to: submenu)
        submenu.addItem(.separator())

        for preset in UsageAlertPreset.allCases {
            let item = NSMenuItem(
                title: text.alertPresetTitle(preset),
                action: #selector(selectUsageAlertPreset(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = preset.rawValue
            item.state = usageAlertPreset == preset ? .on : .off
            item.isEnabled = usageColorsEnabled
            addSoftRow(item, to: submenu, role: .radioButton)
        }

        rootItem.submenu = submenu
        soften(rootItem)
        menu.addItem(rootItem)
    }

    private func addRefreshIntervalSettings() {
        let rootItem = NSMenuItem(title: text.refreshIntervalTitle, action: nil, keyEquivalent: "")
        let submenu = manuallyEnabledMenu()

        for interval in UsageRefreshInterval.allCases {
            let item = NSMenuItem(
                title: text.refreshIntervalOption(interval),
                action: #selector(selectRefreshInterval(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = interval.rawValue
            item.state = refreshInterval == interval ? .on : .off
            addSoftRow(item, to: submenu, role: .radioButton)
        }

        rootItem.submenu = submenu
        soften(rootItem)
        menu.addItem(rootItem)
    }

    private func addUsageHistorySettings() {
        let rootItem = NSMenuItem(title: text.usageHistoryTitle, action: nil, keyEquivalent: "")
        let submenu = manuallyEnabledMenu()

        let enabledItem = NSMenuItem(
            title: text.showUsageHistory,
            action: #selector(toggleUsageHistory),
            keyEquivalent: ""
        )
        enabledItem.target = self
        enabledItem.state = usageHistoryEnabled ? .on : .off
        addSoftRow(enabledItem, to: submenu)

        let clearItem = NSMenuItem(
            title: text.clearUsageHistory,
            action: #selector(clearUsageHistory),
            keyEquivalent: ""
        )
        clearItem.target = self
        clearItem.isEnabled = usageHistory.values.contains { !$0.isEmpty }
        addSoftRow(clearItem, to: submenu, role: .button)
        submenu.addItem(.separator())
        let weeklyToggle = NSMenuItem(title: text.recordWeeklyHistory, action: #selector(toggleWeeklyHistory), keyEquivalent: "")
        weeklyToggle.target = self
        weeklyToggle.state = weeklyHistoryEnabled ? .on : .off
        addSoftRow(weeklyToggle, to: submenu)
        let openWeekly = NSMenuItem(title: text.openWeeklyHistory, action: #selector(showWeeklyHistory), keyEquivalent: "")
        openWeekly.target = self
        addSoftRow(openWeekly, to: submenu, keepsMenuOpen: false, role: .button)
        let clearWeekly = NSMenuItem(title: text.clearWeeklyHistory, action: #selector(clearWeeklyUsageHistory), keyEquivalent: "")
        clearWeekly.target = self
        clearWeekly.isEnabled = !weeklyHistory.isEmpty
        addSoftRow(clearWeekly, to: submenu, role: .button)

        rootItem.submenu = submenu
        soften(rootItem)
        menu.addItem(rootItem)
    }

    private func manuallyEnabledMenu() -> NSMenu {
        let submenu = NSMenu()
        submenu.autoenablesItems = false
        return submenu
    }

    /// Lets a user who never opens Terminal sign Claude Code back in. While the
    /// browser sign-in is pending the row stays, disabled, so it cannot be
    /// started twice.
    private func addClaudeSignInItem() {
        let waiting = claudeSignIn.isRunning
        let item = NSMenuItem(
            title: waiting ? text.claudeSignInWaiting : text.claudeSignIn,
            action: waiting ? nil : #selector(signInToClaude),
            keyEquivalent: ""
        )
        item.target = self
        item.isEnabled = !waiting
        item.image = providerIcon(for: "Claude Code", size: 16)
        menu.addItem(item)
    }

    private func addConnectionItem(title: String, providerName: String, action: Selector) {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        item.image = providerIcon(for: providerName, size: 16)
        menu.addItem(item)
    }

    /// One row per connected provider, holding everything that manages it.
    ///
    /// A paused provider is never removed from here: pausing is temporary, and
    /// the row that resumes it has to stay reachable. The row is a submenu
    /// rather than two flat items so each control keeps an unambiguous label
    /// instead of repeating "Collect usage" once per provider.
    private func addProviderManagementItems(_ connectedNames: [String]) {
        for providerName in connectedNames {
            let isCollecting = collectionEnabled(providerName)
            let rootItem = NSMenuItem(
                title: isCollecting ? providerName : "\(providerName) · \(text.paused)",
                action: nil,
                keyEquivalent: ""
            )
            rootItem.image = providerIcon(for: providerName, size: 16)

            let submenu = manuallyEnabledMenu()
            let collectItem = NSMenuItem(
                title: text.collectUsage,
                action: providerName == "Codex"
                    ? #selector(toggleCodexCollection)
                    : #selector(toggleClaudeCollection),
                keyEquivalent: ""
            )
            collectItem.target = self
            collectItem.state = isCollecting ? .on : .off
            addSoftRow(collectItem, to: submenu)

            let detailsItem = NSMenuItem(
                title: text.showDetails,
                action: providerName == "Codex"
                    ? #selector(toggleCodexDetails)
                    : #selector(toggleClaudeDetails),
                keyEquivalent: ""
            )
            detailsItem.target = self
            detailsItem.state = detailsVisible(providerName) ? .on : .off
            addSoftRow(detailsItem, to: submenu)
            submenu.addItem(.separator())

            let disconnectItem = NSMenuItem(
                title: providerName == "Codex" ? text.disconnectCodex : text.disconnectClaude,
                action: providerName == "Codex"
                    ? #selector(disconnectCodex)
                    : #selector(disconnectClaude),
                keyEquivalent: ""
            )
            disconnectItem.target = self
            addSoftRow(disconnectItem, to: submenu, keepsMenuOpen: false, role: .button)

            rootItem.submenu = submenu
            soften(rootItem)
            menu.addItem(rootItem)
        }
    }

    private func addProvider(
        _ usage: ProviderUsage,
        collectionEnabled: Bool,
        detailsVisible: Bool,
        hostsQuickControls: Bool
    ) {
        let plan = ProviderDetailPresentationPolicy.card(
            collectionEnabled: collectionEnabled,
            detailsVisible: detailsVisible,
            hasIssue: usage.error != nil
        )

        var rows: [(title: NSAttributedString, history: [UsageHistorySample])] = []
        for (position, window) in usage.windows.enumerated() {
            let samples = plan.showsDetails && usageHistoryEnabled
                ? usageHistory[historyKey(providerName: usage.name, windowKind: window.kind)] ?? []
                : []
            rows.append((windowTitle(text.usageWindowLabel(window, position: position), window), samples))
        }
        // Keep active issues visible in compact mode, with a shorter status line.
        if let error = usage.error, plan.showsOperationalIssue {
            if plan.showsDetails, let lastSuccessfulAt = usage.lastSuccessfulAt, usage.isStale {
                rows.append((staleTitle(error, lastSuccessfulAt: lastSuccessfulAt), []))
            } else {
                rows.append((errorTitle(error), []))
            }
        }

        let width: CGFloat = 276
        let rowLineCounts = rows.map { row in
            row.title.string.split(separator: "\n", omittingEmptySubsequences: false).count
        }
        let rowHeights = rowLineCounts.map { lines in
            lines > 1 ? CGFloat(20 * lines) : CGFloat(25)
        }
        let historyHeights = rows.map { $0.history.isEmpty ? CGFloat(0) : CGFloat(58) }
        let height = 46 + rowHeights.reduce(0, +) + historyHeights.reduce(0, +)
        let container = NSView(frame: NSRect(x: 0, y: 0, width: width, height: height))

        if let icon = providerIcon(for: usage.name, size: 18) {
            let imageView = NSImageView(frame: NSRect(x: 12, y: height - 31, width: 18, height: 18))
            imageView.image = icon
            imageView.imageScaling = .scaleProportionallyDown
            container.addSubview(imageView)
        }

        let title = NSTextField(
            labelWithString: plan.showsPausedMarker ? "\(usage.name) · \(text.paused)" : usage.name
        )
        title.font = MenuTypography.rounded(15, .bold)
        title.textColor = .labelColor
        // The first card lends the right end of its title row to the menu's
        // quick controls; the title stops short of them. They are menu chrome,
        // not part of this provider: nothing about the card's own content
        // changes, and every other card keeps the full row.
        let titleRight = hostsQuickControls ? Self.quickControlsLeft : width - 12
        title.frame = NSRect(x: 38, y: height - 34, width: titleRight - 38, height: 23)
        container.addSubview(title)
        if hostsQuickControls {
            addQuickControls(to: container, centerY: height - 22)
        }

        var rowTop = height - 42
        for (index, rowData) in rows.enumerated() {
            let rowHeight = rowHeights[index]
            rowTop -= rowHeight
            let row = NSTextField(labelWithAttributedString: rowData.title)
            row.maximumNumberOfLines = max(2, rowLineCounts[index])
            row.lineBreakMode = .byWordWrapping
            row.frame = NSRect(
                x: 14,
                y: rowTop,
                width: width - 28,
                height: rowHeight
            )
            container.addSubview(row)

            guard let latestSample = rowData.history.last else { continue }
            rowTop -= historyHeights[index]
            let historyModel = UsageHistoryChartModel(samples: rowData.history)
            let historyRange = text.usageHistoryRange(historyModel.recordedDuration)
            let historySummary = text.usageHistorySummary(historyModel)
            let historyLabel = NSTextField(labelWithString: historyRange)
            historyLabel.font = MenuTypography.rounded(10, .semibold)
            historyLabel.textColor = .secondaryLabelColor
            historyLabel.frame = NSRect(x: 14, y: rowTop + 43, width: width - 28, height: 13)
            container.addSubview(historyLabel)

            let summaryLabel = NSTextField(labelWithString: historySummary)
            summaryLabel.font = MenuTypography.rounded(9.5)
            summaryLabel.textColor = .secondaryLabelColor
            summaryLabel.lineBreakMode = .byTruncatingTail
            summaryLabel.frame = NSRect(x: 14, y: rowTop + 30, width: width - 28, height: 12)
            container.addSubview(summaryLabel)

            let graph = UsageSparklineView(
                frame: NSRect(x: 14, y: rowTop + 6, width: width - 28, height: 22),
                samples: rowData.history,
                lineColor: remainingColor(latestSample.remainingPercent)
            )
            graph.setAccessibilityLabel(historyRange)
            graph.setAccessibilityValue(historySummary)
            // Each graph owns its hover state and updates only its own sibling
            // summary label. `localizer` is a value copy, so the closure holds
            // neither this delegate nor the graph strongly.
            let localizer = text
            graph.onHoveredSampleChanged = { [weak graph, weak summaryLabel] sample in
                let value: String
                if let sample {
                    value = localizer.usageHistoryHover(
                        recordedAt: sample.recordedAt,
                        remainingPercent: sample.remainingPercent
                    )
                } else {
                    value = historySummary
                }
                summaryLabel?.stringValue = value
                graph?.setAccessibilityValue(value)
            }
            container.addSubview(graph)
        }

        let item = NSMenuItem()
        item.view = container
        menu.addItem(item)
    }

    private func windowTitle(_ label: String, _ window: UsageWindow) -> NSAttributedString {
        let remainingPercent = min(100, max(0, 100 - window.usedPercent))
        let prefix = "\(label): "
        let remaining = text.remaining(remainingPercent)
        var displayText = prefix + remaining
        if let resetLine = text.resetDisplay(window.resetsAt) {
            displayText += "\n\(resetLine)"
        }
        let attributed = NSMutableAttributedString(
            string: displayText,
            attributes: [
                .font: MenuTypography.rounded(13),
                .foregroundColor: NSColor.labelColor
            ]
        )
        attributed.addAttributes(
            [
                .font: MenuTypography.rounded(13, .bold),
                .foregroundColor: remainingColor(remainingPercent)
            ],
            range: NSRange(location: prefix.utf16.count, length: remaining.utf16.count)
        )
        if let lineBreak = displayText.firstIndex(of: "\n") {
            let resetStart = displayText.index(after: lineBreak)
            attributed.addAttributes(
                [
                    .font: MenuTypography.rounded(12),
                    .foregroundColor: NSColor.secondaryLabelColor
                ],
                range: NSRange(resetStart..<displayText.endIndex, in: displayText)
            )
        }
        return attributed
    }

    private func errorTitle(_ issue: ProviderIssue) -> NSAttributedString {
        let informational: Bool
        switch issue {
        case .refreshing, .noData: informational = true
        default: informational = false
        }
        return NSAttributedString(
            string: text.issue(issue),
            attributes: [
                .font: MenuTypography.rounded(13),
                .foregroundColor: informational ? NSColor.secondaryLabelColor : NSColor.systemRed
            ]
        )
    }

    private func staleTitle(_ issue: ProviderIssue, lastSuccessfulAt: Date) -> NSAttributedString {
        NSAttributedString(
            string: text.staleData(
                lastSuccessfulTime: formattedTime(lastSuccessfulAt),
                issue: issue
            ),
            attributes: [
                .font: MenuTypography.rounded(11),
                .foregroundColor: NSColor.systemOrange
            ]
        )
    }

    private func remainingColor(_ percent: Int) -> NSColor {
        guard usageColorsEnabled else { return .labelColor }
        switch usageAlertPolicy.level(for: percent) {
        case .critical: return .systemRed
        case .warning: return .systemOrange
        case .normal: return .systemGreen
        }
    }

    private func statusColor(for level: UsageAlertLevel) -> NSColor {
        switch level {
        case .critical: return .systemRed
        case .warning: return .systemOrange
        case .normal: return .labelColor
        }
    }

    private func providerIcon(for providerName: String, size: CGFloat) -> NSImage? {
        let appPaths: [String]
        let fallbackSymbol: String
        switch providerName {
        case "Codex":
            appPaths = ["/Applications/Codex.app", "/Applications/ChatGPT.app"]
            fallbackSymbol = "ellipsis.curlybraces"
        case "Claude Code":
            appPaths = ["/Applications/Claude.app"]
            fallbackSymbol = "sparkles"
        default:
            appPaths = []
            fallbackSymbol = "gauge.with.dots.needle.33percent"
        }

        if let appPath = appPaths.first(where: { FileManager.default.fileExists(atPath: $0) }),
           let icon = NSWorkspace.shared.icon(forFile: appPath).copy() as? NSImage {
            icon.size = NSSize(width: size, height: size)
            return icon
        }

        let symbol = NSImage(systemSymbolName: fallbackSymbol, accessibilityDescription: providerName)
        symbol?.size = NSSize(width: size, height: size)
        symbol?.isTemplate = true
        return symbol
    }

    @objc private func quit() {
        claudeSignIn.cancel()
        NSApp.terminate(nil)
    }

    @objc private func signInToClaude() {
        guard !claudeSignIn.isRunning else { return }
        claudeSignIn.start { [weak self] in
            guard let self else { return }
            self.rebuildMenu()
            self.refresh()
        }
        rebuildMenu()
    }

    @objc private func connectCodex() {
        switch ExecutableLocator.codex() {
        case .found:
            break
        case .untrusted:
            showConnectionError(
                title: text.codexUntrustedTitle,
                message: text.codexUntrustedMessage
            )
            return
        case .missing:
            showConnectionError(
                title: text.codexNotFoundTitle,
                message: text.codexNotFoundMessage
            )
            return
        }
        let wasEmpty = connectedProviderNames.isEmpty
        codexConnected = true
        // Connecting always resumes collection: a pause stored before the
        // provider was disconnected must never come back with it.
        codexCollectionEnabled = true
        bumpGeneration(for: "Codex")
        if wasEmpty { selectedProviderName = "Codex" }
        configureStatusPresentationTimer()
        updateStatusTitle()
        rebuildMenu()
        refresh()
    }

    @objc private func connectClaude() {
        switch ExecutableLocator.claude() {
        case .found:
            break
        case .untrusted:
            showConnectionError(
                title: text.claudeUntrustedTitle,
                message: text.claudeUntrustedMessage
            )
            return
        case .missing:
            showConnectionError(
                title: text.claudeNotFoundTitle,
                message: text.claudeNotFoundMessage
            )
            return
        }

        let alert = NSAlert()
        alert.messageText = text.connectClaudeTitle
        alert.informativeText = text.connectClaudeMessage
        alert.alertStyle = .informational
        alert.addButton(withTitle: text.connect)
        alert.addButton(withTitle: text.cancel)
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        let wasEmpty = connectedProviderNames.isEmpty
        claudeConnected = true
        // As for Codex: reconnecting resumes collection unconditionally.
        claudeCollectionEnabled = true
        bumpGeneration(for: "Claude Code")
        if wasEmpty { selectedProviderName = "Claude Code" }
        configureStatusPresentationTimer()
        updateStatusTitle()
        rebuildMenu()
        refresh()
    }

    @objc private func disconnectCodex() { disconnectProvider("Codex") { self.codexConnected = false } }
    @objc private func disconnectClaude() { disconnectProvider("Claude Code") { self.claudeConnected = false } }

    /// The menu's collection toggles. They only invert the stored state and hand
    /// it to the one runtime path — everything else about pausing and resuming
    /// (the generation bump, the pending-rise clearing, the coalesced refresh)
    /// belongs there, not here.
    @objc private func toggleCodexCollection() { toggleCollection(for: "Codex") }
    @objc private func toggleClaudeCollection() { toggleCollection(for: "Claude Code") }

    private func toggleCollection(for providerName: String) {
        setCollectionEnabled(!collectionEnabled(providerName), forProvider: providerName)
        configureStatusPresentationTimer()
        updateStatusTitle()
        rebuildMenu()
    }

    /// The menu's detail toggles. They invert the stored preference and hand it
    /// to the one presentation path. Unlike the collection toggles they have
    /// nothing else to arrange: the status title and the rotation timer read
    /// eligibility, which this preference has no part in.
    @objc private func toggleCodexDetails() { toggleDetailsVisible(for: "Codex") }
    @objc private func toggleClaudeDetails() { toggleDetailsVisible(for: "Claude Code") }

    private func toggleDetailsVisible(for providerName: String) {
        setDetailsVisible(!detailsVisible(providerName), forProvider: providerName)
    }

    private func disconnectProvider(_ providerName: String, clearPreference: () -> Void) {
        let previousSelection = selectedProviderName
        clearPreference()
        // Invalidates any read still in flight, so a result that arrives after
        // this point cannot bring the disconnected provider back.
        bumpGeneration(for: providerName)
        // Drop the live usage and menu-display state for the provider. Usage
        // history is intentionally kept (the "Clear history" item removes it).
        usages.removeValue(forKey: providerName)
        displayFilter.forget(provider: providerName)

        let remaining = connectedProviderNames
        selectedProviderName = ProviderConnectionTransition.selection(
            afterDisconnecting: providerName,
            remaining: remaining,
            previousSelection: previousSelection
        )
        if !ProviderConnectionTransition.autoRotateStaysEnabled(
            remainingCount: remaining.count,
            wasEnabled: autoRotateProviders
        ) {
            autoRotateProviders = false
        }
        configureStatusPresentationTimer()
        updateStatusTitle()
        // The provider's measurement is gone from the wire the moment it is
        // gone from the Mac, rather than at the next refresh.
        rebuildMenu()
    }

    @objc private func selectStatusProvider(_ sender: SoftSegmentedControl) {
        // The list this control was built from, not a freshly derived one.
        let providerNames = selectorProviderNames
        let supportsAutomatic = providerNames.count > 1
        if supportsAutomatic && sender.selectedSegment == 0 {
            autoRotateProviders = true
            rotatingProviderIndex = providerNames.firstIndex(of: selectedProviderName ?? "") ?? 0
        } else {
            let providerIndex = sender.selectedSegment - (supportsAutomatic ? 1 : 0)
            guard providerNames.indices.contains(providerIndex) else { return }
            autoRotateProviders = false
            rotatingProviderIndex = providerIndex
            selectedProviderName = providerNames[providerIndex]
        }
        configureStatusPresentationTimer()
        updateStatusTitle()
    }

    @objc private func toggleResetInMenuBar() {
        showResetInMenuBar.toggle()
        configureStatusPresentationTimer()
        updateStatusTitle()
        rebuildMenu()
    }

    @objc private func toggleUsageColors() {
        usageColorsEnabled.toggle()
        updateStatusTitle()
        rebuildMenu()
    }

    @objc private func selectUsageAlertPreset(_ sender: NSMenuItem) {
        guard
            let raw = sender.representedObject as? String,
            let preset = UsageAlertPreset(rawValue: raw)
        else { return }
        usageAlertPreset = preset
        updateStatusTitle()
        rebuildMenu()
    }

    @objc private func selectRefreshInterval(_ sender: NSMenuItem) {
        guard
            let raw = sender.representedObject as? String,
            let interval = UsageRefreshInterval(rawValue: raw),
            interval != refreshInterval
        else { return }
        refreshInterval = interval
        configureRefreshTimer()
        rebuildMenu()
    }

    @objc private func toggleUsageHistory() {
        usageHistoryEnabled.toggle()
        // Switching history back on prunes what aged out while it was off. It
        // must not turn the cached readings into samples: nothing was measured
        // by flipping a switch.
        if usageHistoryEnabled { maintainUsageHistoryRetention(at: Date()) }
        rebuildMenu()
    }

    @objc private func toggleWeeklyHistory() {
        weeklyHistoryEnabled.toggle()
        retainWeeklyHistory(at: Date())
        rebuildMenu()
    }

    @objc private func showWeeklyHistory() {
        retainWeeklyHistory(at: Date())
        weeklyHistoryWindow.update(history: weeklyHistory, text: text, recording: weeklyHistoryEnabled)
        NSApp.activate(ignoringOtherApps: true)
        weeklyHistoryWindow.showWindow(nil)
        weeklyHistoryWindow.window?.makeKeyAndOrderFront(nil)
    }

    @objc private func clearWeeklyUsageHistory() {
        weeklyHistory.removeAll()
        UserDefaults.standard.removeObject(forKey: PreferenceKey.weeklyHistoryData)
        rebuildMenu()
    }

    @objc private func clearUsageHistory() {
        usageHistory.removeAll()
        UserDefaults.standard.removeObject(forKey: PreferenceKey.usageHistoryData)
        UserDefaults.standard.removeObject(forKey: PreferenceKey.legacyUsageHistoryData)
        rebuildMenu()
    }

    @objc private func copyDiagnostics(_ sender: Any?) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(diagnosticsSummary(), forType: .string)
        // The menu stays open now, so the button itself confirms the copy.
        guard let button = sender as? NSButton else { return }
        let configuration = NSImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        let description = text.copyDiagnostics
        func show(_ symbolName: String, _ title: String, on button: NSButton) {
            button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: description)?
                .withSymbolConfiguration(configuration)
            button.title = title
        }
        show("checkmark", text.copied, on: button)
        NSAccessibility.post(
            element: button,
            notification: .announcementRequested,
            userInfo: [.announcement: text.copied]
        )
        let idleTitle = text.diagnosticsShort
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak button] in
            if let button { show("doc.on.doc", idleTitle, on: button) }
        }
    }

    private func diagnosticsSummary() -> String {
        let system = ProcessInfo.processInfo.operatingSystemVersion
        let lastRefresh = lastUpdated.map { ISO8601DateFormatter().string(from: $0) } ?? "never"
        var lines = [
            "UsageBar \(AppMetadata.version) (\(AppMetadata.build))",
            "macOS \(system.majorVersion).\(system.minorVersion).\(system.patchVersion)",
            "language=\(language.rawValue)",
            "last_refresh=\(lastRefresh)",
            "history_enabled=\(usageHistoryEnabled)",
            "history_series=\(usageHistory.count)",
            "history_samples=\(usageHistory.values.reduce(0) { $0 + $1.count })"
        ]

        for providerName in ["Codex", "Claude Code"] {
            let connected = self.connected(providerName)
            // Reported separately from `connected` on purpose: a deliberately
            // paused provider must not read as a connected one that stopped
            // producing data, which is what support would otherwise chase.
            let collecting = ProviderCollectionPolicy.isEligible(
                connected: connected,
                collectionEnabled: collectionEnabled(providerName)
            )
            let executableState: String
            let lookup = providerName == "Codex"
                ? ExecutableLocator.codex()
                : ExecutableLocator.claude()
            switch lookup {
            case .found: executableState = "trusted"
            case .untrusted: executableState = "untrusted"
            case .missing: executableState = "missing"
            }
            let usage = usages[providerName]
            let state: String
            if usage?.isStale == true {
                state = "stale"
            } else if usage?.error != nil {
                state = "error"
            } else if usage?.windows.isEmpty == false {
                state = "fresh"
            } else {
                state = "no_data"
            }
            let windowKinds = usage?.windows.map { $0.kind.historyKey }.joined(separator: ",") ?? "none"
            let issue = usage?.error?.diagnosticCode ?? "none"
            let key = providerName == "Codex" ? "codex" : "claude"
            lines.append(
                "\(key)=connected:\(connected),collecting:\(collecting)"
                    + ",executable:\(executableState),state:\(state),windows:\(windowKinds),issue:\(issue)"
            )
        }
        return lines.joined(separator: "\n")
    }

    @objc private func toggleLaunchAtLogin() {
        let service = SMAppService.mainApp
        if service.status == .requiresApproval {
            // Settings and alerts opened inside the menu's tracking loop stay
            // behind it; close the menu first, as the old plain row did.
            menu.cancelTracking()
            DispatchQueue.main.async { SMAppService.openSystemSettingsLoginItems() }
            return
        }
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
            rebuildMenu()
        } catch {
            menu.cancelTracking()
            let message = error.localizedDescription
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.showConnectionError(title: self.text.loginItemFailed, message: message)
            }
        }
    }

    @objc private func toggleLanguage() {
        language = language == .turkish ? .english : .turkish
        updateStatusTitle()
        rebuildMenu()
    }

    private func showConnectionError(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: text.ok)
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    private func formattedTime(_ date: Date) -> String {
        text.localTime(date)
    }
}

private func testStandaloneCodexLookup() throws -> Bool {
    let files = FileManager.default
    let temp = try ProviderProcessContext.prepare(Process()).resolvingSymlinksInPath()
    defer { try? files.removeItem(at: temp) }
    let home = temp.path
    let localBin = home + "/.local/bin"
    let command = localBin + "/codex"
    let standalone = home + "/.codex/packages/standalone"
    let version = "0.167.1-aarch64-apple-darwin"
    let release = standalone + "/releases/" + version
    let otherRelease = standalone + "/releases-other/" + version
    let binary = release + "/bin/codex"
    let current = standalone + "/current"
    let outside = home + "/.codex/codex"

    for path in [command, binary, outside, otherRelease + "/bin/codex"] {
        try files.createDirectory(
            atPath: (path as NSString).deletingLastPathComponent,
            withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o755]
        )
        try Data().write(to: URL(fileURLWithPath: path))
        try files.setAttributes([.posixPermissions: 0o755], ofItemAtPath: path)
    }

    func replaceWithLink(_ path: String, to target: String) throws {
        if (try? files.attributesOfItem(atPath: path)) != nil {
            try files.removeItem(atPath: path)
        }
        try files.createSymbolicLink(atPath: path, withDestinationPath: target)
    }

    func isUntrusted() -> Bool {
        if case .untrusted = ExecutableLocator.localCodex(in: home) { return true }
        return false
    }

    func changeACL(_ path: String, _ arguments: [String]) throws -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/chmod")
        process.arguments = ["-h"] + arguments + [path]
        try process.run()
        process.waitUntilExit()
        return process.terminationStatus == 0
    }

    defer { _ = try? changeACL(home, ["-N"]) }
    guard ExecutableLocator.localCodex(in: home).path == command else { return false }
    guard
        try changeACL(home, ["+a", "everyone deny delete"]),
        try changeACL(command, ["+a", "everyone allow read"]),
        ExecutableLocator.localCodex(in: home).path == command,
        try changeACL(command, ["+a", "everyone allow write"]),
        isUntrusted()
    else { return false }

    try replaceWithLink(command, to: binary)
    guard ExecutableLocator.localCodex(in: home).path == binary else { return false }

    try replaceWithLink(command, to: current + "/bin/codex")
    for target in [release, "releases/" + version] {
        try replaceWithLink(current, to: target)
        guard ExecutableLocator.localCodex(in: home).path == binary else { return false }
    }
    try replaceWithLink(current, to: otherRelease)
    guard isUntrusted() else { return false }

    for target in [outside, otherRelease + "/bin/codex", standalone + "/releases/../releases/" + version + "/bin/codex"] {
        try replaceWithLink(command, to: target)
        guard isUntrusted() else { return false }
    }
    try replaceWithLink(command, to: binary)
    for (path, unsafeMode) in [(binary, 0o775), (binary, 0o757), (binary, 0o644),
                               (release, 0o775), (localBin, 0o777)] {
        try files.setAttributes([.posixPermissions: unsafeMode], ofItemAtPath: path)
        guard isUntrusted() else { return false }
        try files.setAttributes([.posixPermissions: 0o755], ofItemAtPath: path)
    }

    try replaceWithLink(command, to: current + "/bin/codex")
    try replaceWithLink(current, to: "releases/" + version)
    for (path, permission) in [(binary, "append"), (release, "delete_child"),
                               (localBin, "add_file"), (command, "delete"),
                               (current, "writesecurity")] {
        guard
            try changeACL(path, ["+a", "everyone allow " + permission]),
            isUntrusted(),
            try changeACL(path, ["-N"]),
            ExecutableLocator.localCodex(in: home).path == binary
        else { return false }
    }

    try replaceWithLink(binary, to: outside)
    guard isUntrusted() else { return false }
    try replaceWithLink(release, to: otherRelease)
    return isUntrusted()
}

private func runSelfTest() -> Int32 {
    let turkish = Localizer(language: .turkish)
    let english = Localizer(language: .english)
    let durationOrigin = Date(timeIntervalSince1970: 1_000_000)
    // Built from local components so the expected wall-clock text holds in any
    // time zone, and compared with an explicit `now` so the countdown cannot
    // drift while the test runs. English is checked in two pieces, because the
    // system's am/pm separator is not stable.
    var resetComponents = DateComponents()
    resetComponents.year = 2026
    resetComponents.month = 8
    resetComponents.day = 24
    resetComponents.hour = 18
    resetComponents.minute = 45
    let resetSample = Calendar(identifier: .gregorian).date(from: resetComponents) ?? durationOrigin
    let beforeReset = resetSample.addingTimeInterval(-(3 * 3_600 + 12 * 60))
    let englishReset = english.resetDisplay(resetSample, now: beforeReset) ?? ""
    guard
        turkish.remaining(59) == "%59 kaldı",
        english.remaining(59) == "59% remaining",
        english.remainingTooltip(provider: "Codex", percent: 59) == "Codex: 59% remaining",
        turkish.appVersion("1.7.0", "22") == "Sürüm 1.7.0 (yapı 22)",
        english.appVersion("1.7.0", "22") == "Version 1.7.0 (build 22)",
        AppLanguage.preferred(from: ["tr-TR", "en-US"]) == .turkish,
        AppLanguage.preferred(from: ["en-US", "tr-TR"]) == .english,
        AppLanguage.preferred(from: []) == .english,
        turkish.issue(.claudeNotLoggedIn)
            == "Claude Code'a giriş yapılmamış\nTerminal'de çalıştırın: claude auth login\nya da aşağıdan Claude'a giriş yapın",
        english.issue(.claudeNotLoggedIn)
            == "Claude Code is not signed in\nRun in Terminal: claude auth login\nor use the Sign in to Claude button",
        // Each line of the sign-in message must fit the card's text width on
        // its own; the row is sized by line count, so a wrapped line would clip.
        [turkish, english].allSatisfy({ localizer in
            localizer.issue(.claudeNotLoggedIn).split(separator: "\n").allSatisfy({ line in
                (String(line) as NSString).size(withAttributes: [.font: MenuTypography.rounded(13)]).width < 240
            })
        }),
        turkish.claudeSignIn == "Claude'a giriş yap…",
        english.claudeSignIn == "Sign in to Claude…",
        turkish.claudeSignInWaiting == "Tarayıcıda giriş bekleniyor…",
        english.claudeSignInWaiting == "Waiting for sign-in in your browser…",
        english.relativeReset(
            durationOrigin.addingTimeInterval(3_600 + 15 * 60),
            now: durationOrigin
        ) == "1h 15m",
        english.relativeReset(
            durationOrigin.addingTimeInterval(6 * 86_400 + 21 * 3_600),
            now: durationOrigin
        ) == "6d 21h",
        // The detailed line adds the clock time; the menu bar keeps the
        // countdown alone.
        turkish.resetDisplay(resetSample, now: beforeReset) == "Sıfırlama: 18:45 · 3sa 12dk",
        englishReset.hasPrefix("Resets: 6:45"),
        englishReset.hasSuffix("· 3h 12m"),
        turkish.relativeReset(resetSample, now: beforeReset) == "3sa 12dk",
        // A window without a reset instant has no line, and a reset that is
        // already due shows only the localized "now".
        turkish.resetDisplay(nil, now: beforeReset) == nil,
        english.resetDisplay(nil, now: beforeReset) == nil,
        turkish.resetDisplay(resetSample, now: resetSample) == "Sıfırlama: şimdi",
        english.resetDisplay(resetSample, now: resetSample.addingTimeInterval(3_600)) == "Resets: now",
        // A reset still ahead keeps its clock even in the final minute, where
        // the countdown has already floored to "now". Due-ness comes from the
        // instants, not from the rounded countdown.
        turkish.resetDisplay(resetSample, now: resetSample.addingTimeInterval(-59))
            == "Sıfırlama: 18:45 · şimdi",
        turkish.relativeReset(resetSample, now: resetSample.addingTimeInterval(-59)) == "şimdi",
        turkish.resetDisplay(resetSample, now: resetSample.addingTimeInterval(-60))
            == "Sıfırlama: 18:45 · 1dk"
    else {
        fputs("Dil testi başarısız\n", stderr)
        return 1
    }

    let balancedAlerts = UsageAlertPolicy(isEnabled: true, preset: .balanced)
    let disabledAlerts = UsageAlertPolicy(isEnabled: false, preset: .early)
    guard
        balancedAlerts.level(for: 21) == .normal,
        balancedAlerts.level(for: 20) == .warning,
        balancedAlerts.level(for: 11) == .warning,
        balancedAlerts.level(for: 10) == .critical,
        balancedAlerts.level(for: -1) == .critical,
        disabledAlerts.level(for: 0) == .normal
    else {
        fputs("Kullanım renk eşiği testi başarısız\n", stderr)
        return 1
    }

    let historyOrigin = Date(timeIntervalSince1970: 2_000_000)
    let historyWithExpiredSample = [
        UsageHistorySample(
            recordedAt: historyOrigin.addingTimeInterval(-UsageHistoryModel.retentionInterval - 1),
            remainingPercent: 95
        ),
        UsageHistorySample(recordedAt: historyOrigin.addingTimeInterval(-120), remainingPercent: 80)
    ]
    let prunedHistory = UsageHistoryModel.adding(
        remainingPercent: 70,
        at: historyOrigin,
        to: historyWithExpiredSample
    )
    let replacedHistory = UsageHistoryModel.adding(
        remainingPercent: 65,
        at: historyOrigin.addingTimeInterval(30),
        to: prunedHistory
    )
    let encodedHistory = UsageHistoryModel.encode(["Codex": replacedHistory])
    let decodedHistory = UsageHistoryModel.decode(encodedHistory)
    let sanitizedHistory = UsageHistoryModel.sanitized([
        "Codex|weekly": [
            UsageHistorySample(recordedAt: historyOrigin.addingTimeInterval(-120), remainingPercent: 140),
            UsageHistorySample(recordedAt: historyOrigin.addingTimeInterval(-90), remainingPercent: -20),
            UsageHistorySample(recordedAt: historyOrigin.addingTimeInterval(120), remainingPercent: 50)
        ]
    ], now: historyOrigin)
    let flatChart = UsageHistoryChartModel(samples: [
        UsageHistorySample(recordedAt: historyOrigin, remainingPercent: 33)
    ])
    let changingChart = UsageHistoryChartModel(samples: [
        UsageHistorySample(recordedAt: historyOrigin, remainingPercent: 33),
        UsageHistorySample(recordedAt: historyOrigin.addingTimeInterval(35 * 60), remainingPercent: 31)
    ])
    let resetChart = UsageHistoryChartModel(samples: [
        UsageHistorySample(recordedAt: historyOrigin, remainingPercent: 20),
        UsageHistorySample(recordedAt: historyOrigin.addingTimeInterval(60), remainingPercent: 19),
        UsageHistorySample(recordedAt: historyOrigin.addingTimeInterval(120), remainingPercent: 90)
    ])
    let noisyChart = UsageHistoryChartModel(samples: [33, 34, 33, 32, 31].enumerated().map {
        UsageHistorySample(
            recordedAt: historyOrigin.addingTimeInterval(Double($0.offset * 60)),
            remainingPercent: $0.element
        )
    })
    // Built from local components so the expected wall-clock text holds in any
    // time zone. English keeps its 12-hour form; only the Turkish string is
    // compared whole, because the system's am/pm separator is not stable.
    var hoverComponents = DateComponents()
    hoverComponents.year = 2026
    hoverComponents.month = 7
    hoverComponents.day = 27
    hoverComponents.hour = 19
    hoverComponents.minute = 22
    let hoverSample = Calendar(identifier: .gregorian).date(from: hoverComponents) ?? historyOrigin
    let englishHover = english.usageHistoryHover(recordedAt: hoverSample, remainingPercent: 47)
    guard
        prunedHistory.count == 2,
        replacedHistory.count == 2,
        replacedHistory.last?.remainingPercent == 65,
        decodedHistory["Codex"] == replacedHistory,
        sanitizedHistory["Codex|weekly"]?.count == 1,
        sanitizedHistory["Codex|weekly"]?.first?.remainingPercent == 0,
        flatChart.lowerBound == 28,
        flatChart.upperBound == 38,
        changingChart.delta == -2,
        // The chart restarts at the reset: only the post-reset sample is shown.
        resetChart.displaySamples.map(\.remainingPercent) == [90],
        resetChart.delta == nil,
        noisyChart.samples.map(\.remainingPercent) == [33, 34, 33, 32, 31],
        noisyChart.displaySamples.map(\.remainingPercent) == [33, 33, 33, 32, 31],
        turkish.usageHistoryRange(changingChart.recordedDuration) == "Son 35 dk",
        english.usageHistoryRange(changingChart.recordedDuration) == "Last 35m",
        english.usageHistorySummary(changingChart) == "33% → 31% · change -2",
        // Chart hover snaps to a drawn sample; it never interpolates.
        changingChart.nearestDisplaySample(toNormalizedX: 0)?.remainingPercent == 33,
        changingChart.nearestDisplaySample(toNormalizedX: 1)?.remainingPercent == 31,
        changingChart.nearestDisplaySample(toNormalizedX: -4)?.remainingPercent == 33,
        flatChart.nearestDisplaySample(toNormalizedX: 0.5)?.remainingPercent == 33,
        // Pre-reset samples are not on the chart, so hover cannot reach them.
        resetChart.nearestDisplaySample(toNormalizedX: 0)?.remainingPercent == 90,
        turkish.usageHistoryHover(recordedAt: hoverSample, remainingPercent: 47) == "19:22 · %47 kaldı",
        englishHover.hasPrefix("7:22"),
        englishHover.hasSuffix("· 47% remaining")
    else {
        fputs("Yerel kullanım geçmişi testi başarısız\n", stderr)
        return 1
    }

    let weeklyChart = UsageHistoryChartModel(samples: resetChart.samples, startsAtLatestReset: false)
    guard
        weeklyChart.displaySamples.map(\.remainingPercent) == [20, 19, 90],
        weeklyChart.lowerBound == 0, weeklyChart.upperBound == 100,
        turkish.recordWeeklyHistory != english.recordWeeklyHistory,
        turkish.weeklyHistoryHelp != english.weeklyHistoryHelp
    else {
        fputs("Haftalık geçmiş testi başarısız\n", stderr)
        return 1
    }

    // Eski snapshot geri sıçraması (33 → 38) gösterimde bekletilmeli; kalıcı
    // artış ise doğrulanınca kabul edilmeli.
    func renderedRemaining(_ raw: [Int]) -> [Int] {
        var displayed: Int?
        var pendingRise: Int?
        var pendingCount = 0
        return raw.map { value in
            let decision = UsageDisplayNoiseFilter.decide(
                raw: value,
                previouslyDisplayed: displayed,
                pendingRise: pendingRise,
                pendingCount: pendingCount
            )
            displayed = decision.displayed
            pendingRise = decision.pendingRise
            pendingCount = decision.pendingCount
            return decision.displayed
        }
    }
    guard
        renderedRemaining([33, 38, 33]) == [33, 33, 33],
        renderedRemaining([33, 38, 38, 38]) == [33, 33, 33, 38],
        renderedRemaining([4, 100, 98]) == [4, 100, 98]
    else {
        fputs("Kullanım gösterim filtresi testi başarısız\n", stderr)
        return 1
    }

    // Toplama yaşam döngüsü: paketlenmiş ikili dosyanın da duraklatılmış
    // sağlayıcıyı başlatmadığını, eski nesilli sonucu reddettiğini ve
    // önbelleği ölçüm saymadığını doğrular.
    var pendingCollectionRefresh = PendingCollectionRefresh()
    let coalescedWhileBusy = pendingCollectionRefresh.requestCollection(isRefreshing: true)
    let coalescedTwice = pendingCollectionRefresh.requestCollection(isRefreshing: true)
    let coalescedFollowUp = pendingCollectionRefresh.consume()
    let coalescedRearm = pendingCollectionRefresh.consume()

    // Bekletilen 33 → 38 yükselişi, Codex duraklatılıp başka sağlayıcılar
    // yenilenirken ilerlememeli; duraklatmada gösterilen değer korunmalı.
    let pausedSeriesKey = UsageHistoryRecorder.seriesKey(providerName: "Codex", windowKind: .weekly)
    var pausedFilter = UsageDisplayFilterState()
    pausedFilter.advance(key: pausedSeriesKey, raw: 33)
    pausedFilter.advance(key: pausedSeriesKey, raw: 38)
    let heldRiseCount = pausedFilter.pendingCount(forKey: pausedSeriesKey)
    pausedFilter.clearPendingRise(forProvider: "Codex")

    let measuredWindow = UsageWindow(
        kind: .weekly,
        usedPercent: 40,
        resetsAt: nil,
        durationMinutes: 10_080
    )
    let measurement = ProviderUsage(name: "Codex", windows: [measuredWindow], error: nil)
        .markedSuccessful(at: historyOrigin)
    let recordedFromMeasurement = UsageHistoryRecorder.recording(
        [:],
        measurements: ["Codex": measurement],
        at: historyOrigin
    )
    let recordedFromNothing = UsageHistoryRecorder.recording(
        [:],
        measurements: [:],
        at: historyOrigin
    )

    guard
        ProviderCollectionPolicy.action(connected: true, collectionEnabled: true) == .collect,
        ProviderCollectionPolicy.action(connected: true, collectionEnabled: false) == .retainCache,
        ProviderCollectionPolicy.action(connected: false, collectionEnabled: true) == .dropCache,
        ProviderCollectionPolicy.action(connected: false, collectionEnabled: false) == .dropCache,
        ProviderCollectionPolicy.collectsUsage([.retainCache, .dropCache]) == false,
        ProviderCollectionPolicy.collectsUsage([.retainCache, .collect]),
        ProviderCollectionPolicy.shouldAccept(
            connected: true,
            collectionEnabled: true,
            launchGeneration: 7,
            currentGeneration: 7
        ),
        ProviderCollectionPolicy.shouldAccept(
            connected: true,
            collectionEnabled: true,
            launchGeneration: 6,
            currentGeneration: 7
        ) == false,
        ProviderCollectionPolicy.shouldAccept(
            connected: true,
            collectionEnabled: false,
            launchGeneration: 7,
            currentGeneration: 7
        ) == false,
        ProviderCollectionPolicy.shouldAccept(
            connected: false,
            collectionEnabled: true,
            launchGeneration: 7,
            currentGeneration: 7
        ) == false,
        coalescedWhileBusy == false,
        coalescedTwice == false,
        coalescedFollowUp,
        coalescedRearm == false,
        pendingCollectionRefresh.requestCollection(isRefreshing: false),
        heldRiseCount == 1,
        pausedFilter.displayedValue(forKey: pausedSeriesKey) == 33,
        pausedFilter.pendingRise(forKey: pausedSeriesKey) == nil,
        pausedFilter.pendingCount(forKey: pausedSeriesKey) == 0,
        recordedFromMeasurement[pausedSeriesKey]?.count == 1,
        recordedFromMeasurement[pausedSeriesKey]?.first?.remainingPercent == 60,
        recordedFromNothing.isEmpty
    else {
        fputs("Toplama yaşam döngüsü testi başarısız\n", stderr)
        return 1
    }

    // Duraklatma sunumu: paketlenmiş ikili dosyada da duraklatılan sağlayıcı
    // bağlı kalır, etkin sağlayıcı yalnızca toplama yapanlardan seçilir ve
    // "hepsi duraklatıldı" durumu "önce bağlayın" ile karıştırılmaz.
    let pausedCodex = [
        ProviderCollectionState(name: "Codex", connected: true, collectionEnabled: false),
        ProviderCollectionState(name: "Claude Code", connected: true, collectionEnabled: true)
    ]
    let allPaused = pausedCodex.map {
        ProviderCollectionState(name: $0.name, connected: true, collectionEnabled: false)
    }

    guard
        turkish.collectUsage == "Kullanımı topla",
        english.collectUsage == "Collect usage",
        turkish.paused == "Duraklatıldı",
        english.paused == "Paused",
        turkish.collectionPaused == "Kullanım toplama duraklatıldı",
        english.collectionPaused == "Usage collection paused",
        // Duraklatılan sağlayıcı yönetimden düşmez, yalnızca toplamadan düşer.
        ProviderStatusPolicy.connectedNames(pausedCodex) == ["Codex", "Claude Code"],
        ProviderStatusPolicy.eligibleNames(pausedCodex) == ["Claude Code"],
        // Saklanan seçim yeniden yazılmaz; yalnızca etkin sağlayıcı değişir.
        ProviderStatusPolicy.activeProviderName(
            eligible: ["Claude Code"],
            selected: "Codex",
            autoRotate: false,
            rotatingIndex: 0
        ) == "Claude Code",
        ProviderStatusPolicy.activeProviderName(
            eligible: ["Codex", "Claude Code"],
            selected: "Codex",
            autoRotate: false,
            rotatingIndex: 0
        ) == "Codex",
        ProviderStatusPolicy.activeProviderName(
            eligible: [],
            selected: "Codex",
            autoRotate: false,
            rotatingIndex: 0
        ) == nil,
        ProviderStatusPolicy.rotationIsActive(autoRotate: true, eligibleCount: 1) == false,
        ProviderStatusPolicy.rotationIsActive(autoRotate: true, eligibleCount: 2),
        ProviderStatusPolicy.idleReason(connectedCount: 0, eligibleCount: 0) == .noProviderConnected,
        ProviderStatusPolicy.idleReason(
            connectedCount: ProviderStatusPolicy.connectedNames(allPaused).count,
            eligibleCount: ProviderStatusPolicy.eligibleNames(allPaused).count
        ) == .allCollectionPaused,
        ProviderStatusPolicy.idleReason(connectedCount: 2, eligibleCount: 1) == nil,
        ProviderStatusPolicy.rendersActiveError(collectionEnabled: false, hasError: true) == false,
        ProviderStatusPolicy.rendersActiveError(collectionEnabled: true, hasError: true)
    else {
        fputs("Duraklatma sunumu testi başarısız\n", stderr)
        return 1
    }

    // Ayrıntı görünürlüğü: paketlenmiş ikili dosyada da tercih adları
    // çakışmaz, eksik tercih "görünür" demektir ve ayrıntıları gizlemek
    // toplamayı, uygunluğu ya da duraklatma işaretini değiştirmez.
    let detailDefaults = UserDefaults(suiteName: "com.usagebar.selftest.detail-visibility")
    detailDefaults?.removePersistentDomain(forName: "com.usagebar.selftest.detail-visibility")
    let detailsMissing = detailDefaults.map {
        ProviderDetailVisibilityPreference.areDetailsVisible(
            in: $0,
            forKey: ProviderDetailVisibilityPreference.codexKey
        )
    }
    detailDefaults?.set(false, forKey: ProviderDetailVisibilityPreference.codexKey)
    let detailsHidden = detailDefaults.map {
        ProviderDetailVisibilityPreference.areDetailsVisible(
            in: $0,
            forKey: ProviderDetailVisibilityPreference.codexKey
        )
    }
    let claudeUntouched = detailDefaults.map {
        ProviderDetailVisibilityPreference.areDetailsVisible(
            in: $0,
            forKey: ProviderDetailVisibilityPreference.claudeKey
        )
    }
    detailDefaults?.removePersistentDomain(forName: "com.usagebar.selftest.detail-visibility")

    let hiddenWhileCollecting = ProviderDetailPresentationPolicy.card(
        collectionEnabled: true,
        detailsVisible: false,
        hasIssue: false
    )
    let hiddenWhilePaused = ProviderDetailPresentationPolicy.card(
        collectionEnabled: false,
        detailsVisible: false,
        hasIssue: true
    )
    let shownWhileCollecting = ProviderDetailPresentationPolicy.card(
        collectionEnabled: true,
        detailsVisible: true,
        hasIssue: true
    )

    guard
        turkish.showDetails == "Ayrıntıları göster",
        english.showDetails == "Show details",
        ProviderDetailVisibilityPreference.codexKey == "provider.codex.details.visible",
        ProviderDetailVisibilityPreference.claudeKey == "provider.claude.details.visible",
        ProviderDetailVisibilityPreference.codexKey != ProviderCollectionPreference.codexKey,
        ProviderDetailVisibilityPreference.claudeKey != ProviderCollectionPreference.claudeKey,
        detailsMissing == true,
        detailsHidden == false,
        claudeUntouched == true,
        hiddenWhileCollecting.showsDetails == false,
        hiddenWhileCollecting.showsPausedMarker == false,
        hiddenWhilePaused.showsDetails == false,
        hiddenWhilePaused.showsPausedMarker,
        hiddenWhilePaused.showsOperationalIssue == false,
        shownWhileCollecting.showsDetails,
        shownWhileCollecting.showsOperationalIssue,
        // Ayrıntı görünürlüğü uygunluğa karışmaz.
        ProviderCollectionPolicy.isEligible(connected: true, collectionEnabled: true)
    else {
        fputs("Ayrıntı görünürlüğü testi başarısız\n", stderr)
        return 1
    }

    // Menü açılır bölümü: paketlenmiş ikili dosyada da kapalı başlar, tek
    // dokunuşla açılıp kapanır ve denetim metinleri — hızlı yenileme / çıkış
    // simgelerinin erişilebilirlik etiketleri dahil — iki dilde de vardır.
    var disclosure = MenuDisclosureState()
    let launchCollapsed = !disclosure.isExpanded && disclosure.chevronSymbolName == "chevron.down"
    disclosure.toggle()
    let expandedOnce = disclosure.isExpanded && disclosure.chevronSymbolName == "chevron.up"
    disclosure.toggle()
    guard
        launchCollapsed,
        expandedOnce,
        disclosure == MenuDisclosureState(),
        turkish.showControls == "Denetimleri göster",
        english.showControls == "Show controls",
        turkish.hideControls == "Denetimleri gizle",
        english.hideControls == "Hide controls",
        turkish.quit == "UsageBar'dan çık",
        english.quit == "Quit UsageBar",
        turkish.refreshNow == "Şimdi yenile",
        english.refreshNow == "Refresh now",
        turkish.refreshing == "Yenileniyor…",
        english.refreshing == "Refreshing…"
    else {
        fputs("Menü açılır bölümü testi başarısız\n", stderr)
        return 1
    }

    let codex = """
    {"id":2,"result":{"rateLimits":{"primary":{"usedPercent":35,"windowDurationMins":300,"resetsAt":1784740000},"secondary":{"usedPercent":12.4,"windowDurationMins":10080,"resetsAt":1785000000}}}}
    """
    guard
        let parsedCodex = UsageParser.codexResponse(from: Data(codex.utf8)),
        parsedCodex.session?.usedPercent == 35,
        parsedCodex.weekly?.usedPercent == 12
    else {
        fputs("Codex parser testi başarısız\n", stderr)
        return 1
    }

    let claude = """
    Current session     41% used
    Resets in 2 hours 15 minutes
    Current week (all models)     18% used
    Resets Jul 29, 11:59pm (Europe/Istanbul)
    """
    let parsedClaude = UsageParser.claudeScreen(claude)
    guard
        parsedClaude.session?.usedPercent == 41,
        parsedClaude.weekly?.usedPercent == 18,
        parsedClaude.session?.resetsAt != nil,
        parsedClaude.weekly?.resetsAt != nil
    else {
        fputs("Claude parser testi başarısız\n", stderr)
        return 1
    }

    // Print-mode `claude -p "/usage"` output: plain text, one line per window.
    let printClaude = UsageParser.claudePrintUsage("""
    You are currently using your subscription to power your Claude Code usage

    Current session: 100% used · resets Jul 23 at 10:20pm (Europe/Istanbul)
    Current week (all models): 53% used · resets Jul 26 at 10pm (Europe/Istanbul)

    Last 24h · 623 requests · 8 sessions
    """)
    guard
        printClaude.session?.usedPercent == 100,
        printClaude.weekly?.usedPercent == 53,
        printClaude.session?.kind == .fiveHour,
        printClaude.weekly?.kind == .weekly,
        printClaude.session?.resetsAt != nil,
        printClaude.weekly?.resetsAt != nil, // minute-less "10pm" still parses
        printClaude.error == nil
    else {
        fputs("Claude print-mode kullanım testi başarısız\n", stderr)
        return 1
    }

    // A model-specific weekly row is kept beside the all-models one and shown
    // with its own label; the ordinary weekly value is still the all-models row.
    let printScoped = UsageParser.claudePrintUsage("""
    Current session: 41% used · resets Jul 23 at 5pm (Europe/Istanbul)
    Current week (all models): 18% used · resets Jul 26 at 10pm (Europe/Istanbul)
    Current week (Opus): 7% used · resets Jul 26 at 10pm (Europe/Istanbul)
    """)
    guard
        printScoped.windows.count == 3,
        printScoped.session?.usedPercent == 41,
        printScoped.weekly?.usedPercent == 18,
        printScoped.windows.contains(where: { $0.kind == .weeklyScoped(scope: "opus") && $0.usedPercent == 7 }),
        UsageWindowKind.weeklyScoped(scope: "opus").historyKey == "weekly-opus",
        english.usageWindowLabel(printScoped.windows[2], position: 2) == "Weekly · Opus",
        turkish.usageWindowLabel(printScoped.windows[2], position: 2) == "Haftalık · Opus",
        UsageSummaryCalculator.summary(for: "Claude Code", in: ["Claude Code": printScoped])?.remainingPercent == 59
    else {
        fputs("Claude modele özel haftalık pencere testi başarısız\n", stderr)
        return 1
    }

    // Fractional percentage rounds; the "Last 24h · N requests" line must not be
    // misread as a usage window.
    let printFractional = UsageParser.claudePrintUsage("""
    Current session: 8.6% used · resets Jul 23 at 5pm (Europe/Istanbul)
    Current week (all models): 47% used
    Last 24h · 640 requests · 8 sessions
    """)
    guard
        printFractional.session?.usedPercent == 9,
        printFractional.weekly?.usedPercent == 47,
        printFractional.weekly?.resetsAt == nil,
        printFractional.error == nil
    else {
        fputs("Claude print-mode kesirli/kısmi testi başarısız\n", stderr)
        return 1
    }

    // Logged out and unreadable verdicts.
    guard
        case .claudeNotLoggedIn? =
            UsageParser.claudePrintUsage("Please run /login to authenticate").error,
        case .claudeUsageUnreadable? =
            UsageParser.claudePrintUsage("some unrelated output").error
    else {
        fputs("Claude print-mode oturum durumu testi başarısız\n", stderr)
        return 1
    }

    // Reset time-zone / DST handling. All date math must happen in the reset's
    // own time zone, independent of the Mac's, so these expectations hold on any
    // runner. `instant` builds the expected absolute time in a given zone.
    func resetInstant(_ resetText: String, now: Date) -> Date? {
        UsageParser.claudePrintUsage(
            "Current session: 10% used · resets \(resetText)",
            now: now
        ).session?.resetsAt
    }
    func instant(_ y: Int, _ mo: Int, _ d: Int, _ h: Int, _ mi: Int, _ zone: String) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone)!
        var components = DateComponents()
        components.year = y; components.month = mo; components.day = d
        components.hour = h; components.minute = mi
        return calendar.date(from: components)!
    }
    let ist = "Europe/Istanbul"
    let ny = "America/New_York"
    guard
        // Reset zone differs from the Mac's zone: resolves in Istanbul time.
        resetInstant("Jul 26 at 10pm (Europe/Istanbul)", now: instant(2026, 7, 20, 12, 0, ist))
            == instant(2026, 7, 26, 22, 0, ist),
        // Minute-less "5pm" pins to :00 and rolls to the next occurrence in-zone.
        resetInstant("5pm (America/New_York)", now: instant(2026, 3, 10, 18, 0, ny))
            == instant(2026, 3, 11, 17, 0, ny),
        // "4:59pm" keeps its minutes (not misread as "4" by the ha format).
        resetInstant("4:59pm (America/New_York)", now: instant(2026, 3, 10, 12, 0, ny))
            == instant(2026, 3, 10, 16, 59, ny),
        // Year-end roll: from a December now, "Jan 1 at 1am" advances a year in-zone.
        resetInstant("Jan 1 at 1am (America/New_York)", now: instant(2026, 12, 15, 12, 0, ny))
            == instant(2027, 1, 1, 1, 0, ny),
        // DST spring-forward: rolling "1am" a day across the US change (Mar 8, 2026)
        // preserves the 1am wall clock in New York. A Mac-zone roll would add a
        // fixed 24h and land an hour off.
        resetInstant("1am (America/New_York)", now: instant(2026, 3, 8, 3, 0, ny))
            == instant(2026, 3, 9, 1, 0, ny)
    else {
        fputs("Claude reset zaman dilimi/DST testi başarısız\n", stderr)
        return 1
    }

    let summary = UsageSummaryCalculator.summary(for: "Claude Code", in: [
        "Codex": parsedCodex,
        "Claude Code": parsedClaude
    ])
    guard summary?.providerName == "Claude Code", summary?.remainingPercent == 59 else {
        fputs("Kalan kullanım özeti testi başarısız\n", stderr)
        return 1
    }

    let claudeSessionFirst = ProviderUsage(
        name: "Claude Code",
        windows: [
            UsageWindow(
                kind: .fiveHour,
                usedPercent: 20,
                resetsAt: Date(timeIntervalSince1970: 1_800_000_000),
                durationMinutes: 300
            ),
            UsageWindow(kind: .weekly, usedPercent: 95, resetsAt: nil, durationMinutes: 10_080)
        ],
        error: nil
    )
    let sessionFirstSummary = UsageSummaryCalculator.summary(for: "Claude Code", in: [
        "Claude Code": claudeSessionFirst
    ])
    guard
        sessionFirstSummary?.remainingPercent == 80,
        sessionFirstSummary?.resetsAt?.timeIntervalSince1970 == 1_800_000_000
    else {
        fputs("Claude 5 saatlik pencere önceliği testi başarısız\n", stderr)
        return 1
    }

    for provider in ["Claude Code", "Codex"] {
        let lowWeekly = ProviderUsage(name: provider, windows: claudeSessionFirst.windows, error: nil)
        let hiddenWeekly = lowWeekly.replacingWindows([
            UsageWindow(kind: .weekly, usedPercent: 90, resetsAt: nil, durationMinutes: 10_080)
        ])
        guard
            MenuBarUsageSummaryCalculator.summary(for: provider, in: [provider: lowWeekly])?.remainingPercent == 5,
            MenuBarUsageSummaryCalculator.summary(for: provider, in: [provider: hiddenWeekly])?.remainingPercent == 10,
            MenuBarUsageSummaryCalculator.summary(for: provider, in: [provider: hiddenWeekly])?.windowKind == .weekly
        else {
            fputs("Menu-bar weekly threshold test failed / Menü çubuğu haftalık eşik testi başarısız\n", stderr)
            return 1
        }
    }

    guard
        ProviderRotation.nextIndex(after: 0, providerCount: 2) == 1,
        ProviderRotation.nextIndex(after: 1, providerCount: 2) == 0,
        ProviderRotation.nextIndex(after: 8, providerCount: 0) == 0,
        ProviderRotation.interval == 30
    else {
        fputs("Sağlayıcı dönüşüm testi başarısız\n", stderr)
        return 1
    }

    let diagnosticReset = Date(timeIntervalSince1970: 1_800_000_000)
    guard
        claudeDiagnosticWindowSummary([]) == "none",
        claudeDiagnosticWindowSummary([
            UsageWindow(kind: .fiveHour, usedPercent: 58, resetsAt: diagnosticReset, durationMinutes: 300),
            UsageWindow(kind: .weekly, usedPercent: 48, resetsAt: diagnosticReset, durationMinutes: 10_080)
        ]) == "five-hour+reset,weekly+reset",
        claudeDiagnosticWindowSummary([
            UsageWindow(kind: .fiveHour, usedPercent: 58, resetsAt: diagnosticReset, durationMinutes: 300),
            UsageWindow(kind: .weekly, usedPercent: 48, resetsAt: nil, durationMinutes: 10_080)
        ]) == "five-hour+reset,weekly"
    else {
        fputs("Claude teşhis pencere özeti testi başarısız\n", stderr)
        return 1
    }

    let refreshOrigin = Date(timeIntervalSince1970: 1_800_000_000)
    guard
        UsageRefreshInterval.allCases.map(\.minutes) == [1, 2, 5],
        UsageRefreshInterval.resolved(from: nil) == .fiveMinutes,
        UsageRefreshInterval.resolved(from: "bilinmeyen") == .fiveMinutes,
        UsageRefreshInterval.resolved(from: "oneMinute") == .oneMinute,
        UsageRefreshInterval.oneMinute.seconds == 60,
        UsageRefreshInterval.fiveMinutes.seconds == 300,
        UsageRefreshPolicy.menuOpenStalenessThreshold == 30,
        UsageRefreshPolicy.shouldRefreshOnMenuOpen(lastUpdated: nil, now: refreshOrigin) == false,
        UsageRefreshPolicy.shouldRefreshOnMenuOpen(
            lastUpdated: refreshOrigin.addingTimeInterval(-20),
            now: refreshOrigin
        ) == false,
        UsageRefreshPolicy.shouldRefreshOnMenuOpen(
            lastUpdated: refreshOrigin.addingTimeInterval(-45),
            now: refreshOrigin
        ),
        turkish.refreshIntervalTitle == "Yenileme aralığı",
        english.refreshIntervalTitle == "Refresh interval",
        turkish.refreshIntervalOption(.oneMinute) == "1 dakika",
        turkish.refreshIntervalOption(.fiveMinutes) == "5 dakika",
        english.refreshIntervalOption(.oneMinute) == "1 minute",
        english.refreshIntervalOption(.twoMinutes) == "2 minutes"
    else {
        fputs("Yenileme aralığı testi başarısız\n", stderr)
        return 1
    }

    let claudeWeeklyFallback = ProviderUsage(
        name: "Claude Code",
        windows: [
            UsageWindow(kind: .weekly, usedPercent: 26, resetsAt: nil, durationMinutes: 10_080)
        ],
        error: nil
    )
    let weeklyFallbackSummary = UsageSummaryCalculator.summary(for: "Claude Code", in: [
        "Claude Code": claudeWeeklyFallback
    ])
    guard weeklyFallbackSummary?.remainingPercent == 74 else {
        fputs("Claude haftalık yedek pencere testi başarısız\n", stderr)
        return 1
    }

    let successfulUsage = claudeSessionFirst.markedSuccessful(at: historyOrigin)
    let staleUsage = ProviderUsage.stale(from: successfulUsage, issue: .claudeUsageUnreadable)
    guard
        staleUsage.isStale,
        staleUsage.lastSuccessfulAt == historyOrigin,
        staleUsage.error?.diagnosticCode == "claude_usage_unreadable",
        UsageSummaryCalculator.summary(
            for: "Claude Code",
            in: ["Claude Code": staleUsage]
        )?.remainingPercent == 80
    else {
        fputs("Eski veri durumu testi başarısız\n", stderr)
        return 1
    }

    let weeklyOnlyCodex = """
    {"id":2,"result":{"rateLimits":{"primary":{"usedPercent":13,"windowDurationMins":10080,"resetsAt":1785340800},"secondary":null}}}
    """
    guard
        let parsedWeeklyOnly = UsageParser.codexResponse(from: Data(weeklyOnlyCodex.utf8)),
        parsedWeeklyOnly.session == nil,
        parsedWeeklyOnly.weekly?.usedPercent == 13
    else {
        fputs("Codex haftalık-only parser testi başarısız\n", stderr)
        return 1
    }

    let customWindowCodex = """
    {"id":2,"result":{"rateLimits":{"primary":{"usedPercent":13,"windowDurationMins":10080},"secondary":{"usedPercent":55,"windowDurationMins":4320}}}}
    """
    guard
        let parsedCustomWindow = UsageParser.codexResponse(from: Data(customWindowCodex.utf8)),
        parsedCustomWindow.windows.count == 2,
        parsedCustomWindow.windows.contains(where: { $0.kind == .duration(minutes: 4_320) }),
        UsageSummaryCalculator.summary(
            for: "Codex",
            in: ["Codex": parsedCustomWindow]
        )?.remainingPercent == 45,
        english.usageWindowLabel(
            UsageWindow(usedPercent: 55, resetsAt: nil, durationMinutes: 4_320),
            position: 1
        ) == "3 days"
    else {
        fputs("Codex özel pencere testi başarısız\n", stderr)
        return 1
    }

    // Codex'e gönderilen el sıkışma, çalışan uygulamanın gerçek sürümünü
    // tanıtmalı. Bu öz test paketlenmiş uygulamada koştuğu için beyan edilen
    // sürümü doğrudan paketin Info.plist değeriyle karşılaştırabilir; sabit
    // yazılmış, sürüm yükseltmesinde eskimiş bir değer burada yakalanır.
    let handshakeLines = CodexUsageFetcher.handshakePayload
        .split(separator: "\n", omittingEmptySubsequences: false)
        .map(String.init)
    let handshakeInitialize = try? JSONSerialization.jsonObject(
        with: Data((handshakeLines.first ?? "").utf8)
    ) as? [String: Any]
    let handshakeClientInfo = (handshakeInitialize?["params"] as? [String: Any])?["clientInfo"]
        as? [String: Any]
    let bundleShortVersion = Bundle.main.object(
        forInfoDictionaryKey: "CFBundleShortVersionString"
    ) as? String
    guard
        // Üç mesaj ve sondaki satır sonu.
        handshakeLines.count == 4,
        handshakeLines.last?.isEmpty == true,
        handshakeInitialize?["method"] as? String == "initialize",
        handshakeClientInfo?["name"] as? String == "usage_bar",
        handshakeClientInfo?["title"] as? String == "UsageBar",
        let announcedVersion = handshakeClientInfo?["version"] as? String,
        announcedVersion == AppMetadata.version,
        announcedVersion == bundleShortVersion
    else {
        fputs("Codex el sıkışma sürümü testi başarısız\n", stderr)
        return 1
    }

    let boundedCapture = BoundedDataCapture(limit: 4)
    guard
        boundedCapture.append(Data([1, 2, 3])),
        !boundedCapture.append(Data([4, 5])),
        boundedCapture.snapshot().data == Data([1, 2, 3, 4]),
        boundedCapture.snapshot().exceeded,
        ExecutableLocator.trustedExecutable(at: "/bin/echo", allowedRoot: "/bin") != nil,
        ExecutableLocator.trustedExecutable(at: "/bin/echo", allowedRoot: "/opt/homebrew") == nil,
        (try? testStandaloneCodexLookup()) == true
    else {
        fputs("Süreç güvenliği testi başarısız\n", stderr)
        return 1
    }

    // Regression for the SIGTERM/terminationStatus crash: stopping a child that
    // ignores SIGTERM must escalate to SIGKILL and reap it, so reading
    // terminationStatus afterward is safe. Before the fix this trapped
    // (SIGABRT, exit 134), which would abort this very self-test. Also exercise a
    // clean zero exit and a non-zero exit so terminationStatus is read across
    // outcomes.
    func runProcessStub(_ script: String) -> (exited: Bool, status: Int32)? {
        let process = Process()
        ProviderProcessLauncher.configure(
            process,
            executable: "/bin/sh",
            arguments: ["-c", script]
        )
        guard let directory = try? ProviderProcessContext.prepare(process) else { return nil }
        defer { try? FileManager.default.removeItem(at: directory) }
        let files = FileManager.default
        guard
            let otherDirectory = try? ProviderProcessContext.prepare(Process())
        else { return nil }
        defer { try? files.removeItem(at: otherDirectory) }
        guard
            directory != otherDirectory,
            let attributes = try? files.attributesOfItem(atPath: directory.path),
            (attributes[.posixPermissions] as? NSNumber)?.intValue == 0o700,
            (try? files.contentsOfDirectory(atPath: directory.path)) == [],
            (try? process.run()) != nil
        else { return nil }
        // Mirror the fetcher: let a self-exiting process finish on its own before
        // stopping, so a clean exit keeps its real status instead of the signal
        // stop() would otherwise deliver. A stubborn process outlives this wait
        // and is force-stopped below.
        let deadline = Date().addingTimeInterval(2)
        while process.isRunning && Date() < deadline {
            Thread.sleep(forTimeInterval: 0.02)
        }
        ProviderProcessLimits.stop(process)
        return (!process.isRunning, process.terminationStatus)
    }
    guard
        let stubborn = runProcessStub("trap '' TERM; sleep 30"),
        stubborn.exited, stubborn.status != 0,
        let cleanExit = runProcessStub("exit 0"),
        cleanExit.exited, cleanExit.status == 0,
        let failedExit = runProcessStub("exit 3"),
        failedExit.exited, failedExit.status == 3
    else {
        fputs("Süreç sonlandırma regresyon testi başarısız\n", stderr)
        return 1
    }

    // Menü açıkken yeniden kurulurken alt menüsü açık olan öğe yerinde kalmalı,
    // başlığını ve satırlarını yenisinden almalı; diğer eski öğeler gitmeli.
    func reconcilerMenu(_ titles: [String], ownerTitle: String, rows: [String]) -> (NSMenu, NSMenuItem) {
        let menu = NSMenu()
        titles.forEach { menu.addItem(NSMenuItem(title: $0, action: nil, keyEquivalent: "")) }
        let owner = NSMenuItem(title: ownerTitle, action: nil, keyEquivalent: "")
        owner.submenu = NSMenu()
        rows.forEach { owner.submenu?.addItem(NSMenuItem(title: $0, action: nil, keyEquivalent: "")) }
        menu.insertItem(owner, at: 1)
        return (menu, owner)
    }
    let (keptMenu, keptOwner) = reconcilerMenu(["a", "c"], ownerTitle: "B", rows: ["off"])
    let (freshMenu, _) = reconcilerMenu(["a2", "c2"], ownerTitle: "B2", rows: ["on", "x"])
    let freshItems = freshMenu.items
    freshMenu.removeAllItems()
    freshItems.forEach(keptMenu.addItem)
    MenuReconciler.replaceOldItems(in: keptMenu, oldCount: 3, keeping: keptOwner)
    let (plainMenu, _) = reconcilerMenu(["a", "c"], ownerTitle: "B", rows: [])
    let (plainFresh, _) = reconcilerMenu(["a2"], ownerTitle: "B2", rows: [])
    let plainFreshItems = plainFresh.items
    plainFresh.removeAllItems()
    plainFreshItems.forEach(plainMenu.addItem)
    MenuReconciler.replaceOldItems(in: plainMenu, oldCount: 3, keeping: nil)
    guard
        keptMenu.items.map(\.title) == ["a2", "B2", "c2"],
        keptMenu.items[1] === keptOwner,
        keptOwner.submenu?.items.map(\.title) == ["on", "x"],
        plainMenu.items.map(\.title) == ["a2", "B2"]
    else {
        fputs("Menü yeniden kurma (açık alt menü) testi başarısız\n", stderr)
        return 1
    }

    print("UsageBar öz testi başarılı")
    return 0
}

/// Teşhis çıktısı için pencere özeti. Sıfırlama zamanının **okunabildiğini**
/// bildirir, zamanın kendisini asla yazmaz; böylece çıktı gizlilik açısından
/// güvenli kalırken sıfırlama ayrıştırmasındaki bir gerileme de görünür olur.
private func claudeDiagnosticWindowSummary(_ windows: [UsageWindow]) -> String {
    guard !windows.isEmpty else { return "none" }
    return windows
        .map { $0.resetsAt == nil ? $0.kind.historyKey : "\($0.kind.historyKey)+reset" }
        .joined(separator: ",")
}

private func runClaudeLiveDiagnostics() -> Int32 {
    // Which installation answered, never its path.
    let source: String
    switch ExecutableLocator.claude() {
    case .found(let path):
        source = path.contains("/Library/Application Support/Claude/") ? "claude_app" : "standalone"
    case .untrusted:
        source = "untrusted"
    case .missing:
        source = "missing"
    }
    print("claude_executable=\(source)")
    let completed = DispatchSemaphore(value: 0)
    let lock = NSLock()
    var result: ProviderUsage?
    ClaudeUsageFetcher().fetch { usage in
        lock.lock()
        result = usage
        lock.unlock()
        completed.signal()
    }

    guard completed.wait(timeout: .now() + .seconds(25)) == .success else {
        print("claude_live=issue:diagnostic_wait_timed_out,windows:none")
        return 2
    }
    lock.lock()
    let usage = result
    lock.unlock()
    guard let usage else {
        print("claude_live=issue:no_result,windows:none")
        return 2
    }
    let windows = claudeDiagnosticWindowSummary(usage.windows)
    print("claude_live=issue:\(usage.error?.diagnosticCode ?? "none"),windows:\(windows)")
    return usage.error == nil ? 0 : 2
}

private func runProcessGroupLauncher() -> Int32 {
    let argumentOffset: Int32 = 2
    guard CommandLine.argc > argumentOffset else { return Int32(EINVAL) }
    return Int32(usagebar_exec_in_new_process_group(
        CommandLine.argc - argumentOffset,
        CommandLine.unsafeArgv.advanced(by: Int(argumentOffset))
    ))
}

if CommandLine.arguments.contains("--self-test") {
    exit(runSelfTest())
}

if CommandLine.arguments.contains("--diagnose-claude-live") {
    exit(runClaudeLiveDiagnostics())
}

if CommandLine.arguments.count > 2,
   CommandLine.arguments[1] == "--process-group-launcher" {
    exit(runProcessGroupLauncher())
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.run()
