//
//  PostsAPIRepository.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine

protocol PostsAPIRepository {
    func fetchPosts(after: String?) -> AnyPublisher<[Post], Error>
}
