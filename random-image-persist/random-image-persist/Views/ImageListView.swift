//
//  ImageListView.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import Foundation
import SwiftUI

struct ImageListView<ViewModel: ImageListProvider & ImageListFetcher & CacheHandler & LoadingViewManager>: View {
    
    @ObservedObject var viewModel: ViewModel
    
    var body: some View {
        Group {
            switch viewModel.loadingState {
            case .initial, .loading:
                ProgressView()
            case .loaded:
                List(viewModel.images, id: \.id) { imageModel in
                    if imageModel.imageData != nil {
                        CachedImageCell(model: imageModel)?.swipeActions(edge: .trailing) {
                            Button("Remove", action: {
                                Task {
                                    await viewModel.cacheHandler(imageModel)
                                }
                            })
                        }
                    } else {
                        ImageCell(model: imageModel)?.swipeActions(edge: .trailing) {
                            Button("Save", action: {
                                Task {
                                    await viewModel.cacheHandler(imageModel)
                                }
                            })
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.fetchImages()
        }
    }
    
    struct ImageCell: View {
        var model: ImageModel
        
        private var imageUrl: URL
        
        init?(model: ImageModel) {
            
            guard let url = URL(string: model.imageUrl.description) else {
                return nil
            }
            
            self.imageUrl = url
            self.model = model
        }
        
        var body: some View {
            HStack {
                AsyncImage(url: self.imageUrl) { phase in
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
    
    struct CachedImageCell: View {
        var model: ImageModel
        
        init?(model: ImageModel) {
            
            guard let _ = model.imageData else {
                return nil
            }
            
            self.model = model
        }
        
        var body: some View {
            HStack {
                Image(uiImage: UIImage(data: model.imageData!)!)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipped()
                
                Spacer()
                
                Text(model.author)
            }
        }
    }
}

struct ImageModel: Identifiable {
    let author: String
    let imageUrl: String
    var imageData: Data? = nil
    
    var id: String {
        author+imageUrl
    }
    
    init?(author: String, imageUrl: String?) {
        
        guard let imageUrl else {
            return nil
        }
        
        self.author = author
        self.imageUrl = imageUrl
    }
    
    init?(author: String, imageUrl: String, data: Data) {
        self.author = author
        self.imageData = data
        self.imageUrl = imageUrl
    }
}

protocol ImageListProvider: ObservableObject {
    @MainActor var images: [ImageModel] { get }
}
