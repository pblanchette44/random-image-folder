//
//  ServiceCommon.swift
//  meal-app
//
//  Created by Philippe Blanchette on 2025-05-09.
//

import Foundation

protocol CancellableRequet {
    associatedtype Output
    mutating func start(_ operation: @escaping () async throws -> Output)
    mutating func cancel()
    func value() async throws -> Output
}

struct CancellableServiceRequest<Output>: CancellableRequet {
    private var task: Task<Output, Error>?
    typealias Output = Output
    
    mutating func start(_ operation: @escaping () async throws -> Output) {
        cancel()
        task = Task {
            try Task.checkCancellation()
            return try await operation()
        }
    }
    
    mutating func cancel() {
        task?.cancel()
    }
    
    func value() async throws -> Output {
        guard let task = task else {
            throw RequestError.noRequest
        }
        
        return try await task.value
    }
    
    enum RequestError: Error {
        case noRequest
    }
}
