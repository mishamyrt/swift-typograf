enum EnglishRules {
    static let all: [Rule] = [
        dashRule("en-US/dash/main", locale: .englishUS),
        dashRule("en-GB/dash/main", locale: .englishGB),
    ]

    private static func dashRule(_ id: RuleID, locale: TypografLocale) -> Rule {
        Rule(id, order: 305, locales: [locale]) { text, _ in
            RX.replace(#"[ \u00A0](--?|‒|–|—)([ \u00A0\n])"#, in: text, with: " —$2")
        }
    }
}
