//
//  RedditError.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation

enum RedditError: Error, LocalizedError {
    case invalidURL
    case decodingFailed
    case networkError
    case apiError(Int)
    case custom(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The API URL is invalid."
        case .decodingFailed: return "Failed to decode the data."
        case .networkError: return "The Internet connection appears to be offline."
        case .apiError(let code): return "Server error (\(code)). Please try again later."
        case .custom(let message): return message
        }
    }
}
