//
//  ImageRepository.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import Foundation

protocol ImageRepository {
    func fetchImages() async throws -> [ImageDto]
    associatedtype ImageDto: Decodable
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
    typealias ImageDto = PicSumDTO
    
    var encodedParameters: [URLQueryItem]
    var url: String

    init() {
        self.url = "https://picsum.photos/v2/list"
        self.encodedParameters = []
    }
    
    func fetchImages() async throws -> [PicSumDTO] {
        let data = try await fetchData()
        let dto = try decode(data: data)

        return dto
    }

}
