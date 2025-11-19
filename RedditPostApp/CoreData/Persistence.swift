//
//  Persistence.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import CoreData

class PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    private init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "RedditPostApp")
        
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Error al cargar Core Data: \(error), \(error.userInfo)")
            }
        })
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    var viewContext: NSManagedObjectContext {
        return container.viewContext
    }
    
    // MARK: - Métodos de Persistencia para Reddit Posts
    
    func savePosts(posts: [Post]) {
        let context = container.newBackgroundContext()
        context.perform {
            for post in posts {
                _ = RedditPostEntity.createOrUpdate(from: post, in: context)
            }
            
            self.deleteOldPosts(currentPostIDs: posts.map { $0.id }, in: context)

            if context.hasChanges {
                do {
                    try context.save()
                    print("Posts guardados correctamente en Core Data.")
                } catch {
                    print("Error al guardar en Core Data: \(error)")
                }
            }
        }
    }
    
    func loadPosts() -> [Post] {
        let request: NSFetchRequest<RedditPostEntity> = RedditPostEntity.fetchRequest()
        
        do {
            let entities = try viewContext.fetch(request)
            let posts = entities.compactMap { Post(entity: $0) }
            return posts
        } catch {
            print("Error al cargar posts desde Core Data: \(error)")
            return []
        }
    }
    
    private func deleteOldPosts(currentPostIDs: [String], in context: NSManagedObjectContext) {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = RedditPostEntity.fetchRequest()
        
        fetchRequest.predicate = NSPredicate(format: "NOT (id IN %@)", currentPostIDs)
        
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(deleteRequest)
        } catch {
            print("Error al eliminar posts viejos de Core Data: \(error)")
        }
    }
    
    func deleteAllPosts() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = RedditPostEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try viewContext.execute(deleteRequest)
            try viewContext.save()
            print("Todos los posts eliminados de Core Data.")
        } catch {
            print("Error al eliminar todos los posts de Core Data: \(error)")
        }
    }
}
