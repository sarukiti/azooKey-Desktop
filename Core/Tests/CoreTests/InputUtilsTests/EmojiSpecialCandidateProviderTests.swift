@testable import Core
import Foundation
import KanaKanjiConverterModuleWithDefaultDictionary
import Testing

private func makeSegmentsManager() -> SegmentsManager {
    SegmentsManager(
        kanaKanjiConverter: .withDefaultDictionary(),
        applicationDirectoryURL: URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true),
        containerURL: nil,
        context: .init(useZenzai: false)
    )
}

@MainActor
private func candidateTexts(for input: String, inputStyle: InputStyle = .direct) -> [String] {
    let manager = makeSegmentsManager()
    manager.insertAtCursorPosition(input, inputStyle: inputStyle)
    manager.requestSetCandidateWindowState(visible: true)
    switch manager.getCurrentCandidateWindow(inputState: .selecting) {
    case .selecting(let candidates, _):
        return candidates.map(\.text)
    case .hidden, .composing:
        return []
    }
}

private func stripVariationSelector(_ text: String) -> String {
    String(text.unicodeScalars.filter { $0 != "\u{FE0F}" })
}

@MainActor
@Test func testEmojiCandidatesForKangaeru() {
    let texts = candidateTexts(for: "かんがえる").map(stripVariationSelector)
    #expect(texts.first != "🤔")
    #expect(texts.contains("🤔"))
    #expect(texts.contains("🧐"))
}

@MainActor
@Test func testEmojiCandidatesForNaku() {
    let texts = candidateTexts(for: "なく").map(stripVariationSelector)
    #expect(texts.contains("😭"))
    #expect(texts.contains("😢"))
    #expect(texts.contains("🥲"))
    #expect(texts.contains("😿"))
}

@MainActor
@Test func testEmojiCandidatesExcludeSkinToneVariations() {
    let texts = candidateTexts(for: "りょうかい").map(stripVariationSelector)
    #expect(texts.contains("👍"))
    #expect(!texts.contains("👍🏻"))
    #expect(!texts.contains("👍🏿"))
}

@MainActor
@Test func testEmojiCandidatesWorkWithRoman2Kana() {
    let texts = candidateTexts(for: "kanngaeru", inputStyle: .roman2kana).map(stripVariationSelector)
    #expect(texts.contains("🤔"))
}
