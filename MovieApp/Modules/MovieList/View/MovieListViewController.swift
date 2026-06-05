import UIKit

final class MovieListViewController: UIViewController {
    var presenter: MovieListPresenterProtocol?

    private var movies: [Movie] = []

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewCompositionalLayout { [weak self] _, env in
            let availableWidth = env.container.effectiveContentSize.width - 32
            let itemWidth = (availableWidth - 10) / 2
            let itemHeight = itemWidth * 1.55

            let itemSize = NSCollectionLayoutSize(
                widthDimension: .absolute(itemWidth),
                heightDimension: .absolute(itemHeight)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .absolute(itemHeight)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item, item])
            group.interItemSpacing = .fixed(10)
            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
            section.interGroupSpacing = 12
            return section
        }
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemBackground
        cv.register(MovieCell.self, forCellWithReuseIdentifier: MovieCell.identifier)
        cv.dataSource = self
        cv.delegate = self
        return cv
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let footerIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let errorView = ErrorStateView()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLayout()
        presenter?.viewDidLoad()
    }

    private func setupLayout() {
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never
        view.addSubviews(collectionView, activityIndicator, errorView)

        collectionView.pinToEdges(of: view)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])

        errorView.isHidden = true
        errorView.onRetry = { [weak self] in
            self?.presenter?.retryFetch()
        }

        footerIndicator.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 50)
        collectionView.backgroundView = footerIndicator
    }
}

// MARK: - MovieListViewProtocol

extension MovieListViewController: MovieListViewProtocol {
    func showMovies(_ movies: [Movie], append: Bool) {
        errorView.isHidden = true
        collectionView.isHidden = false
        if append {
            self.movies.append(contentsOf: movies)
        } else {
            self.movies = movies
        }
        collectionView.reloadData()
    }

    func showLoading(_ isLoading: Bool) {
        isLoading ? activityIndicator.startAnimating() : activityIndicator.stopAnimating()
        if isLoading {
            collectionView.isHidden = true
            errorView.isHidden = true
        }
    }

    func showFooterLoading(_ isLoading: Bool) {
        isLoading ? footerIndicator.startAnimating() : footerIndicator.stopAnimating()
    }

    func showError(_ message: String) {
        collectionView.isHidden = true
        errorView.isHidden = false
        errorView.configure(message: message)
    }
}

// MARK: - UICollectionViewDataSource

extension MovieListViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        movies.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MovieCell.identifier, for: indexPath
        ) as? MovieCell else { return UICollectionViewCell() }
        cell.configure(with: movies[indexPath.item])
        presenter?.loadNextPageIfNeeded(currentIndex: indexPath.item, totalCount: movies.count)
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension MovieListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        presenter?.didSelectMovie(movies[indexPath.item])
    }
}
