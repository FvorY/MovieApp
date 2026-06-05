import Foundation

struct MovieDetail: Decodable {
    let id: Int
    let title: String
    let overview: String?
    let tagline: String?
    let runtime: Int?
    let status: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double
    let voteCount: Int
    let releaseDate: String?
    let genres: [Genre]
    let budget: Int
    let revenue: Int

    enum CodingKeys: String, CodingKey {
        case id, title, overview, tagline, runtime, status, genres, budget, revenue
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case releaseDate = "release_date"
    }

    var formattedRating: String {
        String(format: "%.1f", voteAverage)
    }

    var formattedRuntime: String {
        guard let runtime, runtime > 0 else { return "N/A" }
        return "\(runtime / 60)h \(runtime % 60)m"
    }

    var releaseYear: String {
        releaseDate?.prefix(4).description ?? "N/A"
    }

    var genreNames: String {
        genres.map(\.name).joined(separator: " · ")
    }
}
