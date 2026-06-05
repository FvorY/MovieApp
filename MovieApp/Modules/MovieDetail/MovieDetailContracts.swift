import UIKit

// MARK: - View

protocol MovieDetailViewProtocol: AnyObject {
    var presenter: MovieDetailPresenterProtocol? { get set }
    func showMovieDetail(_ detail: MovieDetail)
    func showTrailer(videoKey: String)
    func appendReviews(_ reviews: [Review])
    func showFooterLoading(_ isLoading: Bool)
    func showLoading(_ isLoading: Bool)
    func showError(_ message: String)
    func showNoReviews()
}

// MARK: - Presenter

protocol MovieDetailPresenterProtocol: AnyObject {
    var view: MovieDetailViewProtocol? { get set }
    var interactor: MovieDetailInteractorProtocol? { get set }
    var router: MovieDetailRouterProtocol? { get set }
    func viewDidLoad()
    func loadNextReviewPageIfNeeded(currentIndex: Int, totalCount: Int)
    func retryFetch()
}

// MARK: - Interactor

protocol MovieDetailInteractorProtocol: AnyObject {
    var presenter: MovieDetailInteractorOutputProtocol? { get set }
    func fetchMovieDetail(id: Int)
    func fetchMovieVideos(id: Int)
    func fetchReviews(movieId: Int, page: Int)
}

protocol MovieDetailInteractorOutputProtocol: AnyObject {
    func didFetchMovieDetail(_ detail: MovieDetail)
    func didFetchVideos(_ videos: [Video])
    func didFetchReviews(_ reviews: [Review], totalPages: Int, page: Int)
    func didFailFetching(_ error: Error)
}

// MARK: - Router

protocol MovieDetailRouterProtocol: AnyObject {
    static func createModule(movie: Movie) -> UIViewController
}
