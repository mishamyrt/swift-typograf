import Testing
@testable import Typograf

@Test(arguments: [TypografLocale.englishUS, .englishGB])
func englishDashMain(locale: TypografLocale) throws {
    let rule = try #require(EnglishRules.all.first { $0.locales == [locale] })
    let context = RuleContext(configuration: TypografConfiguration(locale: locale))
    let examples = [
        ("What is serious - and what is not", "What is serious — and what is not"),
        ("What is serious -\nand what is not", "What is serious —\nand what is not"),
        ("What is serious -- and what is not", "What is serious — and what is not")
    ]

    #expect(rule.id == RuleID(rawValue: "\(locale.rawValue)/dash/main"))
    #expect(rule.order == 305)
    #expect(rule.applies(to: context))
    for (source, expected) in examples {
        #expect(rule.transform(source, context) == expected)
    }
}

@Test func englishDashMainMatchesUpstreamDashSetAndSpacing() throws {
    let rule = try #require(EnglishRules.all.first)
    let context = RuleContext(configuration: .englishUS)

    for dash in ["-", "--", "‒", "–", "—"] {
        #expect(rule.transform("left \(dash) right", context) == "left — right")
    }
    #expect(rule.transform("left--- right", context) == "left--- right")
    #expect(rule.transform("left -\tright", context) == "left -\tright")
}

@Test func englishDashRulesAreLocaleSpecific() {
    let us = RuleContext(configuration: .englishUS)
    let gb = RuleContext(configuration: .englishGB)

    #expect(EnglishRules.all.count == 2)
    #expect(EnglishRules.all[0].applies(to: us))
    #expect(!EnglishRules.all[0].applies(to: gb))
    #expect(!EnglishRules.all[1].applies(to: us))
    #expect(EnglishRules.all[1].applies(to: gb))
}
