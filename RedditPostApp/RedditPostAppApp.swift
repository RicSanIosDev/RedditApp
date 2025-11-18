//
//  RedditPostAppApp.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import SwiftUI
import CoreData

@main
struct RedditPostAppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
