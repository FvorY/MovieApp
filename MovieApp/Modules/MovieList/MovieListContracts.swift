import UIKit

// MARK: - View

protocol MovieListViewProtocol: AnyObject {
    var presenter: MovieListPresenterProtocol? { get set }
    func showMovies(_ movies: [Movie], append: Bool)
    func showLoading(_ isLoading: Bool)
    func showFooterLoading(_ isLoading: Bool)
    func showError(_ message: String)
}

// MARK: - Presenter

protocol MovieListPresenterProtocol: AnyObject {
    var view: MovieListViewProtocol? { get set }
    var interactor: MovieListInteractorProtocol? { get set }
    var router: MovieListRouterProtocol? { get set }
    func viewDidLoad()
    func didSelectMovie(_ movie: Movie)
    func loadNextPageIfNeeded(currentIndex: Int, totalCount: Int)
    func retryFetch()
}

// MARK: - Interactor

protocol MovieListInteractorProtocol: AnyObject {
    var presenter: MovieListInteractorOutputProtocol? { get set }
    func fetchMovies(genreId: Int, page: Int)
}

protocol MovieListInteractorOutputProtocol: AnyObject {
    func didFetchMovies(_ movies: [Movie], totalPages: Int, page: Int)
    func didFailFetchingMovies(_ error: Error)
}

// MARK: - Router

protocol MovieListRouterProtocol: AnyObject {
    static func createModule(genre: Genre) -> UIViewController
    func navigateToMovieDetail(from view: MovieListViewProtocol, movie: Movie)
}
