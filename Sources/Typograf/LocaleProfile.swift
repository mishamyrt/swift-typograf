struct LocaleProfile {
    struct Quotes: Equatable {
        let left: [Character]
        let right: [Character]
        let usesSpacing: Bool
        let removesDuplicates: Bool

        init(
            left: String,
            right: String,
            usesSpacing: Bool = false,
            removesDuplicates: Bool = false
        ) {
            self.left = Array(left)
            self.right = Array(right)
            self.usesSpacing = usesSpacing
            self.removesDuplicates = removesDuplicates
        }
    }

    let characterPattern: String
    let quotes: Quotes
    let shortWords: [String]

    var openingQuotes: [Character] {
        quotes.left
    }

    var closingQuotes: [Character] {
        quotes.right
    }

    var usesNarrowQuoteSpaces: Bool {
        quotes.usesSpacing
    }

    var removesDuplicateQuotes: Bool {
        quotes.removesDuplicates
    }

    init(characterPattern: String, quotes: Quotes, shortWords: String? = nil) {
        self.characterPattern = characterPattern
        self.quotes = quotes
        self.shortWords = shortWords?.split(separator: "|").map(String.init) ?? []
    }

    static let quoteCandidates = Set("«‹»›„“‟”\"")

    static let byLocale: [TypografLocale: Self] = [
        .belarusian: .init(
            characterPattern: "абвгдежзйклмнопрстуфхцчшыьэюяёіўґ",
            quotes: .init(left: "«„«", right: "»“»")
        ),
        .bulgarian: .init(
            characterPattern: "абвгдежзийклмнопрстуфхцчшщъьюя",
            quotes: .init(left: "„", right: "“"),
            shortWords: "а|в|и|о|с|у"
        ),
        .catalan: .init(
            characterPattern: "a-zàçèéíïòóúü",
            quotes: .init(left: "«“‘", right: "»”’")
        ),
        .czech: .init(
            characterPattern: "a-záéíóúýčďěňřšťůž",
            quotes: .init(left: "„‚»", right: "“‘«"),
            shortWords: "k|s|v|z"
        ),
        .danish: .init(
            characterPattern: "a-zåæø",
            quotes: .init(left: "»", right: "«")
        ),
        .german: .init(
            characterPattern: "a-zßẞäöü",
            quotes: .init(left: "„‚", right: "“‘"),
            shortWords: "ab|aber|als|am|an|ans|auf|aufs|aus|bei|beim|bis|da|das|dass|dem|den|denn|der|des|die|doch|ein|eine|für|fürs|im|in|ins|mit|nach|ob|oder|ohne|seit|so|über|um|ums|und|vom|von|vor|weil|wenn|wie|zu|zum|zur"
        ),
        .greek: .init(
            characterPattern: "ΐάέήίΰαβγδεζηθικλμνξοπρςστυφχψωϊϋόύώϲάέήίόύώ",
            quotes: .init(left: "«“‘", right: "»”’")
        ),
        .englishGB: .init(
            characterPattern: "a-z",
            quotes: .init(left: "‘“‘", right: "’”’"),
            shortWords: "a|an|and|as|at|bar|but|by|for|if|in|nor|not|of|off|on|or|out|per|pro|so|the|to|up|via|yet"
        ),
        .englishUS: .init(
            characterPattern: "a-z",
            quotes: .init(left: "“‘“", right: "”’”"),
            shortWords: "a|an|and|as|at|bar|but|by|for|if|in|nor|not|of|off|on|or|out|per|pro|so|the|to|up|via|yet"
        ),
        .esperanto: .init(
            characterPattern: "abcdefghijklmnoprstuvzĉĝĥĵŝŭ",
            quotes: .init(left: "“‘“", right: "”’”")
        ),
        .spanish: .init(
            characterPattern: "a-záéíñóúü",
            quotes: .init(left: "«“‘", right: "»”’")
        ),
        .estonian: .init(
            characterPattern: "a-zäõöüšž",
            quotes: .init(left: "„", right: "“")
        ),
        .finnish: .init(
            characterPattern: "a-zšžåäö",
            quotes: .init(left: "”’", right: "”’")
        ),
        .french: .init(
            characterPattern: "a-zàâçèéêëîïôùûüÿœæ",
            quotes: .init(left: "«“‘", right: "»”’", usesSpacing: true),
            shortWords: "à|au|aux|avec|car|chez|dans|de|des|donc|du|en|et|hors|la|le|les|mais|ni|or|ou|par|pas|pour|que|sans|si|sous|sur|un|une|vers"
        ),
        .irish: .init(
            characterPattern: "abcdefghilmnoprstuvwxyzáéíóú",
            quotes: .init(left: "‘“‘", right: "’”’")
        ),
        .hungarian: .init(
            characterPattern: "a-záäéíóöúüőű",
            quotes: .init(left: "„»’", right: "”«’"),
            shortWords: "a|az"
        ),
        .italian: .init(
            characterPattern: "a-zàéèìòù",
            quotes: .init(left: "«“‘", right: "»”’"),
            shortWords: "a|da|di|in|la|il|lo|e|o|se|su|che|come|ma|è|ho|ha|sa"
        ),
        .latvian: .init(
            characterPattern: "a-zāčēģīķļņšūž",
            quotes: .init(left: "“", right: "”")
        ),
        .dutch: .init(
            characterPattern: "a-záäçèéêëíîïñóöúûü",
            quotes: .init(left: "‘“‘", right: "’”’")
        ),
        .norwegian: .init(
            characterPattern: "a-zàåæèéêòóôø",
            quotes: .init(left: "«‘«", right: "»’»")
        ),
        .polish: .init(
            characterPattern: "abcdefghijklmnoprstuvwxyzóąćęłńśźż",
            quotes: .init(left: "„«‘", right: "”»’"),
            shortWords: "a|i|o|u|w|z"
        ),
        .romanian: .init(
            characterPattern: "a-zăâîșț",
            quotes: .init(left: "„«„", right: "”»”")
        ),
        .russian: .init(
            characterPattern: "а-яё",
            quotes: .init(left: "«„‚", right: "»“‘", removesDuplicates: true),
            shortWords: "а|без|в|во|если|да|до|для|за|и|или|из|к|ко|как|ли|на|но|не|ни|о|об|обо|от|по|про|при|под|с|со|то|у"
        ),
        .slovak: .init(
            characterPattern: "a-záäéíóôúýčďĺľňŕšťž",
            quotes: .init(left: "„‚»", right: "“‘«"),
            shortWords: "k|o|s|u|v|z"
        ),
        .slovenian: .init(
            characterPattern: "a-zčšž",
            quotes: .init(left: "„‚", right: "“‘")
        ),
        .serbian: .init(
            characterPattern: "abcdefghijklmnoprstuvzćčđšž",
            quotes: .init(left: "„’", right: "”’")
        ),
        .swedish: .init(
            characterPattern: "a-zàäåéö",
            quotes: .init(left: "”’", right: "”’")
        ),
        .turkish: .init(
            characterPattern: "abcdefghijklmnoprstuvyzâçîöûüİğış",
            quotes: .init(left: "“‘“", right: "”’”")
        ),
        .ukrainian: .init(
            characterPattern: "абвгдежзийклмнопрстуфхцчшщьюяєіїґ",
            quotes: .init(left: "«„«", right: "»“»"),
            shortWords: "а|в|до|з|за|зі|зо|і|із|й|на|не|ні|о|об|од|по|та|у"
        ),
    ]

    static subscript(locale: TypografLocale) -> Self {
        guard let profile = byLocale[locale] else {
            preconditionFailure("Missing locale profile for \(locale.rawValue)")
        }
        return profile
    }
}
