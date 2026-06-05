import UIKit
import WebKit

final class MovieDetailViewController: UIViewController {
    var presenter: MovieDetailPresenterProtocol?

    private var reviewCount = 0

    // MARK: - Scroll

    private let scrollView = UIScrollView()
    private let mainStack: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 0
        return sv
    }()

    // MARK: - Backdrop

    private let backdropImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray4
        return iv
    }()

    // MARK: - Info section (poster + labels)

    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 8
        iv.backgroundColor = .systemGray5
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 18, weight: .bold)
        l.numberOfLines = 0
        return l
    }()

    private let taglineLabel: UILabel = {
        let l = UILabel()
        l.font = .italicSystemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        l.numberOfLines = 2
        return l
    }()

    private let ratingLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .semibold)
        l.textColor = .systemYellow
        return l
    }()

    private let metaLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12)
        l.textColor = .secondaryLabel
        return l
    }()

    private let genresLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12)
        l.textColor = .secondaryLabel
        l.numberOfLines = 2
        return l
    }()

    // MARK: - Overview section

    private let overviewLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        l.numberOfLines = 0
        return l
    }()

    // MARK: - Trailer section (hidden until loaded)

    private let trailerSectionView = UIView()

    private lazy var webView: WKWebView = {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.scrollView.isScrollEnabled = false
        wv.isOpaque = false
        wv.backgroundColor = .black
        return wv
    }()

    // MARK: - Reviews section

    private let noReviewsLabel: UILabel = {
        let l = UILabel()
        l.text = "No reviews yet."
        l.font = .systemFont(ofSize: 14)
        l.textColor = .secondaryLabel
        l.isHidden = true
        return l
    }()

    private let reviewsStack: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 0
        return sv
    }()

    private let reviewsFooterIndicator: UIActivityIndicatorView = {
        let i = UIActivityIndicatorView(style: .medium)
        i.hidesWhenStopped = true
        return i
    }()

    // MARK: - Full-screen state views

    private let activityIndicator: UIActivityIndicatorView = {
        let i = UIActivityIndicatorView(style: .large)
        i.hidesWhenStopped = true
        return i
    }()

    private let errorView = ErrorStateView()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLayout()
        presenter?.viewDidLoad()
    }

    // MARK: - Setup

    private func setupLayout() {
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never

        // state views overlay on top of scrollView
        view.addSubviews(scrollView, activityIndicator, errorView)
        scrollView.delegate = self
        scrollView.pinToEdges(of: view)

        // mainStack fills the full content width of scrollView
        scrollView.addSubviews(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            mainStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            mainStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            mainStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            mainStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])

        mainStack.addArrangedSubview(backdropImageView)
        mainStack.addArrangedSubview(buildInfoSection())
        mainStack.addArrangedSubview(separator())
        mainStack.addArrangedSubview(buildOverviewSection())
        mainStack.addArrangedSubview(buildTrailerSection())
        mainStack.addArrangedSubview(separator())
        mainStack.addArrangedSubview(buildReviewsSection())
        mainStack.addArrangedSubview(buildFooterSection())

        NSLayoutConstraint.activate([
            backdropImageView.heightAnchor.constraint(equalToConstant: 220)
        ])

        // center state views
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])

        scrollView.isHidden = true
        errorView.isHidden = true
        errorView.onRetry = { [weak self] in self?.presenter?.retryFetch() }
    }

    // MARK: - Section builders

    private func buildInfoSection() -> UIView {
        let labelsStack = UIStackView(arrangedSubviews: [titleLabel, taglineLabel, ratingLabel, metaLabel, genresLabel])
        labelsStack.axis = .vertical
        labelsStack.spacing = 4
        labelsStack.alignment = .leading

        NSLayoutConstraint.activate([
            posterImageView.widthAnchor.constraint(equalToConstant: 86),
            posterImageView.heightAnchor.constraint(equalToConstant: 128)
        ])

        let rowStack = UIStackView(arrangedSubviews: [posterImageView, labelsStack])
        rowStack.axis = .horizontal
        rowStack.spacing = 12
        rowStack.alignment = .center

        let container = UIView()
        container.addSubviews(rowStack)
        NSLayoutConstraint.activate([
            rowStack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            rowStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16),
            rowStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            rowStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16)
        ])
        return container
    }

    private func buildOverviewSection() -> UIView {
        let header = sectionHeader("Overview")
        let stack = UIStackView(arrangedSubviews: [header, overviewLabel])
        stack.axis = .vertical
        stack.spacing = 8

        let container = UIView()
        container.addSubviews(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16)
        ])
        return container
    }

    private func buildTrailerSection() -> UIView {
        trailerSectionView.isHidden = true

        let header = sectionHeader("Trailer")
        trailerSectionView.addSubviews(header, webView)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: trailerSectionView.topAnchor, constant: 16),
            header.leadingAnchor.constraint(equalTo: trailerSectionView.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: trailerSectionView.trailingAnchor, constant: -16),

            webView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            webView.leadingAnchor.constraint(equalTo: trailerSectionView.leadingAnchor, constant: 16),
            webView.trailingAnchor.constraint(equalTo: trailerSectionView.trailingAnchor, constant: -16),
            webView.heightAnchor.constraint(equalToConstant: 200),
            webView.bottomAnchor.constraint(equalTo: trailerSectionView.bottomAnchor, constant: -16)
        ])
        return trailerSectionView
    }

    private func buildReviewsSection() -> UIView {
        let header = sectionHeader("User Reviews")
        let container = UIView()
        container.addSubviews(header, noReviewsLabel, reviewsStack)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            header.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),

            noReviewsLabel.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 10),
            noReviewsLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            noReviewsLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),

            reviewsStack.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 4),
            reviewsStack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            reviewsStack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            reviewsStack.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        return container
    }

    private func buildFooterSection() -> UIView {
        let container = UIView()
        container.addSubviews(reviewsFooterIndicator)
        NSLayoutConstraint.activate([
            reviewsFooterIndicator.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            reviewsFooterIndicator.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16),
            reviewsFooterIndicator.centerXAnchor.constraint(equalTo: container.centerXAnchor)
        ])
        return container
    }

    private func separator() -> UIView {
        let v = UIView()
        v.backgroundColor = .separator
        NSLayoutConstraint.activate([
            v.heightAnchor.constraint(equalToConstant: 0.5)
        ])
        return v
    }

    private func sectionHeader(_ text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = .systemFont(ofSize: 16, weight: .semibold)
        return l
    }
}

