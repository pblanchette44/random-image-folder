//
//  ContentView.swift
//  random-image-persist
//
//  Created by Philippe Blanchette on 2025-08-03.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject var viewModel: MockedImageListViewModel = MockedImageListViewModel()
    
    var body: some View {
        VStack {
            ImageListView(viewModel: viewModel)
            Spacer()
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
