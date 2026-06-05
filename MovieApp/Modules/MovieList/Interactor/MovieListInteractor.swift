import Foundation

final class MovieListInteractor: MovieListInteractorProtocol {
    weak var presenter: MovieListInteractorOutputProtocol?

    func fetchMovies(genreId: Int, page: Int) {
        Task {
            do {
                let response: MovieResponse = try await APIClient.shared.request(
                    .discoverMovies(genreId: genreId, page: page),
                    responseType: MovieResponse.self
                )
                await MainActor.run { [weak self] in
                    self?.presenter?.didFetchMovies(response.results, totalPages: response.totalPages, page: response.page)
                }
            } catch {
                await MainActor.run { [weak self] in
                    self?.presenter?.didFailFetchingMovies(error)
                }
            }
        }
    }
}
