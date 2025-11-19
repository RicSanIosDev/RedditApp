//
//  RedditPostsRepository.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//


import Foundation
import Combine

class RedditPostsAPIRepository: PostsAPIRepository {
    private let redditService: RedditServiceProtocol
    
    init(redditService: RedditServiceProtocol) {
        self.redditService = redditService
    }
    
    func fetchPosts(after: String?) -> AnyPublisher<[Post], Error> {
        return redditService.fetchTopPosts(after: after)
            .map { response -> [Post] in
                response.children.map { $0.data }
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
}
