public func isWakePhrase(_ phrase: String) -> Bool {
    let words = phrase.lowercased().split { !$0.isLetter && !$0.isNumber }
    guard words.first == "hi" || words.first == "high" else { return false }
    return words.dropFirst() == ["skydive"] || words.dropFirst() == ["sky", "dive"]
}
