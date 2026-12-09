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
    ("fr", "\"Extérieur \"intérieur\"\"", "« Extérieur “intérieur” »"),
    ("da", "\"Ydre \"indre\"\"", "»Ydre »indre««"),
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

@Test(arguments: [
    ("be", "«a „b «c» b“ a»"),
    ("bg", "„a „b „c“ b“ a“"),
    ("ca", "«a “b ‘c’ b” a»"),
    ("cs", "„a ‚b »c« b‘ a“"),
    ("da", "»a »b »c« b« a«"),
    ("de", "„a ‚b ‚c‘ b‘ a“"),
    ("el", "«a “b ‘c’ b” a»"),
    ("en-GB", "‘a “b ‘c’ b” a’"),
    ("en-US", "“a ‘b “c” b’ a”"),
    ("eo", "“a ‘b “c” b’ a”"),
    ("es", "«a “b ‘c’ b” a»"),
    ("et", "„a „b „c“ b“ a“"),
    ("fi", "”a ’b ’c’ b’ a”"),
    ("fr", "«\u{202F}a “b ‘c’ b” a\u{202F}»"),
    ("ga", "‘a “b ‘c’ b” a’"),
    ("hu", "„a »b ’c’ b« a”"),
    ("it", "«a “b ‘c’ b” a»"),
    ("lv", "“a “b “c” b” a”"),
    ("nl", "‘a “b ‘c’ b” a’"),
    ("no", "«a ‘b «c» b’ a»"),
    ("pl", "„a «b ‘c’ b» a”"),
    ("ro", "„a «b „c” b» a”"),
    ("ru", "«a „b ‚c‘ b“ a»"),
    ("sk", "„a ‚b »c« b‘ a“"),
    ("sl", "„a ‚b ‚c‘ b‘ a“"),
    ("sr", "„a ’b ’c’ b’ a”"),
    ("sv", "”a ’b ’c’ b’ a”"),
    ("tr", "“a ‘b “c” b’ a”"),
    ("uk", "«a „b «c» b“ a»"),
])
func threeQuoteLevelsAreIdempotent(locale: String, expected: String) {
    let input = "\"a \"b \"c\" b\" a\""
    #expect(quote(input, locale: locale) == expected)
    #expect(quote(expected, locale: locale) == expected)
}

@Test func quoteDepthAndApostrophes() {
    let deep = "“a ‘b “c “d” c” b’ a”"
    #expect(quote("\"a \"b \"c \"d\" c\" b\" a\"", locale: "en-US") == deep)
    #expect(quote(deep, locale: "en-US") == deep)
    #expect(quote("‘outer \"inner\"’", locale: "en-GB") == "‘outer “inner”’")
    #expect(quote("‘outer \"inner\"’", locale: "nl") == "‘outer “inner”’")
    #expect(quote("‘Dogs’ toys and \"cats\"’", locale: "en-GB") == "‘Dogs’ toys and “cats”’")
    #expect(quote("Dogs’ toys and isn’t it?", locale: "en-GB") == "Dogs’ toys and isn’t it?")
    #expect(quote("’90s writers", locale: "en-US") == "’90s writers")
    #expect(quote("\"writers’\"", locale: "en-US") == "“writers’”")
    #expect(quote("« Extérieur ‹ intérieur › »", locale: "fr") == "« Extérieur “intérieur” »")
    #expect(quote("A-t-il dit \"demain\" ?", locale: "fr") == "A-t-il dit « demain » ?")
}

@Test(arguments: [
    ("ru", "Корпус 19\" и экран 15,6\", модель \"Экран 24\".", "Корпус 19″ и экран 15,6″, модель «Экран 24»."),
    ("ru", "Модель «Экран 24» и экран 19»", "Модель «Экран 24» и экран 19»"),
    ("en-US", "The 19\" display is called \"Studio 24\".", "The 19″ display is called “Studio 24”."),
    ("en-GB", "The \"Studio 24\" monitor is 19\".", "The ‘Studio 24’ monitor is 19″."),
    ("fi", "Mallin \"Studio 24\" näytön koko on 19\".", "Mallin ”Studio 24” näytön koko on 19″."),
    ("fr", "L’écran de 15,6\" est vendu sous le nom \"Studio 24\".", "L’écran de 15,6″ est vendu sous le nom « Studio 24 »."),
])
func inchMarksAndNumericQuotes(locale: String, input: String, expected: String) {
    #expect(quote(input, locale: locale) == expected)
    #expect(quote(expected, locale: locale) == expected)
}
