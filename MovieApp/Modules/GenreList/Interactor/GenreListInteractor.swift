import Foundation

final class GenreListInteractor: GenreListInteractorProtocol {
    weak var presenter: GenreListInteractorOutputProtocol?

    func fetchGenres() {
        Task {
            do {
                let response: GenreResponse = try await APIClient.shared.request(.genres, responseType: GenreResponse.self)
                await MainActor.run { [weak self] in
                    self?.presenter?.didFetchGenres(response.genres)
                }
            } catch {
                await MainActor.run { [weak self] in
                    self?.presenter?.didFailFetchingGenres(error)
                }
            }
        }
    }
}
