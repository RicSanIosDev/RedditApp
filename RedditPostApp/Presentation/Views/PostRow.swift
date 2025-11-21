//
//  PostRow.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import SwiftUI
import SDWebImageSwiftUI

struct PostRow: View {
    let post: Post

    var body: some View {
        HStack(alignment: .top) {
            if post.isThumbnailAvailable, let url = URL(string: post.thumbnail) {
                WebImage(url: url, isAnimating: .constant(true)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .accessibilityLabel("Post image: \(post.title)")
                } placeholder: {
                    Image(systemName: "photo.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.gray)
                        .frame(width: 50, height: 50)
                        .accessibilityLabel("No image available for post: \(post.title)")
                }
                .indicator(.activity)
                .padding(.trailing, 8)
            } else {
                Image(systemName: "photo.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .foregroundColor(.gray)
                    .padding(.trailing, 8)
                    .accessibilityLabel("No image available for post: \(post.title)")
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(post.title)
                    .font(.headline)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)

                HStack {
                    Text("r/\(post.subreddit)")
                        .font(.subheadline)
                        .foregroundColor(.primaryColor)

                    Text("• u/\(post.author)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Posted in subreddit \(post.subreddit) by user \(post.author)")

                HStack {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.caption)
                        .foregroundColor(.secondaryColor)
                    
                    Text("\(post.num_comments) comments")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("\(post.num_comments) comentarios")

                    Spacer()

                    Text(post.formattedDate)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Posted \(post.formattedDate)")
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Preview
struct PostRow_Previews: PreviewProvider {
    static var previews: some View {
        let examplePost = Post(
            id: "t3_example",
            title: "Exploring the Wonders of SwiftUI and Reddit APIs on iOS",
            author: "swift_dev",
            subreddit: "iosdev",
            num_comments: 123,
            thumbnail: "https://b.thumbs.redditmedia.com/s_1-z-1_s.jpg",
            created_utc: Date().timeIntervalSince1970 - 3600 * 24 * 3,
            url: "https://example.com/post"
        )
        PostRow(post: examplePost)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
