//
//  Extension+RemoteRepository.swift
//  meal-app
//
//  Created by Philippe Blanchette on 2025-05-09.
//

import Foundation

extension RemoteRepository {
    
    func request() throws -> URLRequest {
        
        var urlComponents = URLComponents(string: self.url)
        urlComponents?.queryItems = encodedParameters
        
        guard let url = urlComponents?.url else {
            throw RepositoryError.requestBuildingError
        }
        
        return URLRequest(url: url)
    }
    
    func fetchData() async throws -> Data {
        do {
            let request = try self.request()
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                throw RepositoryError.networkError
            }
            
            return data
        } catch {
            throw RepositoryError.networkError
        }
    }
    
    func decode(data: Data) throws -> Self.DTO {
        do {
            return try JSONDecoder().decode(Self.DTO.self, from: data)
        } catch {
            throw RepositoryError.decodingError
        }
    }
}

extension RemoteRepository where Self: LoggerDecorator {
    
    func fetchData() async throws -> Data {
        let start = Date()
        defer {
            self.log(message: "time elapse:: \(start.timeIntervalSince(Date()))")
        }
        do {
            let request = try self.request()
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                throw RepositoryError.networkError
            }
            
            return data
        } catch {
            log(message: "error: \(error.localizedDescription)")
            throw RepositoryError.networkError
        }
    }
}
