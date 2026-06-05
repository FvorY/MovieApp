import Foundation

final class MovieDetailInteractor: MovieDetailInteractorProtocol {
    weak var presenter: MovieDetailInteractorOutputProtocol?

    func fetchMovieDetail(id: Int) {
        Task {
            do {
                let detail: MovieDetail = try await APIClient.shared.request(
                    .movieDetail(id: id),
                    responseType: MovieDetail.self
                )
                await MainActor.run { [weak self] in
                    self?.presenter?.didFetchMovieDetail(detail)
                }
            } catch {
                await MainActor.run { [weak self] in
                    self?.presenter?.didFailFetching(error)
                }
            }
        }
    }

    func fetchMovieVideos(id: Int) {
        Task {
            do {
                let response: VideoResponse = try await APIClient.shared.request(
                    .movieVideos(id: id),
                    responseType: VideoResponse.self
                )
                await MainActor.run { [weak self] in
                    self?.presenter?.didFetchVideos(response.results)
                }
            } catch {
                // trailer is optional, skip if unavailable
            }
        }
    }

    func fetchReviews(movieId: Int, page: Int) {
        Task {
            do {
                let response: ReviewResponse = try await APIClient.shared.request(
                    .movieReviews(id: movieId, page: page),
                    responseType: ReviewResponse.self
                )
                await MainActor.run { [weak self] in
                    self?.presenter?.didFetchReviews(response.results, totalPages: response.totalPages, page: response.page)
                }
            } catch {
                await MainActor.run { [weak self] in
                    self?.presenter?.didFailFetching(error)
                }
            }
        }
    }
}
