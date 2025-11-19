//
//  RedditPostEntity.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import CoreData

extension RedditPostEntity {
    func update(from post: Post) {
        self.id = post.id
        self.title = post.title
        self.author = post.author
        self.subreddit = post.subreddit
        self.numComments = Int64(post.num_comments)
        self.thumbnail = post.thumbnail
        self.createdUtc = post.created_utc
        self.url = post.url
    }
    
    static func createOrUpdate(from post: Post, in context: NSManagedObjectContext) -> RedditPostEntity {
        let fetchRequest: NSFetchRequest<RedditPostEntity> = RedditPostEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", post.id)

        if let existing = try? context.fetch(fetchRequest).first {
            existing.update(from: post)
            return existing
        } else {
            let newEntity = RedditPostEntity(context: context)
            newEntity.update(from: post)
            return newEntity
        }
    }
}
