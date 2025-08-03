//
//  ImageListView.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import Foundation
import SwiftUI

struct ImageListView<ViewModel: ImageListProvider & ImageListFetcher>: View {
    
    @ObservedObject var viewModel: ViewModel
    
    var body: some View {
        ScrollView {
            VStack() {
                ForEach(viewModel.images, id: \.id, content: { imageModel in
                    ImageCell(model: imageModel)
                })
            }
            .task {
                await viewModel.fetchImages()
            }
        }
    }
    
    struct ImageCell: View {
        
        var model: ImageModel
        
        var body: some View {
            HStack {
                AsyncImage(url: model.imageUrl) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 100, height: 100)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipped()
                    case .failure(let error):
                        Color.gray
                            .frame(width: 100, height: 100)
                    @unknown default:
                        EmptyView()
                    }
                }
                
                Spacer()
                
                Text(model.author)
            }
        }
    }
}

#Preview {
    ContentView()
}

struct ImageModel: Identifiable {
    let author: String
    let imageUrl: URL
    var id: String {
        author+imageUrl.absoluteString
    }
    
    init?(author: String, imageUrl: URL?) {
        
        guard let imageUrl else {
            return nil
        }
        
        self.author = author
        self.imageUrl = imageUrl
    }
}

protocol ImageListProvider: ObservableObject {
    @MainActor var images: [ImageModel] { get }
}
