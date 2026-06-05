@testable import MovieApp

final class MockGenreListInteractor: GenreListInteractorProtocol {
    weak var presenter: GenreListInteractorOutputProtocol?

    var fetchGenresCalled = false
    var genresToReturn: [Genre] = []
    var errorToReturn: Error?

    func fetchGenres() {
        fetchGenresCalled = true
        if let error = errorToReturn {
            presenter?.didFailFetchingGenres(error)
        } else {
            presenter?.didFetchGenres(genresToReturn)
        }
    }
}

final class MockGenreListView: GenreListViewProtocol {
    var presenter: GenreListPresenterProtocol?

    var showedGenres: [Genre]?
    var showedLoadingState: Bool?
    var showedError: String?

    func showGenres(_ genres: [Genre]) { showedGenres = genres }
    func showLoading(_ isLoading: Bool) { showedLoadingState = isLoading }
    func showError(_ message: String) { showedError = message }
}
