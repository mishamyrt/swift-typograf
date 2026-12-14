import Foundation

enum RussianRules {
    static let addressAbbreviations: Set<String> = [
        "обл", "кр", "ст", "пос", "с", "д", "ул", "пер", "пр", "пр-т", "просп",
        "пл", "бул", "б-р", "наб", "ш", "туп", "оф", "ком", "комн", "уч", "вл",
        "влад", "стр", "кор",
    ]
    private static let addressPattern = addressAbbreviations.sorted().joined(separator: "|")
    private static let ru: Set<TypografLocale> = [.russian]
    private static let dash = #"--?|‒|–|—"#
    private static let months = "январь|февраль|март|апрель|май|июнь|июль|август|сентябрь|октябрь|ноябрь|декабрь"
    private static let monthsGen = "января|февраля|марта|апреля|мая|июня|июля|августа|сентября|октября|ноября|декабря"
    private static let monthsPre = "январе|феврале|марте|апреле|мае|июне|июле|августе|сентябре|октябре|ноябре|декабре"
    private static let weekdays = "понедельник|вторник|среда|четверг|пятница|суббота|воскресенье"
    private static let phoneCityCodes: Set<Int> = {
        let individual = [
            4162, 416_332, 8512, 851_111, 4722, 4725, 391_379, 8442, 4732,
            4152, 4_154_451, 4_154_459, 4_154_455, 41_544_513, 8142, 8332, 8612,
            8622, 3525, 812, 8342, 8152, 3812, 4862, 3422, 342_633, 8112,
            9142, 8452, 3432, 3434, 3435, 4812, 8432, 8439, 3822,
            4872, 3412, 3511, 3512, 3022, 4112, 4852, 4855, 3852, 3854,
            8182, 818, 90, 3472, 4741, 4764, 4832, 4922, 8172, 8202, 8722,
            4932, 493, 3952, 3951, 3953, 411_533, 4842, 3842, 3843, 8212,
            4942, 391, 4712, 4742, 8362, 495, 499, 4966, 4964, 4967, 498,
            8312, 8313, 3832, 383_612, 3532, 8412, 4232, 423_370, 423_630, 8632,
            8642, 8482, 4242, 8672, 8652, 4752, 4822, 482_502, 4_826_300, 3452,
            8422, 4212, 3466, 3462, 8712, 8352, 800, 958, 999,
        ]
        let ranges = [
            39131 ... 39179, 39190 ... 39199, 901 ... 934, 936 ... 939,
            950 ... 953, 960 ... 969, 977 ... 989, 991 ... 997,
        ]
        return Set(individual).union(ranges.flatMap(Array.init))
    }()

