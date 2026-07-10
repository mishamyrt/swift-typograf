import Testing
@testable import Typograf

@Test func russianSmoke() {
    let result = Typograf().process("\"Иванов И. И. сказал...\" - в 2025 году")
    #expect(result == "«Иванов И. И. сказал…» — в 2025 году")
}

@Test func englishQuotesAndDash() {
    let result = Typograf(configuration: .englishUS).process("\"Hello, world\" - he said")
    #expect(result == "“Hello, world” — he said")
}

@Test func protectsLinks() {
    let source = "Сайт https://example.com/a-b?q=x,y и mail@example.com"
    let result = Typograf().process(source)
    #expect(result.contains("https://example.com/a-b?q=x,y"))
    #expect(result.contains("mail@example.com"))
}

@Test func isIdempotent() {
    let typograf = Typograf()
    let once = typograf.process("Он сказал... - \"Привет\"")
    #expect(typograf.process(once) == once)
}

@Test func fullRuleInventoryHasNoHTMLRules() {
    #expect(BuiltinRules.all.count == 93)
    #expect(Set(BuiltinRules.all.map(\.id)).count == 93)
    #expect(!BuiltinRules.all.contains { $0.id.rawValue.contains("/html/") })
    #expect(!BuiltinRules.all.contains { $0.id.rawValue.contains("/optalign/") })
    #expect(Set(BuiltInRuleID.allCases.map(\.ruleID)) == Set(BuiltinRules.all.map(\.id)))
}

@Test func optionalRulesAndPhasesUsePublicAPI() {
    var configuration = TypografConfiguration(
        enabledRules: ["common/number/digitGrouping", "common/space/insertFinalNewline"]
    )
    #expect(Typograf(configuration: configuration).process("Цена 123456 рублей") == "Цена 123 456 рублей\n")

    configuration.enabledRules = ["common/nbsp/replaceNbsp"]
    #expect(Typograf(configuration: configuration).process("В доме") == "В доме")
}

@Test func unicodeAndProtectedTextSurviveUTF16Processing() {
    let source = "🙂 Сайт https://example.com/a--b?q=привет, почта a-b@example.com"
    let result = Typograf().process(source)
    #expect(result.hasPrefix("🙂 Сайт"))
    #expect(result.contains("https://example.com/a--b?q=привет"))
    #expect(result.contains("a-b@example.com"))
}

@Test func allRuleExpressionsCompile() {
    for locale in [TypografLocale.russian, .englishUS, .englishGB] {
        let context = RuleContext(configuration: TypografConfiguration(locale: locale))
        for rule in BuiltinRules.all {
            _ = rule.transform("", context)
        }
    }
}

@Test func restoresManyProtectedValues() {
    let links = (0..<100).map { "https://example.com/path-\($0)?a=b,c" }
    let source = links.joined(separator: " ")
    #expect(Typograf().process(source) == source)
}
