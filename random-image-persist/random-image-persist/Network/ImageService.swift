//
//  ImageService.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

protocol ImageService {
    func fetchImages() async throws -> [ImageModel]
}

class RemoteImageService: ImageService {
    
    var repository: any ImageRepository
    
    init(repository: any ImageRepository) {
        self.repository = repository
    }
    
    func fetchImages() async throws -> [ImageModel] {
        try await repository.fetchImages()
    }
    
}
