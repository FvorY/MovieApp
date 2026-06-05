import Foundation
import Alamofire

final class APIClient {
    static let shared = APIClient()
    private init() {}

    private let session: Session = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        return Session(configuration: configuration)
    }()

    func request<T: Decodable>(_ endpoint: APIEndpoint, responseType: T.Type) async throws -> T {
        return try await session
            .request(endpoint.url, parameters: endpoint.parameters)
            .validate()
            .serializingDecodable(T.self)
            .value
    }
}
