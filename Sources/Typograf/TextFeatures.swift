/// Only skip a rule when a necessary part of its pattern is absent.
/// Use scalars because ICU can match inside a Swift Character.
struct TextFeatures {
    /// Longest word checked below is «нибудь». Retain one extra letter
    /// while scanning so a longer word never passes as its prefix.
    private static let maxWordBytes = 6 * 2

    private var ascii = [Bool](repeating: false, count: 128)
    private var digit = false
    private var dash = false
    private var latin = false
    private var ellipsis = false
    private var numberSign = false
    private var paragraph = false
    private var section = false
    private var repeatedBlank = false
    private var trailingBlank = false
    private var doubledPunctuation = false
    private var repeatedExclamation = false
    private var possiblePhone = false
    private var colonAfterNonDigit = false
    private var spaceBeforePunctuation = false
    private var doubleDot = false
    private var hasExtendedCyrillic = false
    private var quote = false
    private var nearDots = false
    private var upperDot = false
    private var commaWithoutSpace = false
    private var twoUppercase = false
    private var fourDigits = false
    private var russianWords: Set<String> = []
    private var dottedWords: Set<String> = []

    var mayContainLinks: Bool {
        has("@") || has("/") || ((has("W") || has("w")) && has("."))
    }

    init(_ text: String) {
        var previous: Unicode.Scalar = "\0"
        var word = ""
        // Abbreviations allow a space and up to three letters between dots.
        var sinceDot = 5
        var digitCount = 0
        var phoneDigits = 0
        var runLength = 0
        for scalar in text.unicodeScalars {
            if scalar == ":", digitCount == 0 { colonAfterNonDigit = true }
            if previous == ",", scalar != " " { commaWithoutSpace = true }
            if scalar == "." {
                if sinceDot <= 4 { nearDots = true }
                sinceDot = 0
                if previous.isRussianUppercase { upperDot = true }
            } else {
                sinceDot += 1
            }
            if scalar.isRussianLetter {
                if word.utf8.count <= Self
                    .maxWordBytes { word.unicodeScalars.append(scalar) }
            } else if !word.isEmpty {
                record(word, beforeDot: scalar == ".")
                word = ""
            }
            if scalar.isRussianUppercase,
               previous.isRussianUppercase { twoUppercase = true }
            if scalar.isASCII { ascii[Int(scalar.value)] = true }
            // Phone formatting needs at least five digits in one candidate.
            if scalar.properties.generalCategory == .decimalNumber {
                digit = true
                digitCount += 1
                phoneDigits += 1
                if phoneDigits >= 5 { possiblePhone = true }
                if digitCount >= 4 { fourDigits = true }
            } else {
                digitCount = 0
                switch scalar {
                case " ", "\u{00A0}", "(", ")", "-": break
                default: phoneDigits = 0
                }
            }
            if scalar != previous {
                if runLength == 2 { doubledPunctuation = true }
                runLength = 0
            }
            switch scalar {
            case "\u{1C80}" ... "\u{1C8F}": hasExtendedCyrillic = true
            case "A" ... "Z", "a" ... "z": latin = true
            case "-", "‒", "–", "—": dash = true
            case "…": ellipsis = true
            case "№": numberSign = true
            case "¶": paragraph = true
            case "§": section = true
            case " ", "\t":
                if previous == " " || previous == "\t" { repeatedBlank = true }
            case "\n":
                if previous == " " || previous == "\t" { trailingBlank = true }
            case ".", ",", ":", "!", ";", "?":
                if previous == " " { spaceBeforePunctuation = true }
                runLength += 1
                if runLength == 2 {
                    if scalar == "." { doubleDot = true }
                    if scalar == "!" { repeatedExclamation = true }
                }
            case "\"", "«", "‹", "»", "›", "„", "“", "‟", "”", "‘", "’", "‚":
                quote = true
            default: break
            }
            previous = scalar
        }
        if runLength == 2 { doubledPunctuation = true }
        record(word, beforeDot: false)
    }

    private mutating func record(_ word: String, beforeDot: Bool) {
        guard !word.isEmpty, word.utf8.count <= Self.maxWordBytes else { return }
        let lower = word.lowercased()
        russianWords.insert(lower)
        if beforeDot { dottedWords.insert(lower) }
    }

    /// Hyphens split пр-т, б-р and п-д into separate words.
    private var mayContainAddress: Bool {
        hasExtendedCyrillic ||
            !dottedWords.isDisjoint(with: RussianRules.addressAbbreviations) ||
            !dottedWords.isDisjoint(with: ["г", "д", "кв", "под", "эт", "т", "р"]) ||
            !russianWords.isDisjoint(with: [
                "мкр",
                "мк",
                "мкрн",
                "литер",
                "дом",
                "этаж",
            ]) ||
            (dash && russianWords.contains("д"))
    }

