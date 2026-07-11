import Testing
@testable import Typograf

private func quote(_ source: String, locale: String) -> String {
    QuoteProcessor.process(
        source,
        profile: LocaleProfile[TypografLocale(rawValue: locale)!]
    )
}

@Test(arguments: [
    ("ru", "\"Внешняя \"внутренняя\"\"", "«Внешняя „внутренняя“»"),
    ("en-US", "\"Outer \"inner\"\"", "“Outer ‘inner’”"),
    ("en-GB", "\"Outer \"inner\"\"", "‘Outer “inner”’"),
    ("de", "\"Außen \"innen\"\"", "„Außen ‚innen‘“"),
    ("fi", "\"Ulompi \"sisempi\"\"", "”Ulompi ’sisempi’”"),
    ("fr", "\"Extérieur \"intérieur\"\"", "« Extérieur ‹ intérieur › »"),
    ("da", "\"Ydre \"indre\"\"", "»Ydre ›indre‹«"),
    ("hu", "\"Külső \"belső\"\"", "„Külső »belső«”"),
])
func localeQuotePairs(locale: String, source: String, expected: String) {
    #expect(quote(source, locale: locale) == expected)
}

@Test func normalizesCandidateQuotesAndIsIdempotent() {
    let once = quote("«Outer „inner“»", locale: "en-US")
    #expect(once == "“Outer ‘inner’”")
    #expect(quote(once, locale: "en-US") == once)
}

@Test func frenchSpacingIsNormalizedToNarrowNoBreakSpaces() {
    let expected = "« bonjour »"
    #expect(quote("« bonjour »", locale: "fr") == expected)
    #expect(quote(expected, locale: "fr") == expected)
}

@Test func malformedNestingIsClampedAndPreservesUnresolvedQuotes() {
    #expect(quote("\"one \"two \"three", locale: "en-US") == "“one ‘two ‘three")
    #expect(quote("word \" word", locale: "en-US") == "word \" word")
    #expect(quote("word\"", locale: "en-US") == "word”")
}

@Test func everyCandidateIsUsedByTheProcessor() {
    let profile = LocaleProfile[.englishUS]
    for candidate in LocaleProfile.quoteCandidates {
        let source = "\(candidate)word\(candidate)"
        #expect(QuoteProcessor.process(source, profile: profile) == "“word”")
    }
}

@Test func quoteFreeTextReturnsUnchanged() {
    let source = String(repeating: "Plain text without quotes. ", count: 1000)
    #expect(QuoteProcessor.process(source, profile: LocaleProfile[.englishUS]) == source)
}
