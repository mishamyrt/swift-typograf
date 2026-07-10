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
            RX.replace(#"\d{5,}(?:[.,]\d+)?"#, in: text) { match, source in
                let value = source.substring(with: match.range)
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
            text.replacingOccurrences(of: "1/2", with: "½")
                .replacingOccurrences(of: "1/4", with: "¼")
                .replacingOccurrences(of: "3/4", with: "¾")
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

        Rule("common/other/repeatWord", order: 910, enabled: false) { text, _ in
            RX.replace(
                #"(?i)(^|[;:,.?! \u00A0\n])(\p{L}{2,})[ \u00A0]\2(?=[;:,.?! \u00A0\n]|$)"#,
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
            RX.replace(#"[\s\uFEFF\u00A0]+$"#, in: text, with: "")
        },
        Rule("common/space/delTrailingBlanks", order: 207) { text, _ in
            RX.replace(#"[ \t]+\n"#, in: text, with: "\n")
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
        Rule("common/space/afterComma", order: 210) { text, _ in
            RX.replace(#"(.),([^\"),:.?\s/\\»”’])"#, in: text) { match, source in
                let left = source.substring(with: match.range(at: 1))
                let right = source.substring(with: match.range(at: 2))
                return left.allSatisfy(\.isNumber) && right.allSatisfy(\.isNumber)
                    ? "\(left),\(right)" : "\(left), \(right)"
            }
        },
        Rule("common/space/afterQuestionMark", order: 210) { text, _ in
            RX.replace(#"\?([^).…!;?\s\[\]\"'«»„“”‘’])"#, in: text, with: "? $1")
        },
        Rule("common/space/afterExclamationMark", order: 210) { text, _ in
            RX.replace(#"!([^).…!;?\s\[\]\"'«»„“”‘’])"#, in: text, with: "! $1")
        },
        Rule("common/space/afterSemicolon", order: 210) { text, _ in
            RX.replace(#";([^).…!;?\s\[\]\"'«»„“”‘’])"#, in: text, with: "; $1")
        },
        Rule("common/space/beforeBracket", order: 210) { text, _ in
            RX.replace(
                #"([\p{L}.!?,;…)])\("#,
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

        Rule("common/punctuation/apostrophe", order: 410) { text, _ in
            RX.replace(#"(?<=\p{L})'(?=\p{L})"#, in: text, with: "’")
        },
        Rule("common/punctuation/delDoublePunctuation", order: 410) { text, _ in
            var value = RX.replace(#"(^|[^,]),,(?!,)"#, in: text, with: "$1,")
            value = RX.replace(#"(^|[^:])::(?!:)"#, in: value, with: "$1:")
            value = RX.replace(#"(^|[^!?.])\.\.(?!\.)"#, in: value, with: "$1.")
            value = RX.replace(#"(^|[^;]);;(?!;)"#, in: value, with: "$1;")
            return RX.replace(#"(^|[^?])\?\?(?!\?)"#, in: value, with: "$1?")
        },
        Rule("common/punctuation/hellip", order: 410) { text, _ in
            RX.replace(#"\.{3,}"#, in: text, with: "…")
        },
        Rule("common/punctuation/quote", order: 410) { text, context in
            quote(text, locale: context.locale)
        },

        Rule("common/nbsp/afterNumber", order: 510, enabled: false) { text, _ in
            RX.replace(
                #"(^|\s)(\d{1,5}) (\p{L}+)"#,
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
            let pattern = "(?im)(^|[ \\u00A0(\\\"'«»„“”‘’])(\\p{L}{1,\(length)}) "
            let once = RX.replace(pattern, in: text, with: "$1$2 ")
            return RX.replace(pattern, in: once, with: "$1$2 ")
        },
        Rule("common/nbsp/afterShortWordByList", order: 514) { text, context in
            let words = context
                .locale == .russian ? "а|в|во|и|к|ко|на|не|о|об|по|с|со|у" : "a|an|and|at|by|in|of|on|or|the|to"
            let pattern = "(?im)(^|[ \\u00A0(\\\"'«»„“”‘’])((?:\(words))) "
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
        ) { text, _ in
            RX.replace(
                #"(\p{L}) (?=\d{1,2}[-+−%'\"»”’]?([.!?…]( [\p{Lu}]|$)|$))"#,
                in: text,
                options: [.anchorsMatchLines],
                with: "$1 "
            )
        },
        Rule("common/nbsp/beforeShortLastWord", order: 516) { text, context in
            let length = context.configuration.lastWordLength
            guard length > 0 else { return text }
            return RX.replace(
                "([\\p{L}\\d]) ([\\p{L}]{1,\(length)}[.!?…])( [\\p{Lu}]|$)",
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

    private static func quote(_ source: String, locale: TypografLocale) -> String {
        let outer: (String, String) = locale == .englishUS ? ("“", "”") : locale ==
            .englishGB ? (
                "‘",
                "’"
            ) : ("«", "»")
        let inner: (String, String) = locale == .englishUS ? ("‘", "’") : locale ==
            .englishGB ? (
                "“",
                "”"
            ) : ("„", "“")
        var result = ""
        var depth = 0
        let characters = Array(source)
        for index in characters.indices {
            guard characters[index] == "\""
            else { result.append(characters[index]); continue }
            let previous = index > 0 ? characters[index - 1] : nil
            let next = index + 1 < characters.count ? characters[index + 1] : nil
            let openingBoundary = previous == nil || previous!.isWhitespace || "([{—–-«„“‘"
                .contains(previous!)
            let hasContent = next != nil && !next!.isWhitespace
            if openingBoundary, hasContent {
                result += depth == 0 ? outer.0 : inner.0
                depth += 1
            } else if depth > 0 {
                depth -= 1
                result += depth == 0 ? outer.1 : inner.1
            } else {
                result.append(characters[index])
            }
        }
        return result
    }
}
