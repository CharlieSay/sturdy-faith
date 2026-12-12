import Foundation

/// How long a YouVersion response may be reused, from its headers only.
///
/// Follows https://developers.youversion.com/guides/caching :
/// reuse for `max-age` less `Age`; no header, no `max-age`, `no-store` or `no-cache` means do not reuse;
/// never keep a non-200 response. No lifetime of our own is ever invented.
public enum HTTPCacheLifetime {
    /// When the response stops being reusable, or nil when it must not be stored at all.
    public static func expiry(
        statusCode: Int,
        cacheControl: String?,
        age: String?,
        receivedAt: Date
    ) -> Date? {
        guard statusCode == 200, let cacheControl else { return nil }
        let directives = cacheControl
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
        if directives.contains(where: { $0 == "no-store" || $0 == "no-cache" || $0.hasPrefix("no-cache=") }) {
            return nil
        }
        guard let maxAge = directives.lazy.compactMap(maxAgeSeconds).first else { return nil }
        let ageSeconds = age.flatMap { Int($0.trimmingCharacters(in: .whitespaces)) }.map { max(0, $0) } ?? 0
        let remaining = maxAge - ageSeconds
        guard remaining > 0 else { return nil }
        return receivedAt.addingTimeInterval(TimeInterval(remaining))
    }

    /// True while a stored response may still be served.
    public static func isFresh(expiresAt: Date, now: Date) -> Bool {
        now < expiresAt
    }

    private static func maxAgeSeconds(_ directive: String) -> Int? {
        guard directive.hasPrefix("max-age=") else { return nil }
        let value = directive.dropFirst("max-age=".count).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
        guard let seconds = Int(value), seconds >= 0 else { return nil }
        return seconds
    }
}