// MARK: - MovieDetailViewProtocol

extension MovieDetailViewController: MovieDetailViewProtocol {
    func showMovieDetail(_ detail: MovieDetail) {
        scrollView.isHidden = false
        activityIndicator.stopAnimating()

        backdropImageView.loadBackdrop(path: detail.backdropPath)
        posterImageView.loadPoster(path: detail.posterPath)
        titleLabel.text = detail.title

        if let tagline = detail.tagline, !tagline.isEmpty {
            taglineLabel.text = tagline
            taglineLabel.isHidden = false
        } else {
            taglineLabel.isHidden = true
        }

        ratingLabel.text = "★ \(detail.formattedRating)  (\(detail.voteCount) votes)"
        metaLabel.text = "\(detail.releaseYear)  ·  \(detail.formattedRuntime)"
        genresLabel.text = detail.genreNames
        overviewLabel.text = detail.overview?.isEmpty == false ? detail.overview : "No overview available."
    }

    func showTrailer(videoKey: String) {
        // Load the full YouTube watch page directly instead of an iframe embed.
        // Embeds are subject to per-video embedding restrictions that surface as
        // "Video player configuration error" (153); the watch page has no such
        // restriction and always plays.
        guard let url = URL(string: "https://www.youtube.com/watch?v=\(videoKey)") else { return }
        webView.load(URLRequest(url: url))
        trailerSectionView.isHidden = false
    }

    func appendReviews(_ reviews: [Review]) {
        for review in reviews {
            if reviewsStack.arrangedSubviews.isEmpty == false {
                reviewsStack.addArrangedSubview(separator())
            }
            reviewsStack.addArrangedSubview(ReviewRowView(review: review))
        }
        reviewCount += reviews.count
    }

    func showFooterLoading(_ isLoading: Bool) {
        isLoading ? reviewsFooterIndicator.startAnimating() : reviewsFooterIndicator.stopAnimating()
    }

    func showLoading(_ isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
            scrollView.isHidden = true
            errorView.isHidden = true
        } else {
            activityIndicator.stopAnimating()
        }
    }

    func showError(_ message: String) {
        scrollView.isHidden = true
        activityIndicator.stopAnimating()
        errorView.isHidden = false
        errorView.configure(message: message)
    }

    func showNoReviews() {
        noReviewsLabel.isHidden = false
        reviewsStack.isHidden = true
    }
}

// MARK: - UIScrollViewDelegate (infinite scroll for reviews)

extension MovieDetailViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let frameHeight = scrollView.frame.size.height
        guard contentHeight > frameHeight else { return }
        if offsetY > contentHeight - frameHeight - 200 {
            presenter?.loadNextReviewPageIfNeeded(
                currentIndex: reviewCount - 1,
                totalCount: reviewCount
            )
        }
    }
}
