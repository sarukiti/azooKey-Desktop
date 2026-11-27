import KanaKanjiConverterModuleWithDefaultDictionary

/// `TextReplacer`の絵文字辞書を用いて通常変換の候補に絵文字を追加するプロバイダ
public struct EmojiSpecialCandidateProvider: SpecialCandidateProvider {
    public init() {}

    public func provideCandidates(
        converter _: KanaKanjiConverter,
        inputData: ComposingText,
        options: ConvertRequestOptions
    ) -> [Candidate] {
        let query = inputData.convertTarget
        guard !query.isEmpty else {
            return []
        }

        let emojiResults = options.textReplacer.getSearchResult(
            query: query,
            target: [.emoji],
            ignoreNonBaseEmoji: true
        )
        guard !emojiResults.isEmpty else {
            return []
        }

        let ruby = query.toKatakana()
        let composingCount: ComposingCount = .inputCount(inputData.input.count)
        let baseValue: PValue = -15

        return emojiResults.enumerated().map { index, item in
            let value = baseValue - PValue(index) * 0.01
            let dicdata = DicdataElement(
                word: item.text,
                ruby: ruby,
                cid: CIDData.記号.cid,
                mid: MIDData.一般.mid,
                value: value
            )
            return Candidate(
                text: item.text,
                value: value,
                composingCount: composingCount,
                lastMid: MIDData.一般.mid,
                data: [dicdata]
            )
        }
    }
}
