@testable import MovieApp

final class MockMovieListInteractor: MovieListInteractorProtocol {
    weak var presenter: MovieListInteractorOutputProtocol?

    var fetchMoviesCalled = false
    var lastFetchedGenreId: Int?
    var lastFetchedPage: Int?
    var moviesToReturn: [Movie] = []
    var totalPagesToReturn = 1
    var errorToReturn: Error?

    func fetchMovies(genreId: Int, page: Int) {
        fetchMoviesCalled = true
        lastFetchedGenreId = genreId
        lastFetchedPage = page
        if let error = errorToReturn {
            presenter?.didFailFetchingMovies(error)
        } else {
            presenter?.didFetchMovies(moviesToReturn, totalPages: totalPagesToReturn, page: page)
        }
    }
}

final class MockMovieListView: MovieListViewProtocol {
    var presenter: MovieListPresenterProtocol?

    var receivedMovies: [Movie] = []
    var appendedCalled = false
    var showedLoadingState: Bool?
    var showedFooterLoadingState: Bool?
    var showedError: String?

    func showMovies(_ movies: [Movie], append: Bool) {
        receivedMovies.append(contentsOf: movies)
        appendedCalled = append
    }
    func showLoading(_ isLoading: Bool) { showedLoadingState = isLoading }
    func showFooterLoading(_ isLoading: Bool) { showedFooterLoadingState = isLoading }
    func showError(_ message: String) { showedError = message }
}
