//
//  PostModel.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import CoreData

struct Post: Encodable, Identifiable, @nonisolated Decodable, Hashable {
    
    let id: String
    let title: String
    let author: String
    let subreddit: String
    let num_comments: Int
    let thumbnail: String
    let created_utc: Double
    let url: String?
    
    private enum CodingKeys: String, CodingKey {
        case id = "name"
        case title, author, subreddit, num_comments, thumbnail, created_utc, url
    }
    
    var formattedDate: String {
        let date = Date(timeIntervalSince1970: created_utc)
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yy"
        return formatter.string(from: date)
    }
    
    var isThumbnailAvailable: Bool {
        return thumbnail != "self" &&
        thumbnail != "default" &&
        !thumbnail.isEmpty &&
        URL(string: thumbnail) != nil
    }
}

// MARK: - Post <-> RedditPostEntity Mappers

extension Post {
    init?(entity: RedditPostEntity) {
        guard let id = entity.id,
              let title = entity.title,
              let author = entity.author,
              let subreddit = entity.subreddit,
              let thumbnail = entity.thumbnail,
              let url = entity.url
        else { return nil }
        
        self.id = id
        self.title = title
        self.author = author
        self.subreddit = subreddit
        self.num_comments = Int(entity.numComments)
        self.thumbnail = thumbnail
        self.created_utc = entity.createdUtc
        self.url = url
    }
}



