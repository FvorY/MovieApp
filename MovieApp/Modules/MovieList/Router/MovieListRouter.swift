import UIKit

final class MovieListRouter: MovieListRouterProtocol {
    static func createModule(genre: Genre) -> UIViewController {
        let view = MovieListViewController()
        let presenter = MovieListPresenter(genreId: genre.id)
        let interactor = MovieListInteractor()
        let router = MovieListRouter()

        view.presenter = presenter
        view.title = genre.name
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter

        return view
    }

    func navigateToMovieDetail(from view: MovieListViewProtocol, movie: Movie) {
        guard let vc = view as? UIViewController else { return }
        let detailVC = MovieDetailRouter.createModule(movie: movie)
        vc.navigationController?.pushViewController(detailVC, animated: true)
    }
}
