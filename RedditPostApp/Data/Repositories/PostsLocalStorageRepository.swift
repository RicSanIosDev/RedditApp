//
//  PostsLocalStorageRepository.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine

protocol PostsLocalStorageRepository {
    func savePostsToLocalStorage(posts: [Post]) -> AnyPublisher<Void, Error>
    func fetchPostsFromLocalStorage() -> AnyPublisher<[Post], Error>
}
