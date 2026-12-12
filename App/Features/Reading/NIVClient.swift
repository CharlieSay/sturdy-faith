import FaithModels
import Foundation
import Scripture

/// An NIV UK chapter as fetched, with the attribution that must be shown beside it.
/// Display and plain word-matching only: never pass `passage` to any model or question builder.
struct NIVChapter: Sendable {
    let passage: Passage
    let attribution: String
    /// Nil when the headers do not allow keeping it; it may still be shown now.
    let expiresAt: Date?
}

/// Fetches one NIV UK chapter from the YouVersion Platform REST API.
/// Never logs anything: not the key, not the reference, not the text.
struct NIVClient: Sendable {
    enum Failure: Error, Sendable {
        case badURL
        case status(Int)
        case unreadableResponse
        case tooLarge
        case noVerses
        case noAttribution
    }

    let appKey: String
    let versionID: Int
    let session: URLSession

    init(appKey: String, versionID: Int = NIVConfiguration.versionID, session: URLSession = NIVClient.session) {
        self.appKey = appKey
        self.versionID = versionID
        self.session = session
    }

    /// No shared disk cache and no waiting for connectivity: offline fails at once and falls back to the BSB.
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.waitsForConnectivity = false
        configuration.timeoutIntervalForRequest = 8
        configuration.timeoutIntervalForResource = 12
        return URLSession(configuration: configuration)
    }()

    func chapter(_ reference: PassageReference) async throws -> NIVChapter {
        async let passageResponse = get(passagePath(reference), query: [
            URLQueryItem(name: "format", value: "html"),
            URLQueryItem(name: "include_headings", value: "false"),
            URLQueryItem(name: "include_notes", value: "false"),
        ])
        async let versionResponse = get("bibles/\(versionID)", query: [])
        let (passageData, versionData) = try await (passageResponse, versionResponse)

        let verses = YouVersionChapter.verses(fromHTML: try decode(PassageBody.self, passageData.body).content)
        guard !verses.isEmpty else { throw Failure.noVerses }
        guard let attribution = try decode(VersionBody.self, versionData.body).attribution else {
            throw Failure.noAttribution
        }
        // Keep only as long as both the text and its attribution may be kept.
        let expiresAt: Date? = if let text = passageData.expiresAt, let credit = versionData.expiresAt {
            min(text, credit)
        } else {
            nil
        }
        return NIVChapter(
            passage: Passage(reference: reference, translation: .nivUK, verses: verses),
            attribution: attribution,
            expiresAt: expiresAt
        )
    }

    private func passagePath(_ reference: PassageReference) -> String {
        "bibles/\(versionID)/passages/\(reference.bookCode).\(reference.chapter)"
    }

    private func get(_ path: String, query: [URLQueryItem]) async throws -> (body: Data, expiresAt: Date?) {
        guard let base = NIVConfiguration.baseURL else { throw Failure.badURL }
        var url = base.appending(path: path)
        if !query.isEmpty { url.append(queryItems: query) }
        var request = URLRequest(url: url)
        request.setValue(appKey, forHTTPHeaderField: "X-YVP-App-Key")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw Failure.unreadableResponse }
        guard http.statusCode == 200 else { throw Failure.status(http.statusCode) }
        // A chapter is tens of KB. Refuse anything near a megabyte before decoding or parsing it.
        guard data.count <= YouVersionChapter.maxResponseBytes else { throw Failure.tooLarge }
        let expiresAt = HTTPCacheLifetime.expiry(
            statusCode: http.statusCode,
            cacheControl: http.value(forHTTPHeaderField: "Cache-Control"),
            age: http.value(forHTTPHeaderField: "Age"),
            receivedAt: Date()
        )
        return (data, expiresAt)
    }

    private func decode<Body: Decodable>(_ type: Body.Type, _ data: Data) throws -> Body {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw Failure.unreadableResponse
        }
    }
}

/// `GET /v1/bibles/{id}/passages/{passage_id}` body.
private struct PassageBody: Decodable {
    let content: String
}

/// `GET /v1/bibles/{id}` body. Attribution is `copyright`, falling back to `promotional_content`.
private struct VersionBody: Decodable {
    let copyright: String?
    let promotionalContent: String?

    enum CodingKeys: String, CodingKey {
        case copyright
        case promotionalContent = "promotional_content"
    }

    var attribution: String? {
        [copyright, promotionalContent]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }
    }
}
