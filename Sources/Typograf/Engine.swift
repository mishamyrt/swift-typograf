import Foundation

struct RuleContext {
    let configuration: TypografConfiguration
    var locale: TypografLocale {
        configuration.locale
    }

    var profile: LocaleProfile {
        LocaleProfile[locale]
    }

    var characterPattern: String {
        configuration.locales.map { LocaleProfile[$0].characterPattern }.joined()
    }
}

enum RulePhase: Int {
    case preflight
    case main
    case postflight
}

struct Rule {
    let id: RuleID
    let builtIn: BuiltInRuleID?
    let order: Int
    let phase: RulePhase
    let locales: Set<TypografLocale>?
    let enabledByDefault: Bool
    let finalOnly: Bool
    let transform: @Sendable (String, RuleContext) -> String

    init(
        _ id: RuleID,
        order: Int,
        phase: RulePhase = .main,
        locales: Set<TypografLocale>? = nil,
        enabled: Bool = true,
        finalOnly: Bool = false,
        transform: @escaping @Sendable (String, RuleContext) -> String
    ) {
        self.id = id
        builtIn = BuiltInRuleID(rawValue: id.rawValue)
        self.order = order; self.phase = phase; self.locales = locales
        enabledByDefault = enabled; self.finalOnly = finalOnly; self.transform = transform
    }

    func applies(to context: RuleContext) -> Bool {
        if context.configuration.disabledRules.contains(id) { return false }
        if !enabledByDefault,
           !context.configuration.enabledRules.contains(id) { return false }
        if finalOnly, context.configuration.mode == .editing { return false }
        return locales?.contains(context.locale) ?? true
    }
}

enum RX {
    private struct CacheKey: Hashable {
        let pattern: String
        let options: UInt
    }

    private final class Cache: @unchecked Sendable {
        private let lock = NSLock()
        private var expressions: [CacheKey: NSRegularExpression] = [:]

        func expression(
            for pattern: String,
            options: NSRegularExpression.Options
        ) -> NSRegularExpression {
            let key = CacheKey(pattern: pattern, options: options.rawValue)
            lock.lock()
            defer { lock.unlock() }
            if let expression = expressions[key] { return expression }

            do {
                let expression = try NSRegularExpression(
                    pattern: pattern,
                    options: options
                )
                expressions[key] = expression
                return expression
            } catch {
                preconditionFailure("Invalid regular expression '\(pattern)': \(error)")
            }
        }
    }

    private static let cache = Cache()

    static func replace(
        _ pattern: String,
        in source: String,
        options: NSRegularExpression.Options = [],
        with template: String
    ) -> String {
        let regex = cache.expression(for: pattern, options: options)
        let range = NSRange(location: 0, length: (source as NSString).length)
        return regex.stringByReplacingMatches(
            in: source,
            range: range,
            withTemplate: template
        )
    }

    static func replace(
        _ pattern: String,
        in source: String,
        options: NSRegularExpression.Options = [],
        using body: (NSTextCheckingResult, NSString) -> String
    )
        -> String
    {
        let regex = cache.expression(for: pattern, options: options)
        let original = source as NSString
        let matches = regex.matches(
            in: source,
            range: NSRange(location: 0, length: original.length)
        )
        guard !matches.isEmpty else { return source }
        let result = NSMutableString(string: source)
        for match in matches.reversed() {
            result.replaceCharacters(in: match.range, with: body(match, original))
        }
        return result as String
    }
}

struct ProtectedText {
    let masked: String
    private let values: [String]
    private let prefix: String

    init(_ source: String) {
        var marker = "\u{F0000}typograf"
        while source.contains(marker) {
            marker += "x"
        }
        prefix = marker
        var found: [String] = []
        masked = RX.replace(
            #"(?i)\b(?:https?://|www\.)[^\s<>]+|\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b"#,
            in: source,
            options: [.caseInsensitive]
        ) { match, text in
            let value = text.substring(with: match.range)
            let index = found.count
            found.append(value)
            return "\(marker)\(index)\u{F0001}"
        }
        values = found
    }

    func restore(_ source: String) -> String {
        guard !values.isEmpty else { return source }
        let pattern = NSRegularExpression.escapedPattern(for: prefix) + #"([0-9]+)\x{F0001}"#
        return RX.replace(pattern, in: source) { match, text in
            guard match.numberOfRanges > 1,
                  let index = Int(text.substring(with: match.range(at: 1))),
                  values.indices.contains(index)
            else {
                return text.substring(with: match.range)
            }
            return values[index]
        }
    }
}
