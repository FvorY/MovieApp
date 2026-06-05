import Foundation
import Alamofire

enum APIEndpoint {
    case genres
    case discoverMovies(genreId: Int, page: Int)
    case movieDetail(id: Int)
    case movieReviews(id: Int, page: Int)
    case movieVideos(id: Int)

    var path: String {
        switch self {
        case .genres:
            return "/genre/movie/list"
        case .discoverMovies:
            return "/discover/movie"
        case .movieDetail(let id):
            return "/movie/\(id)"
        case .movieReviews(let id, _):
            return "/movie/\(id)/reviews"
        case .movieVideos(let id):
            return "/movie/\(id)/videos"
        }
    }

    var parameters: Parameters {
        var params: Parameters = ["api_key": AppConstants.apiKey]
        switch self {
        case .discoverMovies(let genreId, let page):
            params["with_genres"] = genreId
            params["page"] = page
            params["sort_by"] = "popularity.desc"
        case .movieReviews(_, let page):
            params["page"] = page
        default:
            break
        }
        return params
    }

    var url: String {
        AppConstants.baseURL + path
    }
}
