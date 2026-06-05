import XCTest
@testable import MovieApp

final class GenreListPresenterTests: XCTestCase {
    private var sut: GenreListPresenter!
    private var mockView: MockGenreListView!
    private var mockInteractor: MockGenreListInteractor!

    override func setUp() {
        super.setUp()
        sut = GenreListPresenter()
        mockView = MockGenreListView()
        mockInteractor = MockGenreListInteractor()
        sut.view = mockView
        sut.interactor = mockInteractor
    }

    override func tearDown() {
        sut = nil
        mockView = nil
        mockInteractor = nil
        super.tearDown()
    }

    func testViewDidLoad_triggersInteractorFetch() {
        sut.viewDidLoad()
        XCTAssertTrue(mockInteractor.fetchGenresCalled)
    }

    func testViewDidLoad_showsLoading() {
        sut.viewDidLoad()
        XCTAssertEqual(mockView.showedLoadingState, true)
    }

    func testDidFetchGenres_updatesView() {
        let genres = [Genre(id: 28, name: "Action"), Genre(id: 35, name: "Comedy")]
        mockInteractor.genresToReturn = genres

        sut.viewDidLoad()

        XCTAssertEqual(mockView.showedGenres?.count, 2)
        XCTAssertEqual(mockView.showedGenres?.first?.name, "Action")
        XCTAssertEqual(mockView.showedLoadingState, false)
    }

    func testDidFetchGenres_emptyList_showsEmptyState() {
        mockInteractor.genresToReturn = []

        sut.viewDidLoad()

        XCTAssertNotNil(mockView.showedGenres)
        XCTAssertEqual(mockView.showedGenres?.count, 0)
    }

    func testDidFailFetchingGenres_showsError() {
        let error = NSError(domain: "test", code: -1, userInfo: [NSLocalizedDescriptionKey: "Network error"])
        mockInteractor.errorToReturn = error

        sut.viewDidLoad()

        XCTAssertEqual(mockView.showedError, "Network error")
        XCTAssertEqual(mockView.showedLoadingState, false)
    }

    func testRetryFetch_callsInteractorAgain() {
        sut.retryFetch()
        XCTAssertTrue(mockInteractor.fetchGenresCalled)
    }
}