    static let all: [Rule] = [
        Rule("ru/symbols/NN", order: 110, locales: ru) { text, _ in
            text.replacingOccurrences(
                of: "№№",
                with: "№"
            )
        },

        Rule("ru/number/comma", order: 150, locales: ru) { text, _ in
            RX.replace(
                #"(?im)(^|\s)(\d+)\.(\d+[\u00A0\u2009\u202F ]*?[%‰°×x])"#,
                in: text,
                with: "$1$2,$3"
            )
        },
        Rule("ru/number/ordinals", order: 150, locales: ru) { text, _ in
            let endings = [
                "ой": "й",
                "ый": "й",
                "ая": "я",
                "ое": "е",
                "ые": "е",
                "ым": "м",
                "ом": "м",
                "ых": "х",
                "ого": "го",
                "ому": "му",
                "ыми": "ми",
            ]
            return RX.replace(
                #"(\d[%‰]?)-(ый|ой|ая|ое|ые|ым|ом|ых|ого|ому|ыми)(?![A-Za-zА-Яа-яЁё])"#,
                in: text
            ) { match, source in
                source.substring(with: match.range(at: 1)) + "-" + endings[
                    source.substring(with: match.range(at: 2)),
                    default: ""
                ]
            }
        },

        Rule("ru/space/afterHellip", order: 210, locales: ru) { text, _ in
            RX.replace(
                #"(?i)([?!]\.\.)([а-яёa-z])"#,
                in: RX.replace(#"([а-яё])(\.{3}|…)([А-ЯЁ])"#, in: text, with: "$1$2 $3"),
                with: "$1 $2"
            )
        },
        Rule("ru/space/year", order: 210, locales: ru) { text, _ in
            RX.replace(
                #"(^| |\u00A0)(\d{3,4})(год(?:[ауе]|ом)?)([^A-Za-zА-Яа-яЁё]|$)"#,
                in: text,
                with: "$1$2 $3$4"
            )
        },

        Rule("ru/dash/main", order: 305, locales: ru) { text, _ in
            RX.replace(#"([ \u00A0])(--?|‒|–|—)([ \u00A0\n])"#, in: text, with: " —$3")
        },
        rangeRule(
            "ru/dash/centuries",
            #"(X|I|V)[ \u00A0]?(--?|‒|–|—)[ \u00A0]?(X|I|V)"#,
            "$1–$3"
        ),
        rangeRule(
            "ru/dash/daysMonth",
            "(^|\\s)([123]?\\d)(\(dash))([123]?\\d)[ \\u00A0](\(monthsGen))",
            "$1$2–$4 $5"
        ),
        Rule("ru/dash/de", order: 310, locales: ru, enabled: false) { text, _ in
            RX.replace(
                #"([a-яё]+) де(?=[,.?:!]|[\u00A0 ][^А-ЯЁ]|$)"#,
                in: text,
                with: "$1-де"
            )
        },
        rangeRule(
            "ru/dash/decade",
            #"(^|\s)(\d{3}|\d)0(--?|‒|–|—)(\d{3}|\d)0(-е[ \u00A0])(?=г\.?[ \u00A0]?г|год)"#,
            "$1$20–$40$5"
        ),
        Rule("ru/dash/directSpeech", order: 310, locales: ru) { text, _ in
            var value = RX.replace(
                #"([\"»‘“,])[ \u00A0]?(--?|‒|–|—)[ \u00A0]"#,
                in: text,
                with: "$1 — "
            )
            value = RX.replace(#"(?m)^(--?|‒|–|—)( |\u00A0)"#, in: value, with: "— ")
            return RX.replace(
                #"([.…?!])[ \u00A0](--?|‒|–|—)[ \u00A0]"#,
                in: value,
                with: "$1 — "
            )
        },
        wordDashRule(
            "ru/dash/izpod",
            #"(^| |\n)(И|и)з под(?=[\u00A0 ,.?:!]|$)"#,
            "$1$2з-под"
        ),
        wordDashRule(
            "ru/dash/izza",
            #"(^| |\n)(И|и)з за(?=[\u00A0 ,.?:!]|$)"#,
            "$1$2з-за"
        ),
        wordDashRule("ru/dash/ka", #"([a-яё]) ка(сь)?(?=[\u00A0 ,.?:!]|$)"#, "$1-ка$2"),
        wordDashRule(
            "ru/dash/koe",
            #"(^| |\n)([Кк]о[ей])\s([а-яё]{3,})(?=[\u00A0 ,.?:!]|$)"#,
            "$1$2-$3"
        ),
        rangeRule(
            "ru/dash/month",
            "(\(months)) ?(\(dash)) ?(\(months))",
            "$1–$3",
            options: [.caseInsensitive],
            secondPattern: "(\(monthsPre)) ?(\(dash)) ?(\(monthsPre))"
        ),
        wordDashRule(
            "ru/dash/surname",
            #"([А-ЯЁ][а-яё]+)\s-([а-яё]{1,3})(?![^а-яё]|$)"#,
            "$1 —$2"
        ),
        wordDashRule(
            "ru/dash/taki",
            #"(верно|довольно|опять|прямо|так|вс[её]|действительно|неужели)\s(таки)(?=[\u00A0 ,.?:!]|$)"#,
            "$1-$2"
        ),
        rangeRule(
            "ru/dash/time",
            #"(^| |\n)(\d?\d:[0-5]\d)(--?|‒|–|—)(\d?\d:[0-5]\d)(?=[\u00A0 ,.?:!]|$)"#,
            "$1$2–$4"
        ),
        Rule("ru/dash/to", order: 310, locales: ru) { text, _ in
            let words = "[Оо]ткуда|[Кк]уда|[Гг]де|[Кк]огда|[Зз]ачем|[Пп]очему|[Кк]ак|[Кк]ако[ейм]|[Кк]акая|[Кк]аки[емх]|[Кк]акими|[Кк]акую|[Чч]то|[Чч]его|[Чч]е[йм]|[Чч]ьим?|[Кк]то|[Кк]ого|[Кк]ому|[Кк]ем"
            return RX.replace(
                "(^|[^А-ЯЁа-яё\\w])(\(words))( | -|- )(то|либо|нибудь)(?=[\\u00A0 ,.?:!]|$)",
                in: text
            ) { match, source in
                let word = source
                    .substring(with: match.range(at: 2)); let separator = source
                    .substring(with: match.range(at: 3)); let suffix = source
                    .substring(with: match.range(at: 4))
                if word == "как" || word == "Как", separator == " ",
                   suffix == "то" { return source.substring(with: match.range) }
                return source.substring(with: match.range(at: 1)) + word + "-" + suffix
            }
        },
        wordDashRule(
            "ru/dash/kakto",
            #"(^|[^А-ЯЁа-яё\w])([Кк]ак) то(?=[\u00A0 ,.?:!]|$)"#,
            "$1$2-то"
        ),
        rangeRule(
            "ru/dash/weekday",
            "(\(weekdays)) ?(\(dash)) ?(\(weekdays))",
            "$1–$3",
            options: [.caseInsensitive]
        ),
        Rule("ru/dash/years", order: 310, locales: ru) { text, _ in
            RX.replace(
                "(\\D|^)(\\d{4})[ \\u00A0]?(\(dash))[ \\u00A0]?(\\d{4})(?=[ \\u00A0]?г)",
                in: text
            ) { match, source in
                let first = source.substring(with: match.range(at: 2)); let last = source
                    .substring(with: match.range(at: 4))
                return Int(first)! < Int(last)! ? source
                    .substring(with: match.range(at: 1)) + first + "–" + last : source
                    .substring(with: match.range)
            }
        },

        Rule("ru/punctuation/ano", order: 410, locales: ru) { text, _ in
            let pattern = #"(?:\b[Нн][Уу]\s+а|([^«„\[(!?,:;\-‒–—\s])(\s+(?:а|но)))(?= |\u00A0|\n)"#
            return RX.replace(pattern, in: text) { match, source in
                let before = match.range(at: 1)
                guard before.location != NSNotFound else {
                    return source.substring(with: match.range)
                }
                return source.substring(with: before) + "," + source
                    .substring(with: match.range(at: 2))
            }
        },
        Rule(
            "ru/punctuation/exclamation",
            order: 410,
            locales: ru,
            finalOnly: true
        ) { text, _ in
            RX.replace(
                #"(?m)(^|[^!])!{4}($|[^!])"#,
                in: RX.replace(#"(?m)(^|[^!])!{2}($|[^!])"#, in: text, with: "$1!$2"),
                with: "$1!!!$2"
            )
        },
        punctuationRule(
            "ru/punctuation/hellipQuestion",
            #"(^|[^.])(\.{3}|…),"#,
            "$1…",
            secondPattern: #"(!|\?)(\.{3}|…)(?=[^.]|$)"#,
            secondTemplate: "$1.."
        ),
        punctuationRule(
            "ru/punctuation/exclamationQuestion",
            #"(^|[^!])!\?([^?]|$)"#,
            "$1?!$2",
            order: 415
        ),

        nbspRule("ru/nbsp/abbr") { text in
            func pass(_ value: String) -> String {
                RX.replace(
                    #"(^|\s)([а-яё]{1,3})\. ?([а-яё]{1,3})\."#,
                    in: value
                ) { match, source in
                    let a = source.substring(with: match.range(at: 2)); let b = source
                        .substring(with: match.range(at: 3))
                    if (a == "дд" && b == "мм") || [
                        "рф",
                        "ру",
                        "рус",
                        "орг",
                        "укр",
                        "бг",
                        "срб",
                    ].contains(b) { return source.substring(with: match.range) }
                    return source.substring(with: match.range(at: 1)) + a + ". " + b + "."
                }
            }
            return pass(pass(text))
        },
        nbspRule("ru/nbsp/addr") { text in
            var value = RX.replace(
                #"(?i)(\s|^)(дом|д\.|кв\.|под\.|п-д) *(\d+)"#,
                in: text,
                with: "$1$2 $3"
            )
            value = RX.replace(
                #"(?i)(\s|^)(мкр-н|мк-н|мкр\.|мкрн)\s"#,
                in: value,
                with: "$1$2 "
            )
            value = RX.replace(#"(?i)(\s|^)(эт\.) *(-?\d+)"#, in: value, with: "$1$2 $3")
            value = RX.replace(
                #"(?i)(\s|^)(\d+) +этаж([^а-яё]|$)"#,
                in: value,
                with: "$1$2 этаж$3"
            )
            value = RX.replace(
                #"(?i)(\s|^)литер\s([А-Я]|$)"#,
                in: value,
                with: "$1литер $2"
            )
            value = RX.replace(
                #"(?i)(\s|^)(\#(addressPattern))\. *([а-яёa-z\d]+)"#,
                in: value,
                with: "$1$2. $3"
            )
            return RX.replace(
                #"(?im)(\D[ \u00A0]|^)г\. ?([А-ЯЁ])"#,
                in: value,
                with: "$1г. $2"
            )
        },
        nbspRule("ru/nbsp/afterNumberSign") { RX.replace(
            #"№[ \u00A0\u2009]?(\d|п/п)"#,
            in: $0,
            with: "№ $1"
        ) },
        nbspRule("ru/nbsp/centuries") { text in
            var value = RX.replace(
                #"(?m)(^|\s)([VIX]+)[ \u00A0]?в\.?(?=[,;:?!\"‘“»]|$)"#,
                in: text,
                with: "$1$2 в."
            )
            value = RX.replace(
                "(?m)(^|\\s)([VIX]+)(\(dash))([VIX]+)[ \\u00A0]?в\\.?([ \\u00A0]?в\\.?)?(?=[,;:?!\\\"‘“»]|$)",
                in: value,
                with: "$1$2$3$4 вв."
            )
            return value
        },
        nbspRule("ru/nbsp/dayMonth") { RX.replace(
            #"(?i)(\d{1,2}) (янв|фев|мар|апр|ма[ейя]|июн|июл|авг|сен|окт|ноя|дек)"#,
            in: $0,
            with: "$1 $2"
        ) },
        nbspRule("ru/nbsp/initials") { RX.replace(
            #"(?m)(^|[(\u00A0\u202F «„‚\"])([А-ЯЁ])\.[\u00A0\u202F ]?([А-ЯЁ])\.[\u00A0\u202F ]?([А-ЯЁ][а-яё]+)"#,
            in: $0,
            with: "$1$2. $3. $4"
        ) },
        nbspRule("ru/nbsp/mln") { RX.replace(
            #"(?i)(\d) ?(тыс|млн|млрд|трлн)(\.|\s|$)"#,
            in: $0,
            with: "$1 $2$3"
        ) },
        nbspRule("ru/nbsp/ooo") { RX.replace(
            #"(^|[^a-яёA-ЯЁ])(ООО|ОАО|ЗАО|НИИ|ПБОЮЛ) "#,
            in: $0,
            with: "$1$2 "
        ) },
        nbspRule("ru/nbsp/page") { RX.replace(
            #"(?im)(^|[)\s])(стр|гл|рис|илл?|ст|п|c)\. *(\d+)([\s.,?!;:]|$)"#,
            in: $0,
            with: "$1$2. $3$4"
        ) },
        nbspRule("ru/nbsp/ps") { RX.replace(
            #"(?im)(^|\s)[pз]\.[ \u00A0]?([pз]\.[ \u00A0]?)?[sы]\.:? "#,
            in: $0
        ) { match, source in source
            .substring(with: match.range(at: 1)) +
            (match.range(at: 2).location == NSNotFound ? "P. S. " : "P. P. S. ")
        } },
        nbspRule("ru/nbsp/rubleKopek") { RX.replace(
            #"(\d) ?(?=(руб|коп)\.)"#,
            in: $0,
            with: "$1 "
        ) },
        nbspRule("ru/nbsp/see") { RX.replace(
            #"(?i)(^|\s|\()(см|им)\.[ \u00A0]?([а-яё0-9a-z]+)([\s.,?!]|$)"#,
            in: $0,
            with: "$1$2. $3$4"
        ) },
        nbspRule("ru/nbsp/year") { RX.replace(
            #"(^|\D)(\d{4}) ?г([ ,;.\n]|$)"#,
            in: $0,
            with: "$1$2 г$3"
        ) },
        nbspRule("ru/nbsp/beforeParticle", order: 515) { text in
            var value = RX.replace(
                #"([А-ЯЁа-яё]) (ли|ль|же|ж|бы|б)(?=[,;:?!\"‘“»])"#,
                in: text,
                with: "$1 $2"
            )
            value = RX.replace(
                #"([А-ЯЁа-яё])[ \u00A0](ли|ль|же|ж|бы|б)[ \u00A0]"#,
                in: value,
                with: "$1 $2 "
            )
            return value
        },
        nbspRule("ru/nbsp/m", order: 515) { RX.replace(
            #"(?m)(^|[\s,.\(])(\d+)[ \u00A0]?(мм?|см|км|дм|гм|mm?|km|cm|dm)([23²³])?([\s\).!?,;]|$)"#,
            in: $0
        ) { match, source in
            let power = match.range(at: 4).location == NSNotFound ? "" : [
                "2": "²",
                "3": "³",
            ][
                source.substring(with: match.range(at: 4)),
                default: source.substring(with: match.range(at: 4))
            ]
            return source.substring(with: match.range(at: 1)) + source
                .substring(with: match.range(at: 2)) + " " + source
                .substring(with: match.range(at: 3)) + power + source
                .substring(with: match.range(at: 5)).replacingOccurrences(
                    of: " ",
                    with: " "
                )
        } },
        nbspRule("ru/nbsp/years", order: 515) { RX.replace(
            "(?m)(^|\\D)(\\d{4})(\(dash))(\\d{4})[ \\u00A0]?г\\.?([ \\u00A0]?г\\.)?(?=[,;:?!\\\"‘“»\\s]|$)",
            in: $0,
            with: "$1$2$3$4 гг."
        ) },

        Rule("ru/money/currency", order: 710, locales: ru, enabled: false) { text, _ in
            var value = RX.replace(
                #"(?m)(^|\D{2})([$€¥Ұ£₤₽]) ?([+-]?\d+(?:[.,]\d+)?(?:[ \u00A0\u2009\u202F]\d{3})*)([ \u00A0\u2009\u202F]?(тыс\.|млн|млрд|трлн))?"#,
                in: text
            ) { match, source in
                let suffix = match.range(at: 5).location == NSNotFound ? "" : " " + source
                    .substring(with: match.range(at: 5))
                return source.substring(with: match.range(at: 1)) + source
                    .substring(with: match.range(at: 3)) + suffix + " " + source
                    .substring(with: match.range(at: 2))
            }
            value = RX.replace(
                #"(?m)(^|\D)([+-]?\d+(?:[.,]\d+)?) ?([$€¥Ұ£₤₽])"#,
                in: value,
                with: "$1$2 $3"
            )
            return value
        },
        Rule("ru/money/ruble", order: 710, locales: ru, enabled: false) { text, _ in
            let pattern = #"(\d+)( |\u00A0)?(р|руб)\."#
            var value = RX.replace("^\(pattern)$", in: text, with: "$1 ₽")
            value = RX.replace("\(pattern)(?=[!?,:;])", in: value, with: "$1 ₽")
            return RX.replace("\(pattern)(?=\\s+[А-ЯЁ])", in: value, with: "$1 ₽.")
        },

        Rule("ru/date/fromISO", order: 810, locales: ru) { text, _ in
            // Consume dotted dates whole to avoid matching their year in a range.
            let dotted = #"[0-9]{2}\.[0-9]{2}\.[0-9]{4}"#
            let iso = #"([0-9]{4})[-./]([0-9]{2})[-./]([0-9]{2})"#
            let us = #"([0-9]{2})[-/]([0-9]{2})[-/]([0-9]{4})"#
            let pattern = #"(?<!\d)(?:\#(dotted)|\#(iso)|\#(us))(?!\d)"#
            return RX.replace(pattern, in: text) { match, source in
                let original = source.substring(with: match.range)
                let yearFirst = match.range(at: 1).location != NSNotFound
                guard yearFirst || match.range(at: 4).location != NSNotFound
                else { return original }
                let year = source.substring(with: match.range(at: yearFirst ? 1 : 6))
                let month = source.substring(with: match.range(at: yearFirst ? 2 : 4))
                let day = source.substring(with: match.range(at: yearFirst ? 3 : 5))
                guard let yearNumber = Int(year), let monthNumber = Int(month),
                      let dayNumber = Int(day),
                      (1 ... 12).contains(monthNumber),
                      dayNumber > 0 else { return original }
                let leapYear = yearNumber.isMultiple(of: 4)
                    && (!yearNumber.isMultiple(of: 100) || yearNumber.isMultiple(of: 400))
                let monthLengths = [
                    31,
                    leapYear ? 29 : 28,
                    31,
                    30,
                    31,
                    30,
                    31,
                    31,
                    30,
                    31,
                    30,
                    31,
                ]
                return dayNumber <= monthLengths[monthNumber - 1] ?
                    "\(day).\(month).\(year)" : original
            }
        },
        Rule("ru/date/weekday", order: 810, locales: ru) { text, _ in
            RX.replace(
                "(\\d)( |\\u00A0)(\(monthsGen)),( |\\u00A0)(\(weekdays))",
                in: text,
                options: [.caseInsensitive]
            ) { match, source in
                source.substring(with: match.range(at: 1)) + source
                    .substring(with: match.range(at: 2)) + source
                    .substring(with: match.range(at: 3)).lowercased() + "," + source
                    .substring(with: match.range(at: 4)) + source
                    .substring(with: match.range(at: 5)).lowercased()
            }
        },

        Rule("ru/other/accent", order: 910, locales: ru, enabled: false) { text, _ in
            RX
                .replace(
                    #"([а-яё])([АЕЁИОУЫЭЮЯ])([^А-ЯЁ\w]|$)"#,
                    in: text
                ) { match, source in source
                    .substring(with: match.range(at: 1)) + source
                    .substring(with: match.range(at: 2)).lowercased() + "́" + source
                    .substring(with: match.range(at: 3))
                }
        },
        Rule(
            "ru/other/phone-number",
            order: 910,
            locales: ru,
            finalOnly: true
        ) { text, _ in
            formatPhones(text)
        },

        Rule("ru/typo/switchingKeyboardLayout", order: 1110, locales: ru) { text, _ in
            let replacements: [Character: Character] = [
                "A": "А",
                "a": "а",
                "B": "В",
                "E": "Е",
                "e": "е",
                "K": "К",
                "M": "М",
                "H": "Н",
                "O": "О",
                "o": "о",
                "P": "Р",
                "p": "р",
                "C": "С",
                "c": "с",
                "T": "Т",
                "y": "у",
                "X": "Х",
                "x": "х",
            ]
            return RX
                .replace(
                    #"[AaBEeKMHOoPpCcTyXx]{1,3}(?=[А-ЯЁа-яё]+)"#,
                    in: text
                ) { match, source in
                    String(source.substring(with: match.range)
                        .map { replacements[$0] ?? $0 })
                }
        },
    ]

    private static func wordDashRule(
        _ id: RuleID,
        _ pattern: String,
        _ template: String
    ) -> Rule {
        Rule(id, order: 310, locales: ru) { text, _ in RX.replace(
            pattern,
            in: text,
            with: template
        ) }
    }

    private static func rangeRule(
        _ id: RuleID,
        _ pattern: String,
        _ template: String,
        options: NSRegularExpression.Options = [],
        secondPattern: String? = nil
    ) -> Rule {
        Rule(id, order: 310, locales: ru) { text, _ in
            let value = RX.replace(pattern, in: text, options: options, with: template)
            return secondPattern.map { RX.replace(
                $0,
                in: value,
                options: options,
                with: template
            ) } ?? value
        }
    }

    private static func punctuationRule(
        _ id: RuleID,
        _ pattern: String,
        _ template: String,
        secondPattern: String? = nil,
        secondTemplate: String = "",
        order: Int = 410
    ) -> Rule {
        Rule(id, order: order, locales: ru) { text, _ in
            let value = RX.replace(pattern, in: text, with: template)
            return secondPattern
                .map { RX.replace($0, in: value, with: secondTemplate) } ?? value
        }
    }

    private static func nbspRule(
        _ id: RuleID,
        order: Int = 510,
        transform: @escaping @Sendable (String) -> String
    ) -> Rule {
        Rule(id, order: order, locales: ru) { text, _ in transform(text) }
    }

    private static func formatPhones(_ text: String) -> String {
        var value = RX.replace(
            #"(^|,| )(\+7[\d\(\) \u00A0-]{10,18})(?=,|;|$)"#,
            in: text,
            options: [.anchorsMatchLines]
        ) { match, source in
            let number = clearPhone(source.substring(with: match.range(at: 2)))
            guard number.count == 12 else { return source.substring(with: match.range) }
            return source.substring(with: match.range(at: 1)) + formatPhone(number)
        }
        value = RX.replace(
            #"(?i)(^|[^а-яё])([☎☏✆📠📞📱]|т\.|тел\.|ф\.|моб\.|факс|сотовый|мобильный|телефон)(:?\s*?)([+\d(][\d \u00A0\-()]{3,}\d)"#,
            in: value
        ) { match, source in
            let number = clearPhone(source.substring(with: match.range(at: 4)))
            guard number.filter(\.isNumber).count >= 5
            else { return source.substring(with: match.range) }
            return source.substring(with: match.range(at: 1)) + source
                .substring(with: match.range(at: 2)) + source
                .substring(with: match.range(at: 3)) + formatPhone(number)
        }
        return value
    }

    private static func clearPhone(_ text: String) -> String {
        String(text.filter { $0 == "+" || $0.isNumber })
    }

    private static func formatPhone(_ source: String) -> String {
        var number = source
        guard number.count >= 8 else { return phoneBlocks(number) }

        var hasPlusWithCode = false
        var hasEight = false
        if number.count > 10 {
            if number.first == "+" {
                guard number.dropFirst().first == "7" else { return number }
                hasPlusWithCode = true
                number = String(number.dropFirst(2))
            } else if number.first == "8" {
                hasEight = true
                number = String(number.dropFirst())
            }
        }

        var cityCode = ""
        for length in stride(from: 8, through: 2, by: -1) {
            let prefix = String(number.prefix(length))
            if let value = Int(prefix), phoneCityCodes.contains(value) {
                cityCode = prefix
                number = String(number.dropFirst(prefix.count))
                break
            }
        }
        if cityCode.isEmpty {
            cityCode = String(number.prefix(5))
            number = String(number.dropFirst(cityCode.count))
        }

        let country = hasPlusWithCode ? "+7 " : ""
        let eight = hasEight ? "8 " : ""
        return country + eight + preparePhoneCode(cityCode) + " " + phoneBlocks(number)
    }

    private static func preparePhoneCode(_ code: String) -> String {
        let chunks: [String]
        switch code.count {
        case 4:
            chunks = [String(code.prefix(2)), String(code.dropFirst(2).prefix(2))]
        case 5:
            chunks = [String(code.prefix(3)), String(code.dropFirst(3).prefix(3))]
        case 6:
            chunks = stride(from: 0, to: 6, by: 2).map { offset in
                String(code.dropFirst(offset).prefix(2))
            }
        default:
            chunks = [code]
        }
        let formatted = chunks.joined(separator: "-")
        let numericCode = Int(code) ?? 0
        let withoutBrackets = (numericCode > 900 && numericCode <= 999) ||
            [495, 499, 800].contains(numericCode)
        return withoutBrackets ? formatted : "(\(formatted))"
    }

    private static func phoneBlocks(_ source: String) -> String {
        var number = source
        var prefix = ""
        if number.count % 2 == 1 {
            prefix = String(number.removeFirst())
            if source.count <= 5 {
                prefix += "-"
            }
        }
        var blocks: [String] = []
        while !number.isEmpty {
            blocks.append(String(number.prefix(2)))
            number = String(number.dropFirst(2))
        }
        return prefix + blocks.joined(separator: "-")
    }
}
