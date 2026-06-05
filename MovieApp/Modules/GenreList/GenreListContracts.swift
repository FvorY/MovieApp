import UIKit

// MARK: - View

protocol GenreListViewProtocol: AnyObject {
    var presenter: GenreListPresenterProtocol? { get set }
    func showGenres(_ genres: [Genre])
    func showLoading(_ isLoading: Bool)
    func showError(_ message: String)
}

// MARK: - Presenter

protocol GenreListPresenterProtocol: AnyObject {
    var view: GenreListViewProtocol? { get set }
    var interactor: GenreListInteractorProtocol? { get set }
    var router: GenreListRouterProtocol? { get set }
    func viewDidLoad()
    func didSelectGenre(_ genre: Genre)
    func retryFetch()
}

// MARK: - Interactor

protocol GenreListInteractorProtocol: AnyObject {
    var presenter: GenreListInteractorOutputProtocol? { get set }
    func fetchGenres()
}

protocol GenreListInteractorOutputProtocol: AnyObject {
    func didFetchGenres(_ genres: [Genre])
    func didFailFetchingGenres(_ error: Error)
}

// MARK: - Router

protocol GenreListRouterProtocol: AnyObject {
    static func createModule() -> UINavigationController
    func navigateToMovieList(from view: GenreListViewProtocol, genre: Genre)
}
