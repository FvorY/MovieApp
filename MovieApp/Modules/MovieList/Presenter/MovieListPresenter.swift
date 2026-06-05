import Foundation

final class MovieListPresenter: MovieListPresenterProtocol {
    weak var view: MovieListViewProtocol?
    var interactor: MovieListInteractorProtocol?
    var router: MovieListRouterProtocol?

    private let genreId: Int
    private var currentPage = 1
    private var totalPages = 1
    private var isFetching = false

    init(genreId: Int) {
        self.genreId = genreId
    }

    func viewDidLoad() {
        view?.showLoading(true)
        fetchMovies(page: 1)
    }

    func didSelectMovie(_ movie: Movie) {
        router?.navigateToMovieDetail(from: view!, movie: movie)
    }

    func loadNextPageIfNeeded(currentIndex: Int, totalCount: Int) {
        guard !isFetching, currentPage < totalPages, currentIndex >= totalCount - 4 else { return }
        fetchMovies(page: currentPage + 1)
    }

    func retryFetch() {
        view?.showLoading(true)
        fetchMovies(page: 1)
    }

    private func fetchMovies(page: Int) {
        isFetching = true
        if page > 1 { view?.showFooterLoading(true) }
        interactor?.fetchMovies(genreId: genreId, page: page)
    }
}

extension MovieListPresenter: MovieListInteractorOutputProtocol {
    func didFetchMovies(_ movies: [Movie], totalPages: Int, page: Int) {
        isFetching = false
        currentPage = page
        self.totalPages = totalPages
        view?.showLoading(false)
        view?.showFooterLoading(false)
        view?.showMovies(movies, append: page > 1)
    }

    func didFailFetchingMovies(_ error: Error) {
        isFetching = false
        view?.showLoading(false)
        view?.showFooterLoading(false)
        view?.showError(error.localizedDescription)
    }
}
