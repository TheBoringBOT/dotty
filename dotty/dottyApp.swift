//
//  dottyApp.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-18.
//

import SwiftUI
import SwiftData
import CoreData
import CloudKit

@main
struct dottyApp: App {
    var sharedModelContainer: ModelContainer = {
        // MARK: - CloudKit Configuration
        // Container ID: iCloud.dev.garethrichards.dotty
        // CloudKit sync is currently DISABLED (.none) for local development
        // To enable sync:
        // 1. Ensure iCloud capability is enabled with container iCloud.dev.garethrichards.dotty
        // 2. Ensure Background Modes capability has "Remote notifications" enabled
        // 3. Uncomment the DEBUG initialization block below
        // 4. Change cloudKitDatabase from .none to .private("iCloud.dev.garethrichards.dotty")
        // 5. Run once in DEBUG to initialize CloudKit schema

        let config = ModelConfiguration()

        // COMMENTED OUT: CloudKit schema initialization
        // Uncomment when ready to enable CloudKit sync
        /*
        #if DEBUG
        // Initialize CloudKit schema in DEBUG builds only
        // This creates the CloudKit schema on the server for development/testing
        // Run this once, then you can comment it out again
        do {
            try autoreleasepool {
                let desc = NSPersistentStoreDescription(url: config.url)

                // Configure CloudKit container with correct identifier
                let opts = NSPersistentCloudKitContainerOptions(
                    containerIdentifier: "iCloud.dev.garethrichards.dotty"
                )
                desc.cloudKitContainerOptions = opts

                // Load the store synchronously to ensure it completes before schema initialization
                desc.shouldAddStoreAsynchronously = false

                if let mom = NSManagedObjectModel.makeManagedObjectModel(for: [Todo.self]) {
                    let container = NSPersistentCloudKitContainer(
                        name: "Dotty",
                        managedObjectModel: mom
                    )
                    container.persistentStoreDescriptions = [desc]

                    container.loadPersistentStores { _, err in
                        if let err {
                            print("⚠️ CloudKit schema initialization failed: \(err.localizedDescription)")
                            return
                        }
                    }

                    // Initialize the CloudKit schema
                    try container.initializeCloudKitSchema()

                    // Remove and unload the store before creating SwiftData container
                    if let store = container.persistentStoreCoordinator.persistentStores.first {
                        try container.persistentStoreCoordinator.remove(store)
                    }

                    print("✅ CloudKit schema initialized successfully")
                }
            }
        } catch {
            print("⚠️ CloudKit schema initialization error: \(error.localizedDescription)")
        }
        #endif
        */

        // Create SwiftData ModelContainer
        do {
            // CloudKit sync is DISABLED for now (using .none)
            // Change to .private("iCloud.dev.garethrichards.dotty") when ready to enable sync
            let modelConfig = ModelConfiguration(
                cloudKitDatabase: .none
            )

            return try ModelContainer(
                for: Todo.self,
                configurations: modelConfig
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error.localizedDescription)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .applyCustomFont() // Apply GeneralSans font app-wide
        }
        .modelContainer(sharedModelContainer)
    }
}
