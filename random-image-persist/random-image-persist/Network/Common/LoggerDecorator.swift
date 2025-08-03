//
//  LoggerDecorator.swift
//  meal-app
//
//  Created by Philippe Blanchette on 2025-05-09.
//

import Foundation

protocol LoggerDecorator {
    func log(message: String)
}

extension LoggerDecorator {
    func log(message: String) {
        print("\(Self.self): \(message)")
    }
}
