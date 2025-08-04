//
//  random_image_persistApp.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import SwiftUI

@main
struct random_image_persistApp: App {
    
    @State var cache: LocalCacheRepository = LocalCacheRepository()
    
    var body: some Scene {
        WindowGroup {
            ContentView(cache: cache)
        }
    }
}
