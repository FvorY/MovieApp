@testable import MovieApp

final class MockMovieDetailInteractor: MovieDetailInteractorProtocol {
    weak var presenter: MovieDetailInteractorOutputProtocol?

    var fetchDetailCalled = false
    var fetchVideosCalled = false
    var fetchReviewsCalled = false

    var detailToReturn: MovieDetail?
    var videosToReturn: [Video] = []
    var reviewsToReturn: [Review] = []
    var totalReviewPages = 1
    var errorToReturn: Error?

    func fetchMovieDetail(id: Int) {
        fetchDetailCalled = true
        if let error = errorToReturn {
            presenter?.didFailFetching(error)
        } else if let detail = detailToReturn {
            presenter?.didFetchMovieDetail(detail)
        }
    }

    func fetchMovieVideos(id: Int) {
        fetchVideosCalled = true
        presenter?.didFetchVideos(videosToReturn)
    }

    func fetchReviews(movieId: Int, page: Int) {
        fetchReviewsCalled = true
        if let error = errorToReturn {
            presenter?.didFailFetching(error)
        } else {
            presenter?.didFetchReviews(reviewsToReturn, totalPages: totalReviewPages, page: page)
        }
    }
}
