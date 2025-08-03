//
//  RepositoryCommon.swift
//  meal-app
//
//  Created by Philippe Blanchette on 2025-05-08.
//

import Foundation

/*
    This is a set of protocols that can be composed at will by any class that acts as a
    Data repository
 
    usually these protocol serve as a kind of private implementation, because they are generic
    
    for example, MealDBRepository does implement all of them, but also implements an additional
    protocol which serves as it's public interface.
 */
enum RepositoryError: Error {
    case requestBuildingError
    case parsingError
    case networkError
    case decodingError
    case transformingError
}

protocol RemoteRepository {
    
    func request() throws -> URLRequest
    var encodedParameters: [URLQueryItem] { get }
    var url: String { get }
    
    func fetchData() async throws -> Data
    
    associatedtype DTO: Decodable
    func decode(data: Data) throws -> DTO
}

protocol Cacheable {
    associatedtype Output
    func save(_ value: Output)
    func load() -> Output?
    func clear()
}

protocol StaticCacheable: Cacheable {
    static var cache: [String: Self.Output] { get set }
    func cacheKey() -> String
}

extension StaticCacheable {
    func save(_ value: Output) {
        Self.cache[self.cacheKey()] = value
    }
    
    func load() -> Output? {
        Self.cache[self.cacheKey()]
    }
    
    func clear() {
        Self.cache.removeAll()
    }
}

extension StaticCacheable where Self: LoggerDecorator {
    func load() -> Output? {
        self.log(message: "Obtained \(self.cacheKey()) from cache.")
        return Self.cache[self.cacheKey()]
    }
}


protocol DTOMapper {
    associatedtype T
    associatedtype V
    func transform(dto: T) throws -> V
}
