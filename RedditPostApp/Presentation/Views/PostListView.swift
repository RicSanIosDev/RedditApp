//
//  PostListView.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import SwiftUI

struct PostListView: View {
    @StateObject var viewModel: PostListViewModel
    
    let onSelectPost: (Post) -> Void
    
    init(viewModel: PostListViewModel, onSelectPost: @escaping (Post) -> Void) {
            _viewModel = StateObject(wrappedValue: viewModel)
            self.onSelectPost = onSelectPost
        }

    var body: some View {
           
                List {
                    ForEach(viewModel.posts) { post in
                        PostRow(post: post)
                            .onAppear {
                                viewModel.loadMorePostsIfNeeded(currentPost: post)
                            }
                            .onTapGesture {
                                onSelectPost(post)
                            }
                    }

                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else if let errorMessage = viewModel.errorMessage {
                        if viewModel.posts.isEmpty {
                            ErrorView(message: errorMessage) {
                                Task { @MainActor in
                                    await viewModel.retryLoadPosts()
                                }
                            }
                        } else {
                            Text("Error: \(errorMessage)")
                                .foregroundColor(.red)
                                .padding()
                        }
                    }
                }
                .navigationTitle("Reddit Top Posts")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Refresh") {
                            Task { @MainActor in
                                await viewModel.loadPosts(isRefresh: true)
                            }
                        }
                        .accessibilityLabel("Refresh List")
                        .tint(.accent)
                    }
                }
                .onAppear {
                    if viewModel.posts.isEmpty {
                        Task { @MainActor in
                            await viewModel.loadPosts()
                        }
                    }
                }
                .navigationDestination(for: Post.self) { post in
                    PostDetailView(post: post)
                }
                .background(Color.appBackground.ignoresSafeArea())
            }
        }

    struct ErrorView: View {
        let message: String
        let retryAction: () -> Void
        
        var body: some View {
            VStack {
                Text(message)
                    .foregroundColor(.accentColor)
                    .multilineTextAlignment(.center)
                    .padding()
                Button("Retry") {
                    retryAction()
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding()
        }
    }
