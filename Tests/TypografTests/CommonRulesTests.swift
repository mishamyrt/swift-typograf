import Testing
@testable import Typograf

private func applyCommonRule(_ id: RuleID, to text: String,
                             configuration: TypografConfiguration = .russian) -> String {
    let rule = CommonRules.all.first { $0.id == id }!
    return rule.transform(text, RuleContext(configuration: configuration))
}

@Test func commonRuleInventoryAndMetadata() {
    #expect(CommonRules.all.count == 41)
    #expect(Set(CommonRules.all.map(\.id)).count == 41)
    #expect(!CommonRules.all.contains { $0.id.rawValue.hasPrefix("common/html/") })
    #expect(!CommonRules.all.contains { $0.id == "common/punctuation/quoteLink" })
    #expect(!CommonRules.all.contains { $0.id == "common/nbsp/nowrap" })
    #expect(!CommonRules.all.contains { $0.id == "common/other/delBOM" })
    #expect(CommonRules.all.first { $0.id == "common/number/digitGrouping" }?.enabledByDefault == false)
    #expect(CommonRules.all.first { $0.id == "common/space/trimRight" }?.finalOnly == true)
}

@Test func commonNumbersAndSymbols() {
    #expect(applyCommonRule("common/number/digitGrouping", to: "1234567.89") == "1 234 567.89")
    #expect(applyCommonRule("common/number/times", to: "10 x 20") == "10×20")
    #expect(applyCommonRule("common/symbols/cf", to: "20 C") == "20 °C")
}

@Test func commonSpacingRulesMatchFocusedReferenceCases() {
    #expect(applyCommonRule("common/space/afterComma", to: "A,2") == "A, 2")
    #expect(applyCommonRule("common/space/delBeforePercent", to: "10 ‰") == "10‰")
    #expect(applyCommonRule("common/space/delRepeatN", to: "a\n\n\n\nb") == "a\n\nb")
    #expect(applyCommonRule("common/space/replaceTab", to: "a\tb") == "a    b")
}

@Test func commonNbspLocaleAndConfiguration() {
    var configuration = TypografConfiguration(locale: .russian, shortWordLength: 1, lastWordLength: 2)
    #expect(applyCommonRule("common/nbsp/afterShortWord", to: "Я и ты", configuration: configuration) == "Я и ты")
    #expect(applyCommonRule("common/nbsp/afterSectionMark", to: "§ 12", configuration: configuration) == "§ 12")
    configuration.locale = .englishUS
    #expect(applyCommonRule("common/nbsp/afterSectionMark", to: "§12", configuration: configuration) == "§ 12")
}

@Test func commonPunctuation() {
    #expect(applyCommonRule("common/punctuation/delDoublePunctuation", to: "Wait?? Really,, yes...") == "Wait? Really, yes...")
    #expect(applyCommonRule("common/punctuation/quote", to: "\"Outer \"inner\"\"", configuration: .englishUS) == "“Outer ‘inner’”")
    #expect(applyCommonRule("common/punctuation/quote", to: "\"2026\"", configuration: .russian) == "«2026»")
}
