//
//  FetchPostsUseCaseTests.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import XCTest
import Combine
@testable import RedditPostApp

// Mocks para los repositorios
class MockPostsAPIRepository: PostsAPIRepository {
    var resultToReturn: Result<[Post], Error> = .success([])
    func fetchPosts(after: String?) -> AnyPublisher<[Post], Error> {
        return resultToReturn.publisher.mapError { $0 as Error }.eraseToAnyPublisher()
    }
}

class MockPostsLocalStorageRepository: PostsLocalStorageRepository {
    var resultToReturn: Result<[Post], Error> = .success([])
    var saveCallCount = 0
    func savePostsToLocalStorage(posts: [Post]) -> AnyPublisher<Void, Error> {
        saveCallCount += 1
        return Just(()).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
    func fetchPostsFromLocalStorage() -> AnyPublisher<[Post], Error> {
        return resultToReturn.publisher.mapError { $0 as Error }.eraseToAnyPublisher()
    }
}


final class FetchPostsUseCaseTests: XCTestCase {
    var useCase: FetchPostsUseCase!
    var mockAPIRepo: MockPostsAPIRepository!
    var mockLocalRepo: MockPostsLocalStorageRepository!
    var cancellables: Set<AnyCancellable>!
    
    override func setUpWithError() throws {
        mockAPIRepo = MockPostsAPIRepository()
        mockLocalRepo = MockPostsLocalStorageRepository()
        useCase = FetchPostsUseCase(apiRepository: mockAPIRepo, localRepository: mockLocalRepo)
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDownWithError() throws {
        mockAPIRepo = nil
        mockLocalRepo = nil
        cancellables = nil
        
        try super.tearDownWithError()
    }
    
    func testExecute_APIFailsAndCacheIsEmpty_EmitsError() throws {
        // Given
        let apiError = RedditError.networkError
        mockAPIRepo.resultToReturn = .failure(apiError)
        mockLocalRepo.resultToReturn = .success([])
        
        let expectation = XCTestExpectation(description: "FetchPostsUseCase should emit an error for empty cache after API failure.")
        
        // When
        useCase.execute(after: nil)
            .sink { completion in
                switch completion {
                case .finished:
                    XCTFail("UseCase should have failed, not finished.")
                case .failure(let error):
                    // Then
                    XCTAssertTrue(error is RedditError, "Error should be of type RedditError")
                    let redditError = error as! RedditError
                    if case .custom(let message) = redditError {
                        XCTAssertTrue(message.contains("No posts available, even from cache."), "Error message should indicate empty cache.")
                        XCTAssertTrue(message.contains(apiError.localizedDescription), "Error message should include original API error.")
                        expectation.fulfill()
                    } else {
                        XCTFail("Unexpected error type: \(redditError)")
                    }
                }
            } receiveValue: { posts in
                XCTFail("UseCase should not have emitted any posts.")
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
    }
}
