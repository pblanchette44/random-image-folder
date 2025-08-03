//
//  ImageListViewModel.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//
import Foundation
import SwiftUI

public class MockedImageListViewModel: ObservableObject, ImageListProvider {
    @Published var images: [ImageModel] = [
        .init(author: "Alice Anderson", imageUrl: URL(string: "https://picsum.photos/id/0/5000/3333"))
    ].compactMap({$0})
}


