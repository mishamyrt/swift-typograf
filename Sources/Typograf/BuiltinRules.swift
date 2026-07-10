enum BuiltinRules {
    static let all: [Rule] = {
        let rules = CommonRules.all + RussianRules.all + EnglishRules.all
        return rules.enumerated()
            .sorted { lhs, rhs in
                if lhs.element.phase != rhs.element.phase {
                    return lhs.element.phase.rawValue < rhs.element.phase.rawValue
                }
                return lhs.element.order == rhs.element.order
                    ? lhs.offset < rhs.offset
                    : lhs.element.order < rhs.element.order
            }
            .map(\.element)
    }()
}
