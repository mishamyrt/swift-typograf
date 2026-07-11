import Foundation

public enum TypografLocale: String, CaseIterable, Sendable {
    case belarusian = "be"
    case bulgarian = "bg"
    case catalan = "ca"
    case czech = "cs"
    case danish = "da"
    case german = "de"
    case greek = "el"
    case esperanto = "eo"
    case spanish = "es"
    case estonian = "et"
    case finnish = "fi"
    case french = "fr"
    case irish = "ga"
    case hungarian = "hu"
    case italian = "it"
    case latvian = "lv"
    case dutch = "nl"
    case norwegian = "no"
    case polish = "pl"
    case romanian = "ro"
    case russian = "ru"
    case slovak = "sk"
    case slovenian = "sl"
    case serbian = "sr"
    case swedish = "sv"
    case turkish = "tr"
    case ukrainian = "uk"
    case englishUS = "en-US"
    case englishGB = "en-GB"
}

public enum ProcessingMode: Sendable {
    case final
    case editing
}

public struct RuleID: RawRepresentable, Hashable, Sendable, ExpressibleByStringLiteral {
    public let rawValue: String

    /// Creates an identifier from its stable string representation.
    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// Creates an identifier from a string literal.
    public init(stringLiteral value: String) {
        rawValue = value
    }

    /// Creates an identifier for a built-in rule.
    public init(_ builtIn: BuiltInRuleID) {
        rawValue = builtIn.rawValue
    }
}

public struct TypografConfiguration: Sendable {
    private var localeStorage: [TypografLocale]

    public var locale: TypografLocale {
        get { localeStorage[0] }
        set { localeStorage = Self.normalized([newValue] + localeStorage.dropFirst()) }
    }

    public var additionalLocales: [TypografLocale] {
        get { Array(localeStorage.dropFirst()) }
        set { localeStorage = Self.normalized([locale] + newValue) }
    }

    public var mode: ProcessingMode
    public var enabledRules: Set<RuleID>
    public var disabledRules: Set<RuleID>
    public var shortWordLength: Int
    public var lastWordLength: Int
    public var protectLinks: Bool

    /// All active locales in priority order, beginning with the primary locale.
    public var locales: [TypografLocale] {
        get { localeStorage }
        set { localeStorage = Self.normalized(newValue) }
    }

    /// Creates typography settings for a locale and processing mode.
    public init(
        locale: TypografLocale = .russian,
        additionalLocales: [TypografLocale] = [],
        mode: ProcessingMode = .final,
        enabledRules: Set<RuleID> = [],
        disabledRules: Set<RuleID> = [],
        shortWordLength: Int = 2,
        lastWordLength: Int = 3,
        protectLinks: Bool = true
    ) {
        localeStorage = Self.normalized([locale] + additionalLocales)
        self.mode = mode
        self.enabledRules = enabledRules
        self.disabledRules = disabledRules
        self.shortWordLength = max(0, shortWordLength)
        self.lastWordLength = max(0, lastWordLength)
        self.protectLinks = protectLinks
    }

    /// Creates typography settings from locales ordered by priority.
    public init(
        locales: [TypografLocale],
        mode: ProcessingMode = .final,
        enabledRules: Set<RuleID> = [],
        disabledRules: Set<RuleID> = [],
        shortWordLength: Int = 2,
        lastWordLength: Int = 3,
        protectLinks: Bool = true
    ) {
        precondition(!locales.isEmpty, "At least one locale is required")
        self.init(
            locale: locales[0],
            additionalLocales: Array(locales.dropFirst()),
            mode: mode,
            enabledRules: enabledRules,
            disabledRules: disabledRules,
            shortWordLength: shortWordLength,
            lastWordLength: lastWordLength,
            protectLinks: protectLinks
        )
    }

    private static func normalized(_ locales: [TypografLocale]) -> [TypografLocale] {
        precondition(!locales.isEmpty, "At least one locale is required")
        var seen: Set<TypografLocale> = []
        return locales.filter { seen.insert($0).inserted }
    }

    public static let russian = Self(locale: .russian)
    public static let englishUS = Self(locale: .englishUS)
    public static let englishGB = Self(locale: .englishGB)
}

public struct Typograf: Sendable {
    public let configuration: TypografConfiguration

    /// Creates a typographer with the supplied configuration.
    public init(configuration: TypografConfiguration = .russian) {
        self.configuration = configuration
    }

    /// Applies enabled typography rules to plain Unicode text.
    public func process(_ input: String) -> String {
        var text = input.replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        if text.first == "\u{FEFF}" { text.removeFirst() }

        let protected = configuration.protectLinks ? ProtectedText(text) : nil
        if let protected { text = protected.masked }
        if configuration.mode == .editing {
            text = text.replacingOccurrences(of: "\u{00A0}", with: " ")
        }

        let context = RuleContext(configuration: configuration)
        for rule in BuiltinRules.all where rule.applies(to: context) {
            text = rule.transform(text, context)
        }
        return protected?.restore(text) ?? text
    }
}
