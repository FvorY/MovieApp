import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingFailed
    case serverError(Int)
    case noInternetConnection
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL."
        case .noData: return "No data received from server."
        case .decodingFailed: return "Failed to parse server response."
        case .serverError(let code): return "Server error with status code \(code)."
        case .noInternetConnection: return "No internet connection. Please check your network."
        case .unknown(let error): return error.localizedDescription
        }
    }
}
