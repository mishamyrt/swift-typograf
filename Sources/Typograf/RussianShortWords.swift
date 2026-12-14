enum RussianShortWords {
    private static let words = Set(LocaleProfile[.russian].shortWords)

    /// The following word can start after either a space or its replacement.
    /// Keep the delimiter available so adjacent words need only one pass.
    static func process(_ text: String, length: Int) -> String? {
        let scalars = text.unicodeScalars
        var start: String.Index? = scalars.startIndex
        var copyFrom = scalars.startIndex
        var result = String.UnicodeScalarView()
        for index in scalars.indices {
            switch scalars[index] {
            case "А" ... "я", "ё", "Ё":
                continue
            case "\u{1C80}" ... "\u{1C8F}":
                // Let ICU handle historic Cyrillic case folding.
                return nil
            case " ":
                if let start, start < index {
                    let word = scalars[start ..< index]
                    if word.count <= length || words.contains(String(word).lowercased()) {
                        result.append(contentsOf: scalars[copyFrom ..< index])
                        result.append("\u{00A0}")
                        copyFrom = scalars.index(after: index)
                    }
                }
            case "\n", "\r", "\u{B}", "\u{C}", "\u{85}", "\u{2028}", "\u{2029}",
                 "\u{00A0}", "(", "\"", "«", "‹", "»", "›", "„", "“", "‟", "”":
                break
            default:
                start = nil
                continue
            }
            start = scalars.index(after: index)
        }
        guard copyFrom != scalars.startIndex else { return text }
        result.append(contentsOf: scalars[copyFrom...])
        return String(result)
    }
}
