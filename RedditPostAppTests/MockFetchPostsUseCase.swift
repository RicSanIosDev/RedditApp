//
//  MockFetchPostsUseCase.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine
@testable import RedditPostApp

// MARK: - Mock FetchPostsUseCaseType

class MockFetchPostsUseCase: FetchPostsUseCaseType {
    var resultsToReturn: [Result<[Post], RedditError>] = []
    var fetchPostsCallCount = 0
    var lastAfterToken: String?
    
    func execute(after: String?) -> AnyPublisher<[Post], Error> {
        fetchPostsCallCount += 1
        lastAfterToken = after
        
        let currentResult: Result<[Post], RedditError>
        if !resultsToReturn.isEmpty {
            currentResult = resultsToReturn.removeFirst()
        } else {
            currentResult = .failure(RedditError.custom("Mock result not configured for call \(fetchPostsCallCount)"))
        }
        
        switch currentResult {
        case .success(let posts):
            return Just(posts)
                .setFailureType(to: Error.self)
                .delay(for: 0.01, scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        case .failure(let error):
            return Fail(error: error as Error)
                .delay(for: 0.01, scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
    }
}
