import Testing
@testable import Typograf

private func applyRussianRule(_ id: RuleID, to text: String, mode: ProcessingMode = .final, enabled: Bool = false) -> String {
    var configuration = TypografConfiguration(mode: mode)
    if enabled { configuration.enabledRules.insert(id) }
    let context = RuleContext(configuration: configuration)
    guard let rule = RussianRules.all.first(where: { $0.id == id }), rule.applies(to: context) else { return text }
    return rule.transform(text, context)
}

@Test func russianRuleCatalogMetadata() {
    #expect(RussianRules.all.count == 50)
    #expect(RussianRules.all.map(\.order) == RussianRules.all.map(\.order).sorted())
    #expect(RussianRules.all.filter { !$0.enabledByDefault }.map(\.id) == ["ru/dash/de", "ru/money/currency", "ru/money/ruble", "ru/other/accent"])
    #expect(Set(RussianRules.all.filter(\.finalOnly).map(\.id)) == ["ru/punctuation/exclamation", "ru/other/phone-number"])
}

@Test func russianDashAndNbspRules() {
    #expect(applyRussianRule("ru/dash/years", to: "1990 - 2000 гг.") == "1990–2000 гг.")
    #expect(applyRussianRule("ru/dash/to", to: "кто нибудь, как то") == "кто-нибудь, как то")
    #expect(applyRussianRule("ru/nbsp/initials", to: "А. С. Пушкин") == "А. С. Пушкин")
    #expect(applyRussianRule("ru/nbsp/afterNumberSign", to: "№ 12") == "№ 12")
}

@Test func russianDatePunctuationAndDisabledRules() {
    #expect(applyRussianRule("ru/date/fromISO", to: "Дата 2026-07-10.") == "Дата 10.07.2026.")
    #expect(applyRussianRule("ru/punctuation/exclamationQuestion", to: "Что!? Правда") == "Что?! Правда")
    #expect(applyRussianRule("ru/other/accent", to: "молокО!", enabled: true) == "молоко́!")
    #expect(applyRussianRule("ru/other/accent", to: "молокО!") == "молокО!")
    #expect(applyRussianRule("ru/punctuation/exclamation", to: "Да!!", mode: .editing) == "Да!!")
}

@Test(arguments: [
    ("23.02.2005-24.05.2025", "23.02.2005-24.05.2025"),
    ("23.02.2005-2025-05-24", "23.02.2005-24.05.2025"),
    ("2005-02-23-2025-05-24", "23.02.2005-24.05.2025"),
    ("02/23/2005-05/24/2025", "23.02.2005-24.05.2025"),
    ("11/22/2010", "22.11.2010"),
    ("2025-02-29", "2025-02-29"),
    ("04/31/2025", "04/31/2025"),
    ("02/29/1900", "02/29/1900"),
    ("02/29/2000", "29.02.2000"),
    ("0000-02-29", "29.02.0000"),
    ("2024-02-29", "29.02.2024"),
    ("12010-02-01 и 11/22/20100", "12010-02-01 и 11/22/20100"),
])
func processesOnlyValidCalendarDates(input: String, expected: String) {
    let typograf = Typograf()
    #expect(typograf.process(input) == expected)
    #expect(typograf.process(expected) == expected)
}

@Test func preservesNuAWithoutSkippingConjunctionsAfterOtherWords() {
    #expect(Typograf().process("Ну а что было дальше?") == "Ну а что было дальше?")
    #expect(applyRussianRule("ru/punctuation/ano", to: "Ну а что? Ну, а что?") == "Ну а что? Ну, а что?")
    #expect(applyRussianRule("ru/punctuation/ano", to: "К окну а он остался.") == "К окну, а он остался.")
}

@Test func russianPhoneNumbersMatchReferenceGrouping() {
    #expect(applyRussianRule(
        "ru/other/phone-number",
        to: "Телефон: +7 (999) 123-45-67"
    ) == "Телефон: +7 999 123-45-67")
    #expect(applyRussianRule(
        "ru/other/phone-number",
        to: "моб. 8 999 123 45 67"
    ) == "моб. 8 999 123-45-67")
    #expect(applyRussianRule(
        "ru/other/phone-number",
        to: "тел. +7 (812) 123-45-67"
    ) == "тел. +7 (812) 123-45-67")
    #expect(applyRussianRule(
        "ru/other/phone-number",
        to: "Звоните +7 (495) 123-45-67, офис"
    ) == "Звоните +7 495 123-45-67, офис")
}
