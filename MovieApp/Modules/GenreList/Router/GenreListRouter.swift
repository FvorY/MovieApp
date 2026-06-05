import UIKit

final class GenreListRouter: GenreListRouterProtocol {
    static func createModule() -> UINavigationController {
        let view = GenreListViewController()
        let presenter = GenreListPresenter()
        let interactor = GenreListInteractor()
        let router = GenreListRouter()

        view.presenter = presenter
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        interactor.presenter = presenter

        let nav = UINavigationController(rootViewController: view)
        nav.navigationBar.prefersLargeTitles = true
        return nav
    }

    func navigateToMovieList(from view: GenreListViewProtocol, genre: Genre) {
        guard let vc = view as? UIViewController else { return }
        let movieListVC = MovieListRouter.createModule(genre: genre)
        vc.navigationController?.pushViewController(movieListVC, animated: true)
    }
}
