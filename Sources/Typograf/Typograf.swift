import Foundation

public enum TypografLocale: String, Sendable {
    case russian = "ru"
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
    public var locale: TypografLocale
    public var mode: ProcessingMode
    public var enabledRules: Set<RuleID>
    public var disabledRules: Set<RuleID>
    public var shortWordLength: Int
    public var lastWordLength: Int
    public var protectLinks: Bool

    /// Creates typography settings for a locale and processing mode.
    public init(
        locale: TypografLocale = .russian,
        mode: ProcessingMode = .final,
        enabledRules: Set<RuleID> = [],
        disabledRules: Set<RuleID> = [],
        shortWordLength: Int = 2,
        lastWordLength: Int = 3,
        protectLinks: Bool = true
    ) {
        self.locale = locale
        self.mode = mode
        self.enabledRules = enabledRules
        self.disabledRules = disabledRules
        self.shortWordLength = max(0, shortWordLength)
        self.lastWordLength = max(0, lastWordLength)
        self.protectLinks = protectLinks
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
