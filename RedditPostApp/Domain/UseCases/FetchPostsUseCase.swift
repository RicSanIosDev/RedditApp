//
//  FetchPostsUseCase.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine
import CoreData

protocol FetchPostsUseCaseType {
    func execute(after: String?) -> AnyPublisher<[Post], Error>
}

class FetchPostsUseCase: FetchPostsUseCaseType {
    private let apiRepository: PostsAPIRepository
    private let localRepository: PostsLocalStorageRepository
    
    init(
        apiRepository: PostsAPIRepository,
        localRepository: PostsLocalStorageRepository
    ) {
        self.apiRepository = apiRepository
        self.localRepository = localRepository
    }
    
    func execute(after: String?) -> AnyPublisher<[Post], Error> {
        return apiRepository.fetchPosts(after: after)
            .flatMap { [weak self] apiPosts -> AnyPublisher<[Post], Error> in
                guard let self = self else {
                    return Fail(error: RedditError.custom(
                        "FetchPostsUseCase deallocated"
                    )).eraseToAnyPublisher()
                }
                
                return self.localRepository.savePostsToLocalStorage(posts: apiPosts)
                    .map { apiPosts }
                    .eraseToAnyPublisher()
            }
            .catch { [weak self] error -> AnyPublisher<[Post], Error> in
                guard let self = self else {
                    return Fail(error: RedditError.custom(
                        "FetchPostsUseCase deallocated during error handling"
                    )).eraseToAnyPublisher()
                }
                print("API fetch or local save failed: \(error.localizedDescription). Trying to load from local storage...")
                return self.localRepository.fetchPostsFromLocalStorage()
                    .flatMap { localPosts -> AnyPublisher<[Post], Error> in
                        if localPosts.isEmpty {
                            return Fail(error: RedditError.custom(
                                "No posts available, even from cache. API error: \(error.localizedDescription)"
                            ))
                            .eraseToAnyPublisher()
                        } else {
                            return Just(localPosts)
                                .setFailureType(to: Error.self)
                                .eraseToAnyPublisher()
                        }
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}
