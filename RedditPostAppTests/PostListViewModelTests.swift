//
//  PostListViewModelTests.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import XCTest
import Combine
@testable import RedditPostApp

@MainActor
final class PostListViewModelTests: XCTestCase {

    var viewModel: PostListViewModel!
    var mockFetchPostsUseCase: MockFetchPostsUseCase!
    
    var cancellables: Set<AnyCancellable>!

    override func setUpWithError() throws {
        mockFetchPostsUseCase = MockFetchPostsUseCase()
        viewModel = PostListViewModel(fetchPostsUseCase: mockFetchPostsUseCase)
        cancellables = Set<AnyCancellable>()
    }

    override func tearDownWithError() throws {
        mockFetchPostsUseCase = nil
        cancellables = nil
        try super.tearDownWithError()
    }

    // MARK: - Initial Loading Tests

    func testLoadPosts_InitialSuccess() async throws {
        // Given
        let mockPosts = [Post.mock, Post.mock2]
        mockFetchPostsUseCase.resultsToReturn = [.success(mockPosts)]
        
        // When
        await viewModel.loadPosts()
        
        // Then
        XCTAssertFalse(viewModel.isLoading, "ViewModel should not be loading after successful fetch.")
        XCTAssertNil(viewModel.errorMessage, "No error message should be present.")
        XCTAssertEqual(viewModel.posts.count, mockPosts.count, "ViewModel should contain fetched posts.")
        XCTAssertEqual(viewModel.posts.first?.id, mockPosts.first?.id)
        XCTAssertEqual(mockFetchPostsUseCase.fetchPostsCallCount, 1, "FetchPostsUseCase should have been called once.")
        XCTAssertNil(mockFetchPostsUseCase.lastAfterToken, "Initial load should not use an after token.")
    }

    func testLoadPosts_InitialFailure() async throws {
        // Given
        let expectedNetworkError = RedditError.networkError
        
        let expectedCacheEmptyError = RedditError.custom("No posts available, even from cache. API error: \(expectedNetworkError.localizedDescription)")
        
        mockFetchPostsUseCase.resultsToReturn = [
            .failure(expectedNetworkError),
            .failure(expectedCacheEmptyError)
        ]
        
        let expectedFinalErrorMessage = expectedCacheEmptyError.localizedDescription
        
        // When
        await viewModel.loadPosts()
        
        // Then
        XCTAssertFalse(viewModel.isLoading, "ViewModel should not be loading after failed fetch.")
        XCTAssertNotNil(viewModel.errorMessage, "Error message should be present.")
        
        XCTAssertEqual(viewModel.errorMessage, expectedFinalErrorMessage, "Error message should match the expected error from cache fallback.")
        
        XCTAssertTrue(viewModel.posts.isEmpty, "ViewModel posts should be empty.")
        
        XCTAssertEqual(mockFetchPostsUseCase.fetchPostsCallCount, 2, "FetchPostsUseCase should have been called twice (API and then cache fallback).")
    }
    
    // MARK: - Pagination Tests

    func testLoadMorePostsIfNeeded_LoadsNextPage() async throws {
        // Given initial posts
        let initialPosts = [Post.mock(id: "1"), Post.mock(id: "2"), Post.mock(id: "3"), Post.mock(id: "4"), Post.mock(id: "5"), Post.mock(id: "6"), Post.mock(id: "7"), Post.mock(id: "8"), Post.mock(id: "9"), Post.mock(id: "10")]
        mockFetchPostsUseCase.resultsToReturn = [.success(initialPosts)]
        await viewModel.loadPosts()
        
        // Reset mock for next call
        mockFetchPostsUseCase.fetchPostsCallCount = 0
        let nextPosts = [Post.mock(id: "11"), Post.mock(id: "12")]
        mockFetchPostsUseCase.resultsToReturn = [.success(nextPosts)]
        
        // When a post near the end appears (e.g., the 6th post in a list of 10, if threshold is -5)
        // Simulate the 6th post appearing
        let postNearEnd = viewModel.posts[5]
        
        // We need to wait for the async operation to complete
        let expectation = XCTestExpectation(description: "Load more posts completes")
        
        viewModel.$posts
            .dropFirst()
            .sink { newPosts in
                if newPosts.count == initialPosts.count + nextPosts.count {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
            
        viewModel.loadMorePostsIfNeeded(currentPost: postNearEnd)
        
        await fulfillment(of: [expectation], timeout: 1.0)
        
        // Then
        XCTAssertEqual(mockFetchPostsUseCase.fetchPostsCallCount, 1, "FetchPostsUseCase should have been called once for pagination.")
        XCTAssertEqual(mockFetchPostsUseCase.lastAfterToken, initialPosts.last?.id, "Pagination should use the last post's ID as after token.")
        XCTAssertEqual(viewModel.posts.count, initialPosts.count + nextPosts.count, "ViewModel should contain all posts after pagination.")
    }
    
    func testLoadMorePostsIfNeeded_DoesNotLoadIfNotNeeded() async throws {
        // Given initial posts
        let initialPosts = [Post.mock(id: "1"), Post.mock(id: "2"), Post.mock(id: "3"), Post.mock(id: "4"), Post.mock(id: "5"), Post.mock(id: "6"), Post.mock(id: "7"), Post.mock(id: "8"), Post.mock(id: "9"), Post.mock(id: "10")]
        mockFetchPostsUseCase.resultsToReturn = [.success(initialPosts)]
        await viewModel.loadPosts()
        
        mockFetchPostsUseCase.fetchPostsCallCount = 0
        
        // When a post far from the end appears (e.g., the 1st post)
        let postFarFromEnd = viewModel.posts.first!
        viewModel.loadMorePostsIfNeeded(currentPost: postFarFromEnd)
        
        // Then
        XCTAssertEqual(mockFetchPostsUseCase.fetchPostsCallCount, 0, "FetchPostsUseCase should not be called.")
        XCTAssertEqual(viewModel.posts.count, initialPosts.count, "Posts count should remain unchanged.")
    }
}

// Helper mock Post
extension Post {
    static var mock1: Post {
        Post(id: "mock1", title: "Mock Post 1", author: "author1", subreddit: "test", num_comments: 10, thumbnail: "", created_utc: Date().timeIntervalSince1970, url: "")
    }
    static var mock2: Post {
        Post(id: "mock2", title: "Mock Post 2", author: "author2", subreddit: "test", num_comments: 20, thumbnail: "", created_utc: Date().timeIntervalSince1970, url: "")
    }
    
    static func mock(id: String) -> Post {
        Post(id: id, title: "Mock Post \(id)", author: "author\(id)", subreddit: "test", num_comments: Int.random(in: 10...100), thumbnail: "https://example.com/thumb\(id).jpg", created_utc: Date().timeIntervalSince1970 - Double(Int.random(in: 0...100000)), url: "https://example.com/post/\(id)")
    }
}
