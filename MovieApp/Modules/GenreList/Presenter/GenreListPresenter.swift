import Foundation

final class GenreListPresenter: GenreListPresenterProtocol {
    weak var view: GenreListViewProtocol?
    var interactor: GenreListInteractorProtocol?
    var router: GenreListRouterProtocol?

    func viewDidLoad() {
        view?.showLoading(true)
        interactor?.fetchGenres()
    }

    func didSelectGenre(_ genre: Genre) {
        router?.navigateToMovieList(from: view!, genre: genre)
    }

    func retryFetch() {
        view?.showLoading(true)
        interactor?.fetchGenres()
    }
}

extension GenreListPresenter: GenreListInteractorOutputProtocol {
    func didFetchGenres(_ genres: [Genre]) {
        view?.showLoading(false)
        view?.showGenres(genres)
    }

    func didFailFetchingGenres(_ error: Error) {
        view?.showLoading(false)
        view?.showError(error.localizedDescription)
    }
}
