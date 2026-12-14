import Foundation
import Testing
@testable import Typograf

/// Run every enabled rule, even when the prefilter would skip it.
private func unfiltered(_ input: String, configuration: TypografConfiguration) -> String {
    let protected = configuration.protectLinks ? ProtectedText(input) : nil
    var text = protected?.masked ?? input
    if configuration.mode == .editing {
        text = text.replacingOccurrences(of: "\u{00A0}", with: " ")
    }
    let context = RuleContext(configuration: configuration)
    for rule in BuiltinRules.all where rule.applies(to: context) {
        text = rule.transform(text, context)
    }
    return protected?.restore(text) ?? text
}

@Test func filteringPreservesRuleOrderAndConfiguration() {
    let samples = [
        "Текст\tс пробелами  \n\n\nКонец",
        "Вчера... - \"Он сказал!?\"",
        "До,как то и после. Слово а потом ещё.",
        "www.site.ru/a... и A@b.ru",
        "HTTPS://example.org/a--b?q=123,4",
        "a\u{301},б и 👩‍💻:тест",
        "١٢ x ٣٤ и §2, 1/2, №№п/п",
        "Цена 1234567 руб. и 2024-02-29",
        "В 1990-2000 гг. 1-3 мая, 10:00-11:00",
        "И. И. Иванов, т. е. из за угла",
        "P. P. S. ул. Ленина, дом 4",
        "WWW.Example.com  (c)(R)(тм)(Tm)",
        "Кто то был, но остался ли он?",
    ]
    let configurations: [TypografConfiguration] = [
        .russian, .englishUS, .init(locale: .french),
        .init(locales: [.russian, .englishUS], mode: .editing),
        .init(
            enabledRules: Set(BuiltInRuleID.allCases.map(\.ruleID)),
            protectLinks: false
        ),
        .init(disabledRules: ["common/space/replaceTab", "common/punctuation/hellip"]),
    ]
    for configuration in configurations {
        let typograf = Typograf(configuration: configuration)
        for sample in samples {
            let expected = unfiltered(sample, configuration: configuration)
            #expect(
                typograf.process(sample).utf8.elementsEqual(expected.utf8),
                "\(sample)"
            )
        }
    }
}

@Test func russianWordFiltersKeepIsolatedMatches() {
    let samples = [
        "ИЗ под", "Из за", "Из под", "Скажи ка", "Скажи кась", "Кой кто",
        "так таки", "кто нибудь", "что либо", "как то", "когда то",
        "ответ а потом", "он но ты", "мы же тут", "см. текст", "им. Пушкина",
        "мк-н Центр", "Мкр-н Центр", "литер Б", "эТ. 5", "п-д 5", "5 этаж",
        "Г. Москва", "А. Б. Иванов", "т. д.", "ООО Пример", "I-X вв.",
    ] + RussianRules.addressAbbreviations.map { "\($0). Пример" }
    for text in samples {
        let features = TextFeatures(text)
        for rule in RussianRules.all where !features.mayMatch(rule.builtIn) {
            let result = rule.transform(text, RuleContext(configuration: .russian))
            #expect(result == text, "\(rule.id.rawValue) skipped for \(text)")
        }
    }
}

@Test func russianShortWordRulesRemainIndependent() {
    let sample = "Я и мы для них"
    let byLength =
        Typograf(
            configuration: .init(disabledRules: ["common/nbsp/afterShortWordByList"])
        )
    let byList = Typograf(configuration: .init(shortWordLength: 0))
    #expect(byLength.process(sample) == "Я и мы для них")
    #expect(byList.process(sample) == "Я и мы для них")
    #expect(Typograf().process(sample) == "Я и мы для них")
}

@Test func russianShortWordsRespectUnicodeBoundaries() {
    let input = "☃я дом (я дом «ДЛЯ нас\nи мы тут\u{2028}ты там\tон тут е\u{301} дом"
    let typograf =
        Typograf(configuration: .init(disabledRules: ["common/space/replaceTab"]))
    #expect(typograf
        .process(input) ==
        "☃я дом (я дом «ДЛЯ нас\nи мы тут\u{2028}ты там\tон тут е\u{301} дом")
}

@Test func longRunsPreserveWhitespaceAndParticleSemantics() {
    let spaces = String(repeating: " ", count: 2000)
    let word = String(repeating: "а", count: 2000)
    #expect(Typograf()
        .process("Доход" + spaces + "после" + spaces + "\nконец" + spaces) ==
        "Доход после\nконец")
    #expect(Typograf().process("Скажи ка дай ка") == "Скажи-ка дай-ка")
    #expect(Typograf().process(word + " ка") == word + "-ка")
}

@Test func combinedShortWordsMatchIndependentRules() {
    let source = "Я и мы для них, С КЕМ и как он?\n«в доме» (у неё)\u{85}ты тут «ОБО мне» ᲀ дом"
    let inputs = [
        source, "Я и мы для них", "слово\u{2029}ЕСЛИ вы тут",
        "А в доме е\u{301} и мы в нём", "🤔я дом xя дом 1а дом",
        LocaleProfile[.russian].shortWords.joined(separator: " ") + " слово",
    ]
    for length in 0 ... 5 {
        let config = TypografConfiguration(shortWordLength: length)
        for input in inputs {
            let expected = unfiltered(input, configuration: config)
            #expect(Typograf(configuration: config).process(input).utf8
                .elementsEqual(expected.utf8))
        }
    }
}
