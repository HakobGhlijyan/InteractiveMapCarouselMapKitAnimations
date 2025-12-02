//
//  MapsView.swift
//  InteractiveMapCarouselMapKitAnimations
//
//  Created by Hakob Ghlijyan on 11/30/25.
//

import SwiftUI
import MapKit

struct MapsView: View {
    // View Properties
    var userRegion: MKCoordinateRegion
    var userCoordinates: CLLocationCoordinate2D
    var lookupText: String
    var limit: Int
    // Environment Properties
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    // For animated Camera Updates
    @State private var cameraPosition: MapCameraPosition
    @State private var places: [Place] = []
    
    init(userRegion: MKCoordinateRegion, userCoordinates: CLLocationCoordinate2D, lookupText: String, limit: Int = 10) {
        self.userRegion = userRegion
        self.userCoordinates = userCoordinates
        self.lookupText = lookupText
        self.limit = limit
        self._cameraPosition = State(initialValue: .region(userRegion))
    }
        
    var body: some View {
        NavigationStack {
            Map(position: $cameraPosition)
                //Overlaying a Dark Background until the places is being fetched!
                .overlay { LoadingOverlay() }
                //Bottom Carousel using SafeAreaInset, So that the Map Legal Link will be visible
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    GeometryReader {
                        let size = $0.size
                        BottomCarousel(size)
                        
                        //Placeholder Card until the places is loading...
                        if places.isEmpty {
                            BottomCarouselCardView(nil, redacted: true)
                                .padding(.horizontal)
                                .frame(width: size.width, height: size.height)
                        }
                        
                    }
                    .frame(height: 200)
                }
                .navigationTitle("Starbucks Places")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(id: "close", placement: .topBarLeading) {
                        if #available(iOS 26, *) {
                            Button(role: .close) {
                                dismiss()
                            }
                        } else {
                            Button("Close", systemImage: "xmark", role: .destructive) {
                                dismiss()
                            }
                        }
                    }
                }
        }
        .onAppear {
            guard places.isEmpty else { return }
            fetchPlaces()
        }
    }
    
    @ViewBuilder func LoadingOverlay() -> some View {
        Rectangle()
            .fill(.black.opacity(places.isEmpty ? 0.35 : 0))
            .ignoresSafeArea()
    }
    //or
//    var LoadingOverlay: some View {
//        Rectangle()
//            .fill(.black.opacity(places.isEmpty ? 0.35 : 0))
//            .ignoresSafeArea()
//    }
    
    @ViewBuilder func BottomCarousel(_ size: CGSize) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(places) { place in
                    BottomCarouselCardView(place)
                        .padding(.horizontal)
                        .frame(width: size.width, height: size.height)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .scrollTargetBehavior(.paging)
    }
    
    @ViewBuilder func BottomCarouselCardView(_ place: Place?, redacted: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let place {
                Text(place.name)
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text(place.address)
                    .lineLimit(2)
                
                if let phoneNumber = place.phoneNumber, let url = URL(string: "tel: \(phoneNumber)") {
                    Link(destination: url) {
                        Text("Phone Number: **\(phoneNumber)**")
                    }
                    .font(.caption)
                    .foregroundStyle(.gray)
                    
                }
                Spacer(minLength: 0)
                Button {
                
                } label: {
                    Text("Learn More")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .buttonBorderShape(.capsule)
            } else {
                //Placeholder
                Group {
                    Text("Placeholder name")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Some random address here, for a placeholder reason, Thanks!")
                        .lineLimit(2)

                    Text("Some Phone Number Here")
                        .font(.caption)
                        .foregroundStyle(.gray)
                    
                    Spacer(minLength: 0)

                    Button {
                    
                    } label: {
                        Text("Learn More")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .buttonBorderShape(.capsule)
                    .disabled(true)
                }
                .redacted(reason: redacted ? .placeholder : .invalidated)
            }
        }
        .padding()
        //Applying custom modifier
        .optionalGlassEffect(colorScheme)
    }
    
    //Fetching Lookup Places
    private func fetchPlaces() {
        Task {
            let request = MKLocalSearch.Request()
            request.region = userRegion
            request.naturalLanguageQuery = lookupText
            
            let search = MKLocalSearch(request: request)
            if let items = try? await search.start().mapItems {
                //Converting mapItems into Place
                let places = items.compactMap { item in
                    let name = item.name ?? "Unknown"
                    var coordinates: CLLocationCoordinate2D
                    
                    if #available(iOS 26, *) {
                        coordinates = item.location.coordinate
                    } else {
                        coordinates = item.placemark.coordinate
                    }
                    
                    return Place(name: name, coordinates: coordinates, mapItem: item)
                }
                .prefix(limit)
                .compactMap({ $0 })
                
                //Animation
                withAnimation(animation) { self.places = places }
            }
        }
    }
    
    var animation: Animation { .smooth(duration: 0.45, extraBounce: 0) }
}

#Preview {
    MapsView(
        userRegion: .applePark,
        userCoordinates: MKCoordinateRegion.applePark.center,
        lookupText: "Starbucks",
        limit: 3
    )
}

//#warning("сообщение")
//#error("сообщение")

//16.00
