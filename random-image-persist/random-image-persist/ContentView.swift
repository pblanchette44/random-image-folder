//
//  ContentView.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import SwiftUI

struct ContentView: View {
    
    init(cache: LocalCacheRepository) {
        self._viewModel = StateObject(wrappedValue: ImageListViewModel(
            imageService: RemoteImageService(
                repository: PicSumRepository(),
                cacheRepository: cache
            )
            )
        )
        
        self._localViewModel = StateObject(wrappedValue: ImageListViewModel(
            imageService:
                CachedImageService(
                    repository: PicSumRepository(),
                    cacheRepository: cache
                )
            )
        )
    }
    
    @StateObject var viewModel: ImageListViewModel
    
    @StateObject var localViewModel: ImageListViewModel
    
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
