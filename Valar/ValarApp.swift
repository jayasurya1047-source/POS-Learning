//
//  ValarApp.swift
//  Valar
//
//  Created by Jayasurya G on 16/02/26.
//

import SwiftUI
import CoreData

@main
struct ValarApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
