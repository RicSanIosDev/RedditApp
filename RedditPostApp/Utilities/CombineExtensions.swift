//
//  CombineExtensions.swift
//  RedditPostApp
//
//  Created by Ricardo on 19/11/25.
//

import Foundation
import Combine

extension AnyPublisher {
    func await() async throws -> Output {
        try await withCheckedThrowingContinuation { continuation in
            var cancellable: AnyCancellable?
            cancellable = sink { completion in
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
                cancellable?.cancel()
            } receiveValue: { value in
                continuation.resume(returning: value)
            }
        }
    }
}