    private func has(_ scalar: Unicode.Scalar) -> Bool { scalar
        .isASCII && ascii[Int(scalar.value)]
    }

    func mayMatch(_ id: BuiltInRuleID?) -> Bool {
        switch id {
        case .commonSymbolsCF, .commonNumberDigitGrouping, .commonNumberTimes,
             .commonSpaceDelBeforePercent, .commonNbspAfterNumber,
             .commonNbspBeforeShortLastNumber, .commonNbspDPI,
             .russianNumberComma, .russianNumberOrdinals, .russianSpaceYear,
             .russianNbspDayMonth, .russianNbspMln, .russianNbspPage,
             .russianNbspRubleKopek, .russianNbspM,
             .russianMoneyCurrency, .russianMoneyRuble,
             .russianDateWeekday:
            digit
        case .russianOtherPhoneNumber: possiblePhone
        case .englishUSDashMain, .englishGBDashMain, .russianDashMain,
             .russianDashDirectSpeech, .russianDashMonth,
             .russianDashSurname, .russianDashWeekday:
            dash
        case .russianDashYears, .russianNbspYears: fourDigits && dash
        case .russianNbspYear, .russianDateFromISO: fourDigits
        case .russianDashDaysMonth, .russianDashDecade, .russianDashTime:
            digit && dash
        case .commonSymbolsArrow: has("-") && (has("<") || has(">"))
        case .commonSymbolsCopy, .commonSpaceBeforeBracket: has("(")
        case .commonNumberFraction: has("/")
        case .commonNumberMathSigns: has("=") || has("+")
        case .commonSpaceReplaceTab: has("\t")
        case .commonSpaceDelTrailingBlanks: trailingBlank
        case .commonSpaceDelRepeatN: has("\n")
        case .commonSpaceDelRepeatSpace: repeatedBlank
        case .commonSpaceAfterColon: colonAfterNonDigit
        case .commonSpaceAfterComma: commaWithoutSpace
        case .commonSpaceAfterQuestionMark: has("?")
        case .commonSpaceAfterExclamationMark: has("!")
        case .commonSpaceAfterSemicolon: has(";")
        case .commonSpaceBracket: has("(") || has(")")
        case .commonSpaceSquareBracket: has("[") || has("]")
        case .commonSpaceDelBeforeDot, .commonSpaceDelBeforePunctuation,
             .commonSpaceDelBetweenExclamationMarks: spaceBeforePunctuation
        case .commonPunctuationApostrophe: has("'")
        case .commonPunctuationDelDoublePunctuation: doubledPunctuation
        case .russianPunctuationExclamation: repeatedExclamation
        case .commonPunctuationHellip: doubleDot
        case .commonPunctuationQuote: quote
        case .commonNbspAfterParagraphMark: paragraph
        case .commonNbspAfterSectionMark: section
        case .russianSymbolsNN, .russianNbspAfterNumberSign: numberSign
        case .russianSpaceAfterHellip, .russianPunctuationHellipQuestion:
            doubleDot || ellipsis
        case .russianPunctuationExclamationQuestion:
            has("!") && has("?")
        case .russianNbspAbbr, .russianNbspPS: nearDots
        case .russianNbspInitials: upperDot
        case .russianNbspSee: hasExtendedCyrillic || !dottedWords.isDisjoint(with: [
                "см",
                "им",
            ])
        case .russianNbspAddr: mayContainAddress
        case .russianNbspOOO: twoUppercase
        case .russianNbspBeforeParticle: !russianWords.isDisjoint(with: [
                "ли",
                "ль",
                "же",
                "ж",
                "бы",
                "б",
            ])
        case .russianPunctuationAno: !russianWords.isDisjoint(with: ["а", "но"])
        case .russianDashIzpod: russianWords.contains("под")
        case .russianDashIzza: russianWords.contains("за")
        case .russianDashKa: !russianWords.isDisjoint(with: ["ка", "кась"])
        case .russianDashKoe: !russianWords.isDisjoint(with: ["кое", "кой"])
        case .russianDashTaki: russianWords.contains("таки")
        case .russianDashTo: !russianWords.isDisjoint(with: ["то", "либо", "нибудь"])
        case .russianDashKakto: russianWords.contains("то")
        case .russianNbspCenturies,
             .russianDashCenturies: has("V") || has("I") || has("X")
        case .russianTypoSwitchingKeyboardLayout: latin
        default: true
        }
    }
}

extension Unicode.Scalar {
    fileprivate var isRussianLetter: Bool {
        ("А" ... "я").contains(self) || self == "Ё" || self == "ё"
    }

    fileprivate var isRussianUppercase: Bool {
        ("А" ... "Я").contains(self) || self == "Ё"
    }
}
