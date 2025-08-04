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
    var repository: any ImageRepository
    
    var cacheRepository: any CacheRepository
    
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
        
    }
    
    func fetchCachedImage(_ key: String) async throws -> ImageModel {
        guard let data = cacheRepository.retrieveData(for: key) else {
            throw RepositoryError.decodingError
        }
        
        let dto = try JSONDecoder().decode(CachedImageDTO.self, from: data)
        
        guard let imageModel = ImageModel(
            author: dto.author,
            imageUrl: UUID().uuidString,
            data: dto.image
        ) else {
            throw RepositoryError.transformingError
        }
        
        return imageModel
    }
}

class CachedImageService: ImageService {
    var repository: any ImageRepository
    
    var cacheRepository: any CacheRepository
    
    init(repository: any ImageRepository, cacheRepository: any CacheRepository) {
        self.repository = repository
        self.cacheRepository = cacheRepository
    }
    
    func fetchImages() async throws -> [ImageModel] {
        let t  = try cacheRepository.allKeys.map {
            try fetchCachedImage($0)
        }
        
        return t
    }
    
    func saveImage(image: ImageModel) async throws {
        do {
            let data = try await RemoteSingleImageRepository(url: image.imageUrl).fetchImage()
            try cacheRepository.save(image: CachedImageDTO(author: image.author, image: data), key: image.imageUrl)
        } catch {
            print("ImageService::saveImage - Error saving image: \(error)")
            throw error
        }
    }
    
    func removeFromCache(image: ImageModel) async throws {
        try cacheRepository.delete(for: image.imageUrl)
    }
    
    private func fetchCachedImage(_ key: String) throws -> ImageModel {
        guard let data = cacheRepository.retrieveData(for: key) else {
            throw RepositoryError.decodingError
        }
        
        let dto = try JSONDecoder().decode(CachedImageDTO.self, from: data)
        
        guard let imageModel = ImageModel(
            author: dto.author,
            imageUrl: key,
            data: dto.image
        ) else {
            throw RepositoryError.transformingError
        }
        
        return imageModel
    }
}
