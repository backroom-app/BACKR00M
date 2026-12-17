import UIKit

protocol MusicNPLyricsAutomaticallyCreatedContent {
    var automaticallyCreated: Bool { get }
}

enum MusicNPSyncedLyricsDisclaimer {
    // 0x100eeb814
    @MainActor
    static func automaticallyCreatedDisclaimerText(
        currentTranslation: (any MusicNPLyricsAutomaticallyCreatedContent)?,
        currentTransliteration: (any MusicNPLyricsAutomaticallyCreatedContent)?,
        lyricsCurrentTranslation: (any MusicNPLyricsAutomaticallyCreatedContent)?,
        lyricsCurrentTransliteration: (any MusicNPLyricsAutomaticallyCreatedContent)?,
        specs: MusicNPLyricsSpecs
    ) -> NSAttributedString? {
        var transliterated = false
        if let currentTransliteration, currentTransliteration.automaticallyCreated {
            transliterated = true
        } else if let lyricsCurrentTransliteration {
            transliterated = lyricsCurrentTransliteration.automaticallyCreated
        }
        let key: String
        if let currentTranslation, currentTranslation.automaticallyCreated {
            key = transliterated ? "Automatically created translation and pronunciation" : "Automatically created translation"
        } else if let lyricsCurrentTranslation {
            let translated = lyricsCurrentTranslation.automaticallyCreated
            if transliterated {
                key = translated ? "Automatically created translation and pronunciation" : "Automatically created pronunciation"
            } else if translated {
                key = "Automatically created translation"
            } else {
                return nil
            }
        } else if transliterated {
            key = "Automatically created pronunciation"
        } else {
            return nil
        }
        let text = String(localized: String.LocalizationValue(stringLiteral: key), table: nil, bundle: .main, locale: .current, comment: nil) // guess
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(cgColor: specs.color180),
            .font: specs.subheadlineFont,
        ]
        let attachment = NSTextAttachment()
        attachment.image = UIImage.icon(systemName: "sparkles")?.withTintColor(UIColor(cgColor: specs.color180))
        let result = NSMutableAttributedString(attachment: attachment, attributes: attributes)
        var string = " "
        string.append(text)
        result.append(NSAttributedString(string: string, attributes: attributes))
        return result
    }
}
