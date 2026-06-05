import Foundation

struct Review: Decodable, Hashable {
    let id: String
    let author: String
    let content: String
    let authorDetails: AuthorDetails
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, author, content
        case authorDetails = "author_details"
        case createdAt = "created_at"
    }

    var formattedDate: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: createdAt) else { return "" }
        let display = DateFormatter()
        display.dateStyle = .medium
        return display.string(from: date)
    }
}

struct AuthorDetails: Decodable, Hashable {
    let name: String?
    let username: String
    let rating: Double?
    let avatarPath: String?

    enum CodingKeys: String, CodingKey {
        case name, username, rating
        case avatarPath = "avatar_path"
    }
}

struct ReviewResponse: Decodable {
    let id: Int
    let page: Int
    let results: [Review]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case id, page, results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}
