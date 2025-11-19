//
//  PostDetailViewModel.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine

class PostDetailViewModel: ObservableObject {
    @Published var post: Post
    
    init(post: Post) {
        self.post = post
    }
    
    var formattedDate: String {
        let date = Date(timeIntervalSince1970: post.created_utc)
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
