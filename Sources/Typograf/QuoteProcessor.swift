import Foundation

enum QuoteProcessor {
    private enum Role {
        case opening
        case closing
        case inch
    }

    private static let beforeOpening = Set(" \n\t\u{00A0}\u{202F}[(")
    private static let afterClosing = Set(" \n\t\u{00A0}\u{202F}!?.:;#*,…)\\]")
    private static let removableSpaces: Set<Character> = [" ", "\u{202F}", "\u{00A0}"]

    static func process(_ source: String, profile: LocaleProfile) -> String {
        guard !profile.openingQuotes.isEmpty, !profile.closingQuotes.isEmpty else {
            return source
        }
        let candidates = LocaleProfile.quoteCandidates.union(profile.openingQuotes)
            .union(profile.closingQuotes)
        guard source.contains(where: candidates.contains) else {
            return source
        }

        var characters = Array(source)
        if profile.usesNarrowQuoteSpaces {
            characters = removeQuoteSpaces(from: characters, profile: profile)
        }

        var roles = [Role?](repeating: nil, count: characters.count)
        var openingCount = 0
        var closingCount = 0
        var index = 0
        while index < characters.count {
            guard candidates.contains(characters[index]) else {
                index += 1
                continue
            }

            let start = index
            while index < characters.count,
                  candidates.contains(characters[index])
            {
                index += 1
            }
            let end = index
            let previous = start > 0 ? characters[start - 1] : nil
            let next = end < characters.count ? characters[end] : nil
            let opens = (previous == nil || beforeOpening.contains(previous!))
                && next != nil && !next!.isWhitespace
                && (characters[start] != "’" || profile.openingQuotes.contains("’"))
            let closes = previous != nil && !previous!.isWhitespace
                && (next == nil || afterClosing.contains(next!))

            if opens || closes {
                let role: Role = opens ? .opening : .closing
                for quoteIndex in start ..< end {
                    roles[quoteIndex] = role
                }
                if role == .opening {
                    openingCount += end - start
                } else {
                    closingCount += end - start
                }
            }
        }

        // Resolve inch marks and ambiguous apostrophes before counting quote levels.
        var depth = 0
        for index in characters.indices {
            switch roles[index] {
            case .opening:
                if characters[index] == "’", depth == 0 {
                    roles[index] = nil
                    openingCount -= 1
                } else {
                    depth += 1
                }
            case .closing:
                let character = characters[index]
                if character == "\"", depth == 0, index > 0,
                   characters[index - 1].isASCII, characters[index - 1].isNumber
                {
                    roles[index] = .inch
                    closingCount -= 1
                } else if character == "’", depth == 0 || (
                    closingCount > openingCount
                        && isPossessive(at: index, in: characters, roles: roles)
                ) {
                    roles[index] = nil
                    closingCount -= 1
                } else {
                    depth = max(depth - 1, 0)
                }
            case .inch:
                break
            case nil:
                if characters[index] == "\"" {
                    depth = 0
                }
            }
        }

        let availableLevels = min(
            profile.openingQuotes.count,
            profile.closingQuotes.count
        )
        let hasUnbalancedQuotes = openingCount != closingCount
        let maxLevel = hasUnbalancedQuotes ? min(availableLevels, 2) : availableLevels
        guard maxLevel > 0 else { return source }

        depth = 0
        var result = ""
        result.reserveCapacity(source.utf8.count)
        for index in characters.indices {
            switch roles[index] {
            case .opening:
                result.append(profile.openingQuotes[min(depth, maxLevel - 1)])
                depth += 1
                if hasUnbalancedQuotes {
                    depth = min(depth, maxLevel)
                }
            case .closing:
                depth = max(depth - 1, 0)
                result.append(profile.closingQuotes[min(depth, maxLevel - 1)])
            case .inch:
                result.append("″")
            case nil:
                if characters[index] == "\"" {
                    depth = 0
                }
                result.append(characters[index])
            }
        }

        if profile.usesNarrowQuoteSpaces {
            result = addNarrowQuoteSpaces(to: result, profile: profile)
        }
        if profile.removesDuplicateQuotes,
           profile.openingQuotes.count == 1 || profile.openingQuotes[0] == profile
           .openingQuotes[1]
        {
            let duplicateOpening = String(repeating: profile.openingQuotes[0], count: 2)
            let duplicateClosing = String(repeating: profile.closingQuotes[0], count: 2)
            while result.contains(duplicateOpening) {
                result = result.replacingOccurrences(
                    of: duplicateOpening,
                    with: String(profile.openingQuotes[0])
                )
            }
            while result.contains(duplicateClosing) {
                result = result.replacingOccurrences(
                    of: duplicateClosing,
                    with: String(profile.closingQuotes[0])
                )
            }
        }
        return result
    }

    private static func isPossessive(
        at index: Int,
        in characters: [Character],
        roles: [Role?]
    ) -> Bool {
        guard index > 0, index + 1 < characters.count,
              characters[index - 1].lowercased() == "s" else { return false }
        if roles[index + 1] == .closing {
            return true
        }
        guard characters[index + 1].isWhitespace else { return false }
        return characters[(index + 1)...].first { !$0.isWhitespace }?.isLetter == true
    }

    private static func removeQuoteSpaces(
        from characters: [Character],
        profile: LocaleProfile
    ) -> [Character] {
        let opening = Set(profile.openingQuotes).union(["‹"])
        let closing = Set(profile.closingQuotes).union(["›"])
        return characters.indices.compactMap { index in
            let character = characters[index]
            guard removableSpaces.contains(character) else { return character }
            if index > 0, opening.contains(characters[index - 1]) { return nil }
            if index + 1 < characters.count,
               closing.contains(characters[index + 1]) { return nil }
            return character
        }
    }

    private static func addNarrowQuoteSpaces(
        to source: String,
        profile: LocaleProfile
    ) -> String {
        let characters = Array(source)
        let opening = profile.openingQuotes[0]
        let closing = profile.closingQuotes[0]
        var result = ""

        for index in characters.indices {
            let character = characters[index]
            if character == closing, index > 0,
               characters[index - 1] != "\u{202F}"
            {
                result.append("\u{202F}")
            }
            result.append(character)
            if character == opening, index + 1 < characters.count,
               characters[index + 1] != "\u{202F}"
            {
                result.append("\u{202F}")
            }
        }
        return result
    }
}
