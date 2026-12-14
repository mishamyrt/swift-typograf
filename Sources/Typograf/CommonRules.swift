import Foundation

enum CommonRules {
    static let all: [Rule] = [
        Rule("common/symbols/arrow", order: 110) { text, _ in
            RX.replace(
                #"(^|[^-])->(?!>)"#,
                in: RX.replace(#"(^|[^<])<-(?!--)"#, in: text, with: "$1←"),
                with: "$1→"
            )
        },
        Rule("common/symbols/cf", order: 110) { text, _ in
            RX.replace(
                #"(^|[\s(\[+≈±−—–\-])(\d+(?:[.,]\d+)?)[ \u00A0\u2009]?(C|F)([\W\s.,:!?\")\]]|$)"#,
                in: text,
                options: [.caseInsensitive, .anchorsMatchLines],
                with: "$1$2 °$3$4"
            )
        },
        Rule("common/symbols/copy", order: 110) { text, _ in
            var value = RX.replace(#"\([cCсС]\)"#, in: text, with: "©")
            value = RX.replace(#"\([rR]\)"#, in: value, with: "®")
            return RX.replace(#"(?i)\(tm\)"#, in: value, with: "™")
        },

        Rule("common/number/digitGrouping", order: 460, enabled: false) { text, _ in
            RX.replace(#"#[0-9a-fA-F]+|\d{5,}(?:[.,]\d+)?"#, in: text) { match, source in
                let value = source.substring(with: match.range)
                guard !value.hasPrefix("#") else { return value }
                let separator = value.firstIndex { $0 == "." || $0 == "," }
                let integer = separator.map { String(value[..<$0]) } ?? value
                let fraction = separator.map { String(value[$0...]) } ?? ""
                let reversed = String(integer.reversed())
                let groups = stride(from: 0, to: reversed.count, by: 3)
                    .map { offset -> String in
                        let start = reversed.index(reversed.startIndex, offsetBy: offset)
                        let end = reversed.index(
                            start,
                            offsetBy: min(
                                3,
                                reversed.distance(from: start, to: reversed.endIndex)
                            )
                        )
                        return String(reversed[start ..< end].reversed())
                    }
                return groups.reversed().joined(separator: " ") + fraction
            }
        },
        Rule("common/number/fraction", order: 150) { text, _ in
            var value = RX.replace(#"(?<!\d)1/2(?!\d)"#, in: text, with: "½")
            value = RX.replace(#"(?<!\d)1/4(?!\d)"#, in: value, with: "¼")
            return RX.replace(#"(?<!\d)3/4(?!\d)"#, in: value, with: "¾")
        },
        Rule("common/number/mathSigns", order: 150) { text, _ in
            var value = text
            for (from, to) in [
                ("!=", "≠"),
                ("<=", "≤"),
                (">=", "≥"),
                ("~=", "≈"),
                ("+-", "±"),
            ] {
                value = value.replacingOccurrences(of: from, with: to)
            }
            return value
        },
        Rule("common/number/times", order: 150) { text, _ in
            RX.replace(
                #"(\d) ?[xх] ?(?=\d)"#,
                in: text,
                options: [.caseInsensitive],
                with: "$1×"
            )
        },

        Rule("common/other/repeatWord", order: 910, enabled: false) { text, context in
            let characters = context.characterPattern
            return RX.replace(
                "(?i)(^|[;:,.?! \\u00A0\\n«‹»›„“‟”\"])([\(characters)]{2,})[ \\u00A0]\\2(?=[;:,.?! \\u00A0\\n«‹»›„“‟”\"]|$)",
                in: text,
                with: "$1$2"
            )
        },

        Rule("common/space/replaceTab", order: 205) { text, _ in
            text.replacingOccurrences(of: "\t", with: "    ")
        },
        Rule("common/space/trimLeft", order: 206) { text, _ in
            RX.replace(#"^[\s\uFEFF\u00A0]+"#, in: text, with: "")
        },
        Rule("common/space/trimRight", order: 207, finalOnly: true) { text, _ in
            RX.replace(#"(?<![\s\uFEFF\u00A0])[\s\uFEFF\u00A0]+$"#, in: text, with: "")
        },
        Rule("common/space/delTrailingBlanks", order: 207) { text, _ in
            RX.replace(#"(?<![ \t])[ \t]+\n"#, in: text, with: "\n")
        },
        Rule("common/space/delRepeatN", order: 209) { text, _ in
            RX.replace(#"\n{3,}"#, in: text, with: "\n\n")
        },
        Rule("common/space/delRepeatSpace", order: 209) { text, _ in
            RX.replace(#"([^\n \t])[ \t]{2,}(?![\n \t])"#, in: text, with: "$1 ")
        },
        Rule("common/space/afterColon", order: 210) { text, _ in
            RX.replace(#"(\D):([^\"),:.?\s/\\])"#, in: text, with: "$1: $2")
        },
        Rule("common/space/afterComma", order: 210) { text, context in
            let closingQuotes = String(context.profile.closingQuotes)
            return RX
                .replace(
                    "(.),([^\"),:.?\\s/\\\\\(closingQuotes)])",
                    in: text
                ) { match, source in
                    let left = source.substring(with: match.range(at: 1))
                    let right = source.substring(with: match.range(at: 2))
                    return left.allSatisfy(\.isNumber) && right.allSatisfy(\.isNumber)
                        ? "\(left),\(right)" : "\(left), \(right)"
                }
        },
        Rule("common/space/afterQuestionMark", order: 210) { text, _ in
            RX.replace(#"\?([^).…!;?\s\[\]\"'«‹»›„“‟”‘’])"#, in: text, with: "? $1")
        },
        Rule("common/space/afterExclamationMark", order: 210) { text, _ in
            RX.replace(#"!([^).…!;?\s\[\]\"'«‹»›„“‟”‘’])"#, in: text, with: "! $1")
        },
        Rule("common/space/afterSemicolon", order: 210) { text, _ in
            RX.replace(#";([^).…!;?\s\[\]\"'«‹»›„“‟”‘’])"#, in: text, with: "; $1")
        },
        Rule("common/space/beforeBracket", order: 210) { text, context in
            RX.replace(
                "([\(context.characterPattern).!?,;…)])\\(",
                in: text,
                options: [.caseInsensitive],
                with: "$1 ("
            )
        },
        Rule("common/space/bracket", order: 210) { text, _ in
            RX.replace(#" +\)"#, in: RX.replace(#"\( +"#, in: text, with: "("), with: ")")
        },
        Rule("common/space/delBeforeDot", order: 210) { text, _ in
            RX.replace(#"(^|[^!?:;,.…]) (\.|\.\.\.)(\s|$)"#, in: text, with: "$1$2$3")
        },
        Rule("common/space/delBeforePercent", order: 210) { text, _ in
            RX.replace(#"(\d)[ \u00A0](%|‰|‱)"#, in: text, with: "$1$2")
        },
        Rule("common/space/delBeforePunctuation", order: 210) { text, _ in
            RX.replace(#"(^|[^!?:;,.…]) ([!?:;,])(?!\))"#, in: text, with: "$1$2")
        },
        Rule("common/space/delBetweenExclamationMarks", order: 210) { text, _ in
            RX.replace(#"([!?]) (?=[!?])"#, in: text, with: "$1")
        },
        Rule("common/space/delLeadingBlanks", order: 210, enabled: false) { text, _ in
            RX.replace(#"^[ \t]+"#, in: text, options: [.anchorsMatchLines], with: "")
        },
        Rule(
            "common/space/insertFinalNewline",
            order: 210,
            phase: .postflight,
            enabled: false,
            finalOnly: true
        ) { text, _ in
            text.hasSuffix("\n") ? text : text + "\n"
        },
        Rule("common/space/squareBracket", order: 210) { text, _ in
            RX.replace(#" +\]"#, in: RX.replace(#"\[ +"#, in: text, with: "["), with: "]")
        },

        Rule("common/punctuation/apostrophe", order: 410) { text, context in
            let characters = context.characterPattern
            return RX.replace(
                "([\(characters)])'(?=[\(characters)])",
                in: text,
                options: [.caseInsensitive],
                with: "$1’"
            )
        },
        Rule("common/punctuation/delDoublePunctuation", order: 410) { text, _ in
            var value = RX.replace(#"(^|[^,]),,(?!,)"#, in: text, with: "$1,")
            value = RX.replace(#"(^|[^:])::(?!:)"#, in: value, with: "$1:")
            value = RX.replace(#"(^|[^!?.])\.\.(?!\.)"#, in: value, with: "$1.")
            value = RX.replace(#"(^|[^;]);;(?!;)"#, in: value, with: "$1;")
            return RX.replace(#"(^|[^?])\?\?(?!\?)"#, in: value, with: "$1?")
        },
        Rule("common/punctuation/hellip", order: 410) { text, context in
            if context.locale == .russian {
                return RX.replace(#"(^|[^.])\.{3,4}(?=[^.]|$)"#, in: text, with: "$1…")
            }
            return RX.replace(
                #"(^|[^.])\.{3}(\.?)(?=[^.]|$)"#,
                in: text,
                with: "$1…$2"
            )
        },
        Rule("common/punctuation/quote", order: 410) { text, context in
            QuoteProcessor.process(text, profile: context.profile)
        },

        Rule("common/nbsp/afterNumber", order: 510, enabled: false) { text, context in
            RX.replace(
                "(^|\\s)(\\d{1,5}) ([\(context.characterPattern)]+)",
                in: text,
                options: [.caseInsensitive],
                with: "$1$2 $3"
            )
        },
        Rule("common/nbsp/afterParagraphMark", order: 511) { text, _ in
            RX.replace(#"¶ ?(?=\d)"#, in: text, with: "¶ ")
        },
        Rule("common/nbsp/afterSectionMark", order: 512) { text, context in
            RX.replace(
                #"§[ \u00A0\u2009]?(?=\d|I|V|X)"#,
                in: text,
                with: context.locale == .russian ? "§ " : "§ "
            )
        },
        Rule("common/nbsp/afterShortWord", order: 513) { text, context in
            let length = context.configuration.shortWordLength
            guard length > 0 else { return text }
            let pattern = "(?im)(^|[ \\u00A0(\\\"«‹»›„“‟”])([\(context.characterPattern)]{1,\(length)}) "
            let once = RX.replace(pattern, in: text, with: "$1$2 ")
            return RX.replace(pattern, in: once, with: "$1$2 ")
        },
        Rule("common/nbsp/afterShortWordByList", order: 514) { text, context in
            let words = context.profile.shortWords
            guard !words.isEmpty else { return text }
            let alternatives = words.map(NSRegularExpression.escapedPattern)
                .joined(separator: "|")
            let pattern = "(?im)(^|[ \\u00A0(\\\"«‹»›„“‟”])((?:\(alternatives))) "
            let once = RX.replace(
                pattern,
                in: text,
                options: [.caseInsensitive],
                with: "$1$2 "
            )
            return RX.replace(
                pattern,
                in: once,
                options: [.caseInsensitive],
                with: "$1$2 "
            )
        },
        Rule(
            "common/nbsp/beforeShortLastNumber",
            order: 515,
            finalOnly: true
        ) { text, context in
            let characters = context.characterPattern
            let uppercase = characters.uppercased()
            let closingQuotes = String(context.profile.closingQuotes)
            return RX.replace(
                "([\(characters)\(uppercase)]) (?=\\d{1,2}[-+−%'\"\(closingQuotes))]?([.!?…]( [\(uppercase)]|$)|$))",
                in: text,
                options: [.anchorsMatchLines],
                with: "$1 "
            )
        },
        Rule("common/nbsp/beforeShortLastWord", order: 516) { text, context in
            let length = context.configuration.lastWordLength
            guard length > 0 else { return text }
            let characters = context.characterPattern
            let uppercase = characters.uppercased()
            return RX.replace(
                "([\(characters)\\d]) ([\(characters)\(uppercase)]{1,\(length)}[.!?…])( [\(uppercase)]|$)",
                in: text,
                with: "$1 $2$3"
            )
        },
        Rule("common/nbsp/dpi", order: 517) { text, _ in
            RX.replace(
                #"(\d) ?(lpi|dpi)(?!\w)"#,
                in: text,
                options: [.caseInsensitive],
                with: "$1 $2"
            )
        },
        Rule(
            "common/nbsp/replaceNbsp",
            order: 510,
            phase: .preflight,
            enabled: false,
            finalOnly: true
        ) { text, _ in
            text.replacingOccurrences(of: " ", with: " ")
        },
    ]
}
