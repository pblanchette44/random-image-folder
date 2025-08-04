//
//  ContentView.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import SwiftUI

struct ContentView: View {
    
    init(cache: LocalCacheRepository) {
        self._viewModel = StateObject(wrappedValue: RemoteImageListViewModel(
            imageService: RemoteImageService(
                repository: PicSumRepository(),
                cacheRepository: cache
            )
            )
        )
        
        self._localViewModel = StateObject(wrappedValue: CacheableImageListViewModel(
            imageService:
                CachedImageService(
                    cacheRepository: cache
                )
            )
        )
    }
    
    @StateObject var viewModel: RemoteImageListViewModel
    
    @StateObject var localViewModel: CacheableImageListViewModel
    
    var body: some View {
        TabView {
            VStack {
                ImageListView(viewModel: viewModel)
                Spacer()
            }
            .tabItem {
                Label("Remote", systemImage: "photo")
            }

            VStack {
                ImageListView(viewModel: localViewModel)
                Spacer()
            }
            .tabItem {
                Label("Local", systemImage: "folder")
            }
            
        }
        .padding()
    }
}
