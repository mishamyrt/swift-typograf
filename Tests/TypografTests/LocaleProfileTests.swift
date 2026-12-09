import Testing
@testable import Typograf

private let supportedLocales: [TypografLocale] = [
    .belarusian, .bulgarian, .catalan, .czech, .danish, .german, .greek,
    .englishGB, .englishUS, .esperanto, .spanish, .estonian, .finnish,
    .french, .irish, .hungarian, .italian, .latvian, .dutch, .norwegian,
    .polish, .romanian, .russian, .slovak, .slovenian, .serbian, .swedish,
    .turkish, .ukrainian,
]

@Test func localeProfilesAreComplete() {
    #expect(supportedLocales.count == 29)
    #expect(Set(supportedLocales).count == supportedLocales.count)
    #expect(Set(LocaleProfile.byLocale.keys) == Set(supportedLocales))
}

@Test func localeProfileInvariants() {
    for locale in supportedLocales {
        let profile = LocaleProfile[locale]
        #expect(!profile.characterPattern.isEmpty)
        #expect(!profile.quotes.left.isEmpty)
        #expect(profile.quotes.left.count == profile.quotes.right.count)
        #expect(profile.shortWords.allSatisfy { !$0.isEmpty && !$0.contains("|") })
    }
}

@Test func localeProfileSourceExceptionsAreExact() {
    #expect(LocaleProfile.quoteCandidates == Set("«‹»›„“‟”\""))
    #expect(LocaleProfile[.french].quotes.usesSpacing)
    #expect(LocaleProfile[.russian].quotes.removesDuplicates)
    #expect(supportedLocales.filter { LocaleProfile[$0].quotes.usesSpacing } == [.french])
    #expect(supportedLocales
        .filter { LocaleProfile[$0].quotes.removesDuplicates } == [.russian])
}

@Test func localeProfileShortWordsAreExact() {
    let english = [
        "a",
        "an",
        "and",
        "as",
        "at",
        "bar",
        "but",
        "by",
        "for",
        "if",
        "in",
        "nor",
        "not",
        "of",
        "off",
        "on",
        "or",
        "out",
        "per",
        "pro",
        "so",
        "the",
        "to",
        "up",
        "via",
        "yet",
    ]
    #expect(LocaleProfile[.englishUS].shortWords == english)
    #expect(LocaleProfile[.englishGB].shortWords == english)
    #expect(LocaleProfile[.italian].shortWords == [
        "a",
        "da",
        "di",
        "in",
        "la",
        "il",
        "lo",
        "e",
        "o",
        "se",
        "su",
        "che",
        "come",
        "ma",
        "è",
        "ho",
        "ha",
        "sa",
    ])
    #expect(LocaleProfile[.russian].shortWords == [
        "а",
        "без",
        "в",
        "во",
        "если",
        "да",
        "до",
        "для",
        "за",
        "и",
        "или",
        "из",
        "к",
        "ко",
        "как",
        "ли",
        "на",
        "но",
        "не",
        "ни",
        "о",
        "об",
        "обо",
        "от",
        "по",
        "про",
        "при",
        "под",
        "с",
        "со",
        "то",
        "у",
    ])
    #expect(supportedLocales.filter { !LocaleProfile[$0].shortWords.isEmpty } == [
        .bulgarian,
        .czech,
        .german,
        .englishGB,
        .englishUS,
        .french,
        .hungarian,
        .italian,
        .polish,
        .russian,
        .slovak,
        .ukrainian,
    ])
}
