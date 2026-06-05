import UIKit

final class GenreListViewController: UIViewController {
    var presenter: GenreListPresenterProtocol?

    private let genreColors: [UIColor] = [
        UIColor(red: 0.91, green: 0.27, blue: 0.38, alpha: 1),
        UIColor(red: 0.06, green: 0.20, blue: 0.38, alpha: 1),
        UIColor(red: 0.33, green: 0.20, blue: 0.51, alpha: 1),
        UIColor(red: 0.02, green: 0.73, blue: 0.63, alpha: 1),
        UIColor(red: 0.97, green: 0.49, blue: 0.00, alpha: 1),
        UIColor(red: 0.16, green: 0.62, blue: 0.56, alpha: 1),
        UIColor(red: 0.91, green: 0.42, blue: 0.16, alpha: 1),
        UIColor(red: 0.37, green: 0.69, blue: 0.33, alpha: 1)
    ]

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(0.5),
                heightDimension: .absolute(88)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            item.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 6, bottom: 6, trailing: 6)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .absolute(88)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)
            return section
        }
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .systemBackground
        cv.register(GenreCell.self, forCellWithReuseIdentifier: GenreCell.identifier)
        cv.delegate = self
        return cv
    }()

    private lazy var dataSource: UICollectionViewDiffableDataSource<Int, Genre> = {
        UICollectionViewDiffableDataSource(collectionView: collectionView) { [weak self] cv, indexPath, genre in
            guard let cell = cv.dequeueReusableCell(
                withReuseIdentifier: GenreCell.identifier, for: indexPath
            ) as? GenreCell else { return UICollectionViewCell() }
            let color = self?.genreColors[indexPath.item % (self?.genreColors.count ?? 1)] ?? .systemBlue
            cell.configure(with: genre, color: color)
            return cell
        }
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        return indicator
    }()

    private let errorView = ErrorStateView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Movie Genres"
        setupLayout()
        presenter?.viewDidLoad()
    }

    private func setupLayout() {
        view.backgroundColor = .systemBackground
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
    }
}

// MARK: - GenreListViewProtocol

extension GenreListViewController: GenreListViewProtocol {
    func showGenres(_ genres: [Genre]) {
        errorView.isHidden = true
        collectionView.isHidden = false
        var snapshot = NSDiffableDataSourceSnapshot<Int, Genre>()
        snapshot.appendSections([0])
        snapshot.appendItems(genres)
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    func showLoading(_ isLoading: Bool) {
        isLoading ? activityIndicator.startAnimating() : activityIndicator.stopAnimating()
        if isLoading {
            collectionView.isHidden = true
            errorView.isHidden = true
        }
    }

    func showError(_ message: String) {
        collectionView.isHidden = true
        errorView.isHidden = false
        errorView.configure(message: message)
    }
}

// MARK: - UICollectionViewDelegate

extension GenreListViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let genre = dataSource.itemIdentifier(for: indexPath) else { return }
        presenter?.didSelectGenre(genre)
    }
}
