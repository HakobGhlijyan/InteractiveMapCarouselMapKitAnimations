//
//  ContentView.swift
//  InteractiveMapCarouselMapKitAnimations
//
//  Created by Hakob Ghlijyan on 11/30/25.
//

import SwiftUI

struct ContentView: View {
    @State private var showView: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                Button {
                    showView.toggle()
                } label: {
                    Label("Open Maps", systemImage: "map.fill")
                }
            }
            .navigationTitle("Map Carousel")
            .fullScreenCover(isPresented: $showView) { /*MapsView()*/ }
        }
    }
}

#Preview {
    ContentView()
}
