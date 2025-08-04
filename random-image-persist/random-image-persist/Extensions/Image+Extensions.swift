//
//  Image+Extensions.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import SwiftUI

extension Image {
    nonisolated func jpegData() async -> Data? {
        await ImageRenderer(content: self).uiImage?.jpegData(compressionQuality: 1.0)
    }
    
}
