import Foundation

struct Genre: Codable, Hashable {
    let id: Int
    let name: String
}

struct GenreResponse: Decodable {
    let genres: [Genre]
}
