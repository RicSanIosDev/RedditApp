//
//  CoreDataPostsRepository.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import Foundation
import Combine
import CoreData

class CoreDataPostsRepository: PostsLocalStorageRepository {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    
    func savePostsToLocalStorage(posts: [Post]) -> AnyPublisher<Void, Error> {
        return Future<Void, Error> { promise in
            self.context.perform {
                for post in posts {
                    let fetchRequest: NSFetchRequest<RedditPostEntity> = RedditPostEntity.fetchRequest()
                    fetchRequest.predicate = NSPredicate(format: "id == %@", post.id)
                    
                    do {
                        let existingEntities = try self.context.fetch(fetchRequest)
                        if let existingEntity = existingEntities.first {
                            existingEntity.title = post.title
                            existingEntity.author = post.author
                            existingEntity.subreddit = post.subreddit
                            existingEntity.numComments = Int64(post.num_comments)
                            existingEntity.thumbnail = post.thumbnail
                            existingEntity.createdUtc = post.created_utc
                            existingEntity.url = post.url
                        } else {
                            let newEntity = RedditPostEntity(context: self.context)
                            newEntity.id = post.id
                            newEntity.title = post.title
                            newEntity.author = post.author
                            newEntity.subreddit = post.subreddit
                            newEntity.numComments = Int64(post.num_comments)
                            newEntity.thumbnail = post.thumbnail
                            newEntity.createdUtc = post.created_utc
                            newEntity.url = post.url
                        }
                    } catch {
                        promise(.failure(error))
                        return
                    }
                }
                
                do {
                    if self.context.hasChanges {
                        try self.context.save()
                    }
                    promise(.success(()))
                } catch {
                    self.context.rollback()
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    func fetchPostsFromLocalStorage() -> AnyPublisher<[Post], Error> {
        return Future<[Post], Error> { promise in
            self.context.perform {
                let fetchRequest: NSFetchRequest<RedditPostEntity> = RedditPostEntity.fetchRequest()
                fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \RedditPostEntity.createdUtc, ascending: false)]
                
                do {
                    let entities = try self.context.fetch(fetchRequest)
                    let posts = entities.map { entity in
                        Post(id: entity.id ?? UUID().uuidString,
                             title: entity.title ?? "Unknown Title",
                             author: entity.author ?? "Unknown Author",
                             subreddit: entity.subreddit ?? "Unknown Subreddit",
                             num_comments: Int(entity.numComments),
                             thumbnail: entity.thumbnail ?? "",
                             created_utc: entity.createdUtc,
                             url: entity.url ?? ""
                        )
                    }
                    promise(.success(posts))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}


extension RedditPostEntity {
    convenience init(from post: Post, in context: NSManagedObjectContext) {
        self.init(context: context)
        self.update(from: post)
    }
}
