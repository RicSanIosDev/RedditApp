//
//  PostListViewModel.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine
import CoreData // Para interactuar con Core Data

class PostListViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private var afterToken: String?
    private var cancellables = Set<AnyCancellable>()
    
    private let fetchPostsUseCase: FetchPostsUseCaseType

    init(fetchPostsUseCase: FetchPostsUseCaseType) {
        self.fetchPostsUseCase = fetchPostsUseCase
    }
    
    // MARK: - Carga de Posts
    
        @MainActor
        func loadPosts(isRefresh: Bool = false) async {
            guard !isLoading else { return }
            isLoading = true
            errorMessage = nil
            
            if isRefresh {
                self.posts = []
                self.afterToken = nil
            }
            
            do {
                let fetchedPosts = try await fetchPostsUseCase.execute(after: afterToken,)
                    .map { newPosts -> [Post] in
                        
                        if let lastPost = newPosts.last {
                                                self.afterToken = lastPost.id
                                            } else if !newPosts.isEmpty {
                                                self.afterToken = newPosts.first?.id
                                            } else {
                                                self.afterToken = nil
                                            }
                        
                        let currentPostIDs = Set(self.posts.map { $0.id })
                        let uniqueNewPosts = newPosts.filter { !currentPostIDs.contains($0.id) }
                        return isRefresh ? uniqueNewPosts : self.posts + uniqueNewPosts
                    }
                    .first()
                    .eraseToAnyPublisher()
                    .await()
                
                self.posts = fetchedPosts
            } catch {
                self.errorMessage = error.localizedDescription
                print("DEBUG: Error in loadPosts (API): \(error.localizedDescription)")
                
                if self.posts.isEmpty {
                    await loadPostsFromLocalStorageIfEmpty()
                }
            }
            isLoading = false
        }
    
    @MainActor
        private func loadPostsFromLocalStorageIfEmpty() async {
            guard self.posts.isEmpty else { return }
            
            do {
                let localPosts = try await fetchPostsUseCase.execute(after: nil)
                    .map { $0 }
                    .first()
                    .eraseToAnyPublisher()
                    .await()
                
                self.errorMessage = nil
                self.posts = localPosts
            } catch {
                self.errorMessage = error.localizedDescription
                print("Final error after cache fallback: \(error.localizedDescription)")
            }
        }
    
    func loadMorePostsIfNeeded(currentPost post: Post) {
            guard !isLoading, afterToken != nil else { return }
        
        guard let currentIndex = posts.firstIndex(where: { $0.id == post.id }) else {
                return
            }
            
        let thresholdIndex = posts.index(posts.endIndex, offsetBy: -5, limitedBy: posts.startIndex) ?? posts.startIndex
                    
            
            if currentIndex >= thresholdIndex {
                Task { @MainActor in
                    await loadPosts()
                }
            }
        }
    
    func retryLoadPosts() async {
        await loadPosts(isRefresh: true)
    }
}
