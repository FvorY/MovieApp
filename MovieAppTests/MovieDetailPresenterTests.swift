import XCTest
@testable import MovieApp

final class MovieDetailPresenterTests: XCTestCase {
    private var sut: MovieDetailPresenter!
    private var mockInteractor: MockMovieDetailInteractor!
    private var mockView: MockMovieDetailView!
    private let movieId = 550

    override func setUp() {
        super.setUp()
        sut = MovieDetailPresenter(movieId: movieId)
        mockView = MockMovieDetailView()
        mockInteractor = MockMovieDetailInteractor()
        sut.view = mockView
        sut.interactor = mockInteractor
    }

    override func tearDown() {
        sut = nil
        mockView = nil
        mockInteractor = nil
        super.tearDown()
    }

    func testViewDidLoad_triggersAllFetches() {
        sut.viewDidLoad()
        XCTAssertTrue(mockInteractor.fetchDetailCalled)
        XCTAssertTrue(mockInteractor.fetchVideosCalled)
        XCTAssertTrue(mockInteractor.fetchReviewsCalled)
    }

    func testDidFetchDetail_updatesView() {
        let detail = makeMockDetail()
        mockInteractor.detailToReturn = detail

        sut.viewDidLoad()

        XCTAssertEqual(mockView.receivedDetail?.title, "Fight Club")
        XCTAssertEqual(mockView.showedLoadingState, false)
    }

    func testDidFetchVideos_withTrailer_showsTrailer() {
        mockInteractor.detailToReturn = makeMockDetail()
        mockInteractor.videosToReturn = [
            Video(id: "v1", key: "abc123", name: "Official Trailer", site: "YouTube", type: "Trailer", official: true, publishedAt: "")
        ]

        sut.viewDidLoad()

        XCTAssertEqual(mockView.receivedTrailerKey, "abc123")
    }

    func testDidFetchVideos_noYouTubeVideos_doesNotShowTrailer() {
        mockInteractor.detailToReturn = makeMockDetail()
        mockInteractor.videosToReturn = []

        sut.viewDidLoad()

        XCTAssertNil(mockView.receivedTrailerKey)
    }

    func testDidFetchReviews_emptyFirstPage_showsNoReviews() {
        mockInteractor.detailToReturn = makeMockDetail()
        mockInteractor.reviewsToReturn = []

        sut.viewDidLoad()

        XCTAssertTrue(mockView.noReviewsShown)
    }

    func testDidFailFetching_showsError() {
        let error = NSError(domain: "test", code: -1, userInfo: [NSLocalizedDescriptionKey: "Not found"])
        mockInteractor.errorToReturn = error

        sut.viewDidLoad()

        XCTAssertNotNil(mockView.showedError)
    }

    // MARK: - Helpers

    private func makeMockDetail() -> MovieDetail {
        MovieDetail(
            id: movieId, title: "Fight Club", overview: "Rules.", tagline: "First rule.",
            runtime: 139, status: "Released", posterPath: nil, backdropPath: nil,
            voteAverage: 8.8, voteCount: 25000, releaseDate: "1999-10-15",
            genres: [Genre(id: 18, name: "Drama")], budget: 63_000_000, revenue: 100_853_753
        )
    }
}

// MARK: - MockMovieDetailView

final class MockMovieDetailView: MovieDetailViewProtocol {
    var presenter: MovieDetailPresenterProtocol?

    var receivedDetail: MovieDetail?
    var receivedTrailerKey: String?
    var receivedReviews: [Review] = []
    var showedLoadingState: Bool?
    var showedError: String?
    var noReviewsShown = false

    func showMovieDetail(_ detail: MovieDetail) { receivedDetail = detail }
    func showTrailer(videoKey: String) { receivedTrailerKey = videoKey }
    func appendReviews(_ reviews: [Review]) { receivedReviews.append(contentsOf: reviews) }
    func showFooterLoading(_ isLoading: Bool) {}
    func showLoading(_ isLoading: Bool) { showedLoadingState = isLoading }
    func showError(_ message: String) { showedError = message }
    func showNoReviews() { noReviewsShown = true }
}
