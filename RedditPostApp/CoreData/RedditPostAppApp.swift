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
    @StateObject var appCoordinator = AppCoordinator()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $appCoordinator.path) {
                appCoordinator.build()
            }
        }
    }
}
