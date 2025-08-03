//
//  ImageListViewModel.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//
import Foundation
import SwiftUI

protocol ImageListFetcher {
    func fetchImages() async
}

public class MockedImageListViewModel: ObservableObject, ImageListProvider {
    @Published var images: [ImageModel] = [
        .init(author: "Alice Anderson", imageUrl: URL(string: "https://picsum.photos/id/0/5000/3333"))
    ].compactMap({$0})
}

@MainActor
public class ImageListViewModel: ObservableObject, ImageListProvider, ImageListFetcher {
    @Published var images: [ImageModel] = []
    
    var imageService: any ImageService
    
    init(imageService: any ImageService) {
        self.imageService = imageService
    }
    
    func fetchImages() async {
        do {
            self.images = try await imageService.fetchImages()
        } catch {
            self.images = []
        }
    }
}
