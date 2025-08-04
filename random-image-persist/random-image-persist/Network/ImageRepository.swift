//
//  ImageRepository.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import Foundation

protocol ImageRepository {
    func fetchImages() async throws -> [ImageModel]
}

protocol SingleImageRepository {
    func fetchImage() async throws -> Data
}

struct PicSumDTO: Decodable {
    
    var id: String
    var author: String
    var width: Int
    var height: Int
    var url: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case author
        case width
        case height
        case url = "download_url"
    }
}

class PicSumRepository: ImageRepository, RemoteRepository {
    typealias DTO = [PicSumDTO]
    typealias Output = PicSumDTO
    var encodedParameters: [URLQueryItem]
    var url: String

    init() {
        self.url = "https://picsum.photos/v2/list"
        self.encodedParameters = []
    }
    
    func fetchImages() async throws -> [ImageModel] {
        let data = try await fetchData()
        let dto = try decode(data: data)
        
        let out = dto.compactMap({ dto in
            ImageModel(author: dto.author, imageUrl: URL(string:dto.url))
        })
        
        return out
    }
}

class RemoteSingleImageRepository: SingleImageRepository, RemoteRepository {

    init(url: URL) {
        self.url = url.absoluteString
        self.encodedParameters = []
    }
    
    func fetchImage() async throws -> Data {
        return try await fetchData()
    }
    
    typealias DTO = Data
    
    var encodedParameters: [URLQueryItem]
    
    var url: String

}
