//
//  PostDetailView.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import SwiftUI
import SDWebImageSwiftUI

struct PostDetailView: View {
    @StateObject var viewModel: PostDetailViewModel
    
    init(post: Post) {
        _viewModel = StateObject(wrappedValue: PostDetailViewModel(post: post))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                Text(viewModel.post.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .lineLimit(nil)
                    .padding(.bottom, 5)
                    .accessibilityAddTraits(.isHeader)

                HStack {
                    Text("r/\(viewModel.post.subreddit)")
                        .font(.title2)
                        .foregroundColor(.primaryColor)
                    Text("• u/\(viewModel.post.author)")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Posted in subreddit \(viewModel.post.subreddit) by user \(viewModel.post.author)")

                if viewModel.post.isThumbnailAvailable, let url = URL(string: viewModel.post.thumbnail) {
                    WebImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .cornerRadius(10)
                            .accessibilityLabel("Post image: \(viewModel.post.title)")
                    } placeholder: {
                        Image(systemName: "photo.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, minHeight: 200)
                            .background(Color.appBackground)
                            .cornerRadius(10)
                            .accessibilityLabel("No image available for post: \(viewModel.post.title)")
                    }
                    .indicator(.activity)
                    .transition(.fade(duration: 0.5))
                } else {
                    Image(systemName: "photo.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, minHeight: 200)
                        .background(Color.appBackground)
                        .cornerRadius(10)
                        .accessibilityLabel("No image available for post: \(viewModel.post.title)")
                }
                
                Group {
                    HStack {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.title3)
                            .foregroundColor(.secondaryColor)
                        Text("\(viewModel.post.num_comments) comments")
                            .font(.title3)
                            .foregroundColor(.primaryText)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(viewModel.post.num_comments) comments")
                    HStack {
                        Image(systemName: "clock.fill")
                            .font(.title3)
                            .foregroundStyle(.text)
                        Text(viewModel.post.formattedDate)
                            .font(.title3)
                            .foregroundColor(.primaryText)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Posted \(viewModel.post.formattedDate)")
                }
                .padding(.top, 5)

                if let url = viewModel.post.url, let postURL = URL(string: url) {
                    Link(destination: postURL) {
                        Label("View Original Post", systemImage: "safari.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.accentColor)
                            .cornerRadius(10)
                    }
                    .accessibilityLabel("Open original post on Reddit")
                    .accessibilityHint("Opens the post in an external browser.")
                    .padding(.vertical, 10)
                }
            }
            .background(Color.appBackground.ignoresSafeArea())
            .padding()
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Post Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PostDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            PostDetailView(post: Post.mock)
        }
    }
}

extension Post {
    static var mock: Post {
        Post(id: "mock123",
             title: "This is a Mock Post Title for Previewing the Detail View",
             author: "mock_user",
             subreddit: "swiftuidev",
             num_comments: 123,
             thumbnail: "https://via.placeholder.com/150",
             created_utc: Date().timeIntervalSince1970 - (24 * 60 * 60),
             url: "https://www.reddit.com/r/swiftuidev/comments/mock_post_id/mock_post_title/")
    }
}
