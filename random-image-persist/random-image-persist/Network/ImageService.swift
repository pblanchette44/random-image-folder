//
//  ImageService.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//
import Foundation

protocol ImageService {
    func fetchImages() async throws -> [ImageModel]
    func saveImage(image: ImageModel) async throws
    func removeFromCache(image: ImageModel) async throws
}

class RemoteImageService: ImageService {
    private var repository: any ImageRepository
    private var cacheRepository: any CacheRepository
    
    init(repository: any ImageRepository, cacheRepository: any CacheRepository) {
        self.repository = repository
        self.cacheRepository = cacheRepository
    }
    
    func fetchImages() async throws -> [ImageModel] {
        try await repository.fetchImages()
    }
    
    func saveImage(image: ImageModel) async throws {
        let data = try await RemoteSingleImageRepository(url: image.imageUrl).fetchImage()
        try cacheRepository.save(image: CachedImageDTO(author: image.author, image: data), key: image.imageUrl)
    }
    
    func removeFromCache(image: ImageModel) async throws {
        // unimplemented here
    }
}

class CachedImageService: ImageService {

    private var cacheRepository: any CacheRepository
    
    init(cacheRepository: any CacheRepository) {
        self.cacheRepository = cacheRepository
    }
    
    func fetchImages() async throws -> [ImageModel] {
        let t  = try cacheRepository.allKeys.map {
            try fetchCachedImage($0)
        }
        
        return t
    }
    
    func saveImage(image: ImageModel) async throws {
        // unimplemented
    }
    
    func removeFromCache(image: ImageModel) async throws {
        try cacheRepository.delete(for: image.imageUrl)
    }
    
    private func fetchCachedImage(_ key: String) throws -> ImageModel {
        guard let data = cacheRepository.retrieveData(for: key) else {
            throw RepositoryError.decodingError
        }
        
        let dto = try JSONDecoder().decode(CachedImageDTO.self, from: data)
        
        return ImageModel(
            author: dto.author,
            imageUrl: key,
            data: dto.image
        )
    }
}

enum TestError: Error {
    case TestError
}

class MockedImageServiceError: ImageService {
    
    func fetchImages() async throws -> [ImageModel] {
        throw TestError.TestError
    }
    
    func saveImage(image: ImageModel) async throws {
        throw TestError.TestError
    }
    
    func removeFromCache(image: ImageModel) async throws {
        throw TestError.TestError
    }
    
}
