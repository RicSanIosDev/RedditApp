//
//  RedditService.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine
import Alamofire

protocol RedditServiceProtocol {
    func fetchTopPosts(after: String?) -> AnyPublisher<ListingData, RedditError>
}

class RedditService: RedditServiceProtocol {
    
    private let baseURL = "https://www.reddit.com/top.json"
    
    func fetchTopPosts(after: String? = nil) -> AnyPublisher<ListingData, RedditError> {
        
        var parameters: [String: Any] = ["limit": 25]
        if let after = after {
            parameters["after"] = after
        }
        
        return AF.request(baseURL, parameters: parameters)
            .validate()
            .publishDecodable(type: RedditListingResponse.self)
            .tryMap { response -> ListingData in
                if let error = response.error {
                    if let afError = error.asAFError, afError.isSessionTaskError {
                        throw RedditError.networkError
                    } else if let statusCode = response.response?.statusCode, (400...599).contains(statusCode) {
                        throw RedditError.apiError(statusCode)
                    }
                    throw RedditError.networkError
                }
                
                guard let value = response.value else {
                    throw RedditError.decodingFailed
                }
                
                return value.data
            }
            .mapError { error in
                return (error as? RedditError) ?? RedditError.decodingFailed
            }
            .eraseToAnyPublisher()
    }
}
