import Foundation

struct Video: Decodable, Hashable {
    let id: String
    let key: String
    let name: String
    let site: String
    let type: String
    let official: Bool
    let publishedAt: String

    enum CodingKeys: String, CodingKey {
        case id, key, name, site, type, official
        case publishedAt = "published_at"
    }

    var isYouTubeTrailer: Bool {
        site == "YouTube" && type == "Trailer"
    }
}

struct VideoResponse: Decodable {
    let id: Int
    let results: [Video]
}
