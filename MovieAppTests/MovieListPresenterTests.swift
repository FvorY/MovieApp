import XCTest
@testable import MovieApp

final class MovieListPresenterTests: XCTestCase {
    private var sut: MovieListPresenter!
    private var mockView: MockMovieListView!
    private var mockInteractor: MockMovieListInteractor!
    private let genreId = 28

    override func setUp() {
        super.setUp()
        sut = MovieListPresenter(genreId: genreId)
        mockView = MockMovieListView()
        mockInteractor = MockMovieListInteractor()
        sut.view = mockView
        sut.interactor = mockInteractor
    }

    override func tearDown() {
        sut = nil
        mockView = nil
        mockInteractor = nil
        super.tearDown()
    }

    func testViewDidLoad_fetchesFirstPage() {
        sut.viewDidLoad()
        XCTAssertEqual(mockInteractor.lastFetchedGenreId, genreId)
        XCTAssertEqual(mockInteractor.lastFetchedPage, 1)
    }

    func testDidFetchMovies_firstPage_replacesData() {
        let movies = makeMockMovies(count: 5)
        mockInteractor.moviesToReturn = movies

        sut.viewDidLoad()

        XCTAssertEqual(mockView.receivedMovies.count, 5)
        XCTAssertFalse(mockView.appendedCalled)
    }

    func testLoadNextPage_appendsMovies() {
        let firstPage = makeMockMovies(count: 20)
        mockInteractor.moviesToReturn = firstPage
        mockInteractor.totalPagesToReturn = 3

        sut.viewDidLoad()

        mockInteractor.moviesToReturn = makeMockMovies(count: 20, startId: 20)
        sut.loadNextPageIfNeeded(currentIndex: 17, totalCount: 20)

        XCTAssertEqual(mockView.receivedMovies.count, 40)
        XCTAssertTrue(mockView.appendedCalled)
    }

    func testLoadNextPage_doesNotFetchIfAlreadyFetching() {
        mockInteractor.totalPagesToReturn = 3
        sut.viewDidLoad()

        let callsBefore = mockInteractor.fetchMoviesCalled ? 1 : 0
        sut.loadNextPageIfNeeded(currentIndex: 17, totalCount: 20)
        sut.loadNextPageIfNeeded(currentIndex: 17, totalCount: 20)

        XCTAssertEqual(mockInteractor.lastFetchedPage, 2)
    }

    func testDidFailFetchingMovies_showsError() {
        let error = NSError(domain: "test", code: -1, userInfo: [NSLocalizedDescriptionKey: "Server error"])
        mockInteractor.errorToReturn = error

        sut.viewDidLoad()

        XCTAssertEqual(mockView.showedError, "Server error")
    }

    func testRetryFetch_resetsAndFetchesFirstPage() {
        sut.retryFetch()
        XCTAssertEqual(mockInteractor.lastFetchedPage, 1)
    }

    // MARK: - Helpers

    private func makeMockMovies(count: Int, startId: Int = 0) -> [Movie] {
        (startId..<startId + count).map {
            Movie(
                id: $0, title: "Movie \($0)", overview: "",
                posterPath: nil, backdropPath: nil,
                voteAverage: 7.0, releaseDate: "2024-01-01", genreIds: [28]
            )
        }
    }
}
