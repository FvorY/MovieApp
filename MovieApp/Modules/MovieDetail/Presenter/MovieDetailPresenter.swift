import Foundation

final class MovieDetailPresenter: MovieDetailPresenterProtocol {
    weak var view: MovieDetailViewProtocol?
    var interactor: MovieDetailInteractorProtocol?
    var router: MovieDetailRouterProtocol?

    private let movieId: Int
    private var currentReviewPage = 1
    private var totalReviewPages = 1
    private var isFetchingReviews = false

    init(movieId: Int) {
        self.movieId = movieId
    }

    func viewDidLoad() {
        view?.showLoading(true)
        interactor?.fetchMovieDetail(id: movieId)
        interactor?.fetchMovieVideos(id: movieId)
        interactor?.fetchReviews(movieId: movieId, page: 1)
    }

    func loadNextReviewPageIfNeeded(currentIndex: Int, totalCount: Int) {
        guard !isFetchingReviews,
              currentReviewPage < totalReviewPages,
              currentIndex >= totalCount - 3 else { return }
        isFetchingReviews = true
        view?.showFooterLoading(true)
        interactor?.fetchReviews(movieId: movieId, page: currentReviewPage + 1)
    }

    func retryFetch() {
        view?.showLoading(true)
        interactor?.fetchMovieDetail(id: movieId)
        interactor?.fetchMovieVideos(id: movieId)
        interactor?.fetchReviews(movieId: movieId, page: 1)
    }
}

extension MovieDetailPresenter: MovieDetailInteractorOutputProtocol {
    func didFetchMovieDetail(_ detail: MovieDetail) {
        view?.showLoading(false)
        view?.showMovieDetail(detail)
    }

    func didFetchVideos(_ videos: [Video]) {
        let trailer = videos.first(where: { $0.isYouTubeTrailer }) ?? videos.first(where: { $0.site == "YouTube" })
        if let key = trailer?.key {
            view?.showTrailer(videoKey: key)
        }
    }

    func didFetchReviews(_ reviews: [Review], totalPages: Int, page: Int) {
        isFetchingReviews = false
        currentReviewPage = page
        totalReviewPages = totalPages
        view?.showFooterLoading(false)
        if reviews.isEmpty && page == 1 {
            view?.showNoReviews()
        } else {
            view?.appendReviews(reviews)
        }
    }

    func didFailFetching(_ error: Error) {
        isFetchingReviews = false
        view?.showLoading(false)
        view?.showFooterLoading(false)
        view?.showError(error.localizedDescription)
    }
}
