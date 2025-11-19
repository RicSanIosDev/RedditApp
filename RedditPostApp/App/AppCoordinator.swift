//
//  AppCoordinator.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import SwiftUI
import CoreData
import Combine

class AppCoordinator: ObservableObject {
    @Published var path = NavigationPath()
    
    private var postListViewModel: PostListViewModel
    private let persistenceController: PersistenceController
    
    init() {
        self.persistenceController = PersistenceController.shared
        
        let redditService = RedditService()
        let apiRepository = RedditPostsAPIRepository(redditService: redditService)
        let localRepository = CoreDataPostsRepository(context: persistenceController.container.viewContext)
        
        let fetchPostsUseCase = FetchPostsUseCase(apiRepository: apiRepository, localRepository: localRepository)
        
        self.postListViewModel = PostListViewModel(fetchPostsUseCase: fetchPostsUseCase)
    }
    
    @ViewBuilder
    func build() -> some View {
        PostListView(viewModel: postListViewModel, onSelectPost: showPostDetail)
    }
    
    func showPostDetail(post: Post) {
        path.append(post)
    }
}
