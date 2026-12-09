import Testing
@testable import Typograf

@Test func allLocalesUseTheirQuoteProfiles() {
    let expected: [TypografLocale: String] = [
        .belarusian: "«outer»",
        .bulgarian: "„outer“",
        .catalan: "«outer»",
        .czech: "„outer“",
        .danish: "»outer«",
        .german: "„outer“",
        .greek: "«outer»",
        .englishGB: "‘outer’",
        .englishUS: "“outer”",
        .esperanto: "“outer”",
        .spanish: "«outer»",
        .estonian: "„outer“",
        .finnish: "”outer”",
        .french: "« outer »",
        .irish: "‘outer’",
        .hungarian: "„outer”",
        .italian: "«outer»",
        .latvian: "“outer”",
        .dutch: "‘outer’",
        .norwegian: "«outer»",
        .polish: "„outer”",
        .romanian: "„outer”",
        .russian: "«outer»",
        .slovak: "„outer“",
        .slovenian: "„outer“",
        .serbian: "„outer”",
        .swedish: "”outer”",
        .turkish: "“outer”",
        .ukrainian: "«outer»",
    ]

    #expect(expected.count == TypografLocale.allCases.count)
    for locale in TypografLocale.allCases {
        #expect(Typograf(configuration: .init(locale: locale))
            .process("\"outer\"") == expected[locale])
    }
}

@Test func mixedLocalesUsePrimaryStyleAndCombinedAlphabets() {
    let russianFirst = TypografConfiguration(locales: [.russian, .englishUS])
    let englishFirst = TypografConfiguration(locales: [.englishUS, .russian])

    #expect(Typograf(configuration: russianFirst).process("\"Title\"") == "«Title»")
    #expect(Typograf(configuration: englishFirst).process("\"Title\"") == "“Title”")
    #expect(Typograf(configuration: russianFirst)
        .process("O'Connor и д'Арк") == "O’Connor и д’Арк")
    #expect(Typograf(configuration: englishFirst)
        .process("O'Connor и д'Арк") == "O’Connor и д’Арк")
}

@Test func localeMutationsPreserveCanonicalOrder() {
    var configuration = TypografConfiguration(
        locales: [.russian, .englishUS, .russian, .englishUS]
    )
    #expect(configuration.locales == [.russian, .englishUS])

    configuration.additionalLocales = [.russian, .french, .french]
    #expect(configuration.locales == [.russian, .french])

    configuration.locale = .englishGB
    #expect(configuration.locales == [.englishGB, .french])

    configuration.locales = [.italian, .german, .italian]
    #expect(configuration.locale == .italian)
    #expect(configuration.additionalLocales == [.german])
}

@Test func singleLocaleRestrictsCharacterSensitiveRules() {
    #expect(Typograf(configuration: .russian).process("O'Connor") == "O'Connor")
    #expect(Typograf(configuration: .englishUS).process("д'Арк") == "д'Арк")
    #expect(Typograf(configuration: .init(locale: .french))
        .process("l'amour") == "l’amour")
    #expect(Typograf(configuration: .init(locale: .ukrainian))
        .process("п'ять") == "п’ять")
}

@Test func italianUsesItsShortWordListWithoutEnglishFallback() throws {
    let italian = RuleContext(configuration: .init(locale: .italian))
    let french = RuleContext(configuration: .init(locale: .french))
    let rule = try #require(CommonRules.all
        .first { $0.id == "common/nbsp/afterShortWordByList" })

    #expect(rule
        .transform("Questa è una lettera da Marco", italian) ==
        "Questa è una lettera da Marco")
    #expect(rule.transform("the house", french) == "the house")
}

@Test func localeSpecificRulesUseOnlyThePrimaryLocale() {
    #expect(Typograf(configuration: .init(locale: .ukrainian))
        .process("із за") == "із за")
    #expect(Typograf(configuration: .init(locale: .german))
        .process("Wort - Wort") == "Wort - Wort")
}

@Test(arguments: [
    (TypografLocale.bulgarian, "Хляб и сирене", "Хляб и сирене"),
    (.czech, "Jsme v Praze", "Jsme v Praze"),
    (.german, "Ich fahre mit dem Zug", "Ich fahre mit dem Zug"),
    (.french, "Je vais au marché avec ma sœur.", "Je vais au marché avec ma sœur."),
    (.hungarian, "A kenyér és az alma", "A kenyér és az alma"),
    (.polish, "Chleb i ser", "Chleb i ser"),
    (.slovak, "Idem v meste", "Idem v meste"),
    (.ukrainian, "Не натискайте", "Не натискайте"),
])
func shortWordListsUseThePrimaryLocale(locale: TypografLocale, input: String, expected: String) {
    let configuration = TypografConfiguration(locale: locale, shortWordLength: 0, lastWordLength: 0)
    #expect(Typograf(configuration: configuration).process(input) == expected)
}

@Test func localeCharacterSetsAffectCommonRules() {
    #expect(Typograf(configuration: .init(locale: .latvian)).process("mā'ja") == "mā’ja")
    #expect(Typograf(configuration: .init(locale: .french)).process("où'là") == "où’là")
}
