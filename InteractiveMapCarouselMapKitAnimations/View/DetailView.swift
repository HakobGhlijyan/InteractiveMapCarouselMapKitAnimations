//
//  DetailView.swift
//  InteractiveMapCarouselMapKitAnimations
//
//  Created by Hakob Ghlijyan on 12/3/25.
//

import SwiftUI

struct DetailView: View {
    let place: Place
    
    var body: some View {
        VStack {
            Text("This is a detail view")
            Text("\(place.name)")
        }
        .presentationDetents([.medium])
    }
}
