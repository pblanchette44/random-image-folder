//
//  ImageListViewModel.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//
import Foundation
import SwiftUI

protocol ImageListProvider: ObservableObject {
    @MainActor var images: [ImageModel] { get }
}

protocol ImageListFetcher {
    func fetchImages() async
}

protocol CacheHandler {
    @MainActor func cacheHandler(_ model: ImageModel) async
}

protocol LoadingViewManager: ObservableObject {
    @MainActor var loadingState: LoadingViewState { get }
}

enum LoadingViewState {
    case initial
    case loading
    case loaded
}

@MainActor class RemoteImageListViewModel: ObservableObject, ImageListProvider, ImageListFetcher, LoadingViewManager, CacheHandler {
    @Published var images: [ImageModel] = []
    @Published var loadingState: LoadingViewState = .initial
    
    var imageService: any ImageService
    
    init(imageService: any ImageService) {
        self.imageService = imageService
    }
    
    func fetchImages() async {
        do {
            self.loadingState = .loading
            self.images = try await imageService.fetchImages()

        } catch {
            self.images = []
        }
        self.loadingState = .loaded
    }
    
    func cacheHandler(_ model: ImageModel) async {
        do {
            self.loadingState = .loading
            try await imageService.saveImage(image: model)
        } catch {
            print("RemoteImageListViewModel::cacheHandler::_error during image data write")
        }
        self.loadingState = .loaded
    }
}

@MainActor class CacheableImageListViewModel: ObservableObject, ImageListProvider, ImageListFetcher, CacheHandler, LoadingViewManager {
    @Published var images: [ImageModel] = []
    @Published var loadingState: LoadingViewState = .initial
    
    var imageService: any ImageService
    
    init(imageService: any ImageService) {
        self.imageService = imageService
    }
    
    func fetchImages() async {
        do {
            self.loadingState = .loading
            self.images = try await imageService.fetchImages()
        } catch {
            self.images = []
        }
        self.loadingState = .loaded
    }

    func cacheHandler(_ model: ImageModel) async {
        do {
            self.loadingState = .loading
            try await imageService.removeFromCache(image: model)
            self.images = try await imageService.fetchImages()
        } catch {
            print("CacheableImageListViewModel::cacheHandler::_error during image data delete")
        }
        self.loadingState = .loaded
    }
}

@MainActor class MockedRemoteImageListViewModel: ObservableObject, ImageListProvider, ImageListFetcher, CacheHandler, LoadingViewManager {
    @Published var images: [ImageModel] = []
    @Published var loadingState: LoadingViewState = .initial
    
    var imageService: any ImageService
    
    init(imageService: any ImageService) {
        self.imageService = imageService
    }
    
    func fetchImages() async {
        do {
            self.loadingState = .loading
            self.images = try await imageService.fetchImages()
        } catch {
            self.images = []
        }
        self.loadingState = .loaded
    }

    func cacheHandler(_ model: ImageModel) async {
        // Doesn't do much because we're using this for testing
    }
}
