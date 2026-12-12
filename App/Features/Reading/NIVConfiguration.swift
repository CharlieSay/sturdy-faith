import Foundation

/// YouVersion Platform settings for NIV UK. See research/youversion-api.md.
enum NIVConfiguration {
    /// NIV UK ("New International Version (Anglicised)", NIVUK).
    /// TODO(Charlie, needs App Key): confirm with `GET /v1/bibles?language_ranges[]=en` once the key exists.
    /// 113 is NIVUK's id on bible.com (bible.com/versions/113-nivuk); the Platform uses bible.com ids
    /// (its BSB, 3034, deep-links to bible.com/versions/3034), but the API is the only authority.
    static let versionID = 113

    static let baseURL = URL(string: "https://api.youversion.com/v1")

    /// The App Key from `Secrets.xcconfig` → build setting `YVP_APP_KEY` → Info.plist `YVPAppKey`.
    /// Nil when unset, so the app silently reads the bundled BSB.
    static var appKey: String? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "YVPAppKey") as? String else { return nil }
        let key = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // An unexpanded "$(YVP_APP_KEY)" means the build setting was never defined.
        guard !key.isEmpty, !key.hasPrefix("$(") else { return nil }
        return key
    }
}
