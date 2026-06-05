import UIKit

final class MovieDetailRouter: MovieDetailRouterProtocol {
    static func createModule(movie: Movie) -> UIViewController {
        let view = MovieDetailViewController()
        let presenter = MovieDetailPresenter(movieId: movie.id)
        let interactor = MovieDetailInteractor()
        let router = MovieDetailRouter()

        view.presenter = presenter
        view.title = movie.title
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter

        return view
    }
}
