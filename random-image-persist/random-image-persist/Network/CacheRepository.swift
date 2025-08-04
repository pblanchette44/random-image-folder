//
//  CacheRepository.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//
import Foundation

protocol CacheRepository {
    func save(image: CachedImageDTO, key: String) throws
    func delete(for key: String) throws
    func retrieveData(for key: String) -> Data?
    var allKeys: [String] { get }
}

struct CachedImageDTO: Codable {
    var author: String
    var image: Data
}

class LocalCacheRepository: CacheRepository {
    
    private let cacheDirectory: URL
    
    init() {
        let baseDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        self.cacheDirectory = baseDir.appendingPathComponent("ImageCache", isDirectory: true)

        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
    
    func save(image: CachedImageDTO, key: String) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(image)
        let fileURL = url(forKey: key)
        try data.write(to: fileURL)
    }
    
    func retrieveData(for key: String) -> Data? {
        let fileURL = url(forKey: key, withEncoding: false)
        do {
            return try Data(contentsOf: fileURL)
        } catch {
            return nil
        }
    }
    
    func delete(for key: String) throws {
        let fileURL = url(forKey: key, withEncoding: false)
        try FileManager.default.removeItem(at: fileURL)
    }
    
    internal func url(forKey key: String, withEncoding: Bool = true) -> URL {
        let safeFileName = withEncoding ? key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? UUID().uuidString : key
        return cacheDirectory.appendingPathComponent(safeFileName)
    }
    
    var allKeys: [String] {
        guard let files = try? FileManager.default.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil) else {
            return []
        }

        return files.map { $0.lastPathComponent }

    }
}
