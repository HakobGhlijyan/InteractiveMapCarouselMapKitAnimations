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
    @Namespace private var nameSpaceAnimation
    // For animated Camera Updates
    @State private var cameraPosition: MapCameraPosition
    @State private var places: [Place] = []
    @State private var selectedPlaceID: UUID?
    @State private var expendedItem: Place?
    
    init(userRegion: MKCoordinateRegion, userCoordinates: CLLocationCoordinate2D, lookupText: String, limit: Int = 10) {
        self.userRegion = userRegion
        self.userCoordinates = userCoordinates
        self.lookupText = lookupText
        self.limit = limit
        self._cameraPosition = State(initialValue: .region(userRegion))
    }
        
    var body: some View {
        NavigationStack {
            Map(position: $cameraPosition) {
                ForEach(places) { place in
                    Annotation(place.name, coordinate: place.coordinates) {
                        AnnotationView(place)
                    }
                }
            }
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
        .sheet(item: $expendedItem, onDismiss: {
            expendedItem = nil
        }, content: { place in
            DetailView(place: place)
                .navigationTransition(.zoom(sourceID: place.id, in: nameSpaceAnimation))
        })
        .onAppear {
            guard places.isEmpty else { return }
            fetchPlaces()
        }
    }
    
    @ViewBuilder func LoadingOverlay() -> some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial.opacity(places.isEmpty ? 1 : 0))
                .ignoresSafeArea()

            if places.isEmpty {
                ProgressView()
                    .padding()
                    .background(.regularMaterial, in: .circle)
            }
        }
    }
    //or
//    var LoadingOverlay: some View {
//        ZStack {
//            Rectangle()
//    //            .fill(.black.opacity(places.isEmpty ? 0.35 : 0))
//                .fill(.ultraThinMaterial.opacity(places.isEmpty ? 1 : 0))
//                .ignoresSafeArea()
//
//            if places.isEmpty {
//                ProgressView()
//                    .padding()
//                    .background(.regularMaterial, in: .circle)
//            }
//        }
//    }
    
    @ViewBuilder func BottomCarousel(_ size: CGSize) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(places) { place in
                    BottomCarouselCardView(place)
                        .padding(.horizontal)
                        .frame(width: size.width, height: size.height)
                        .matchedTransitionSource(id: place.id, in: nameSpaceAnimation)
                }
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .scrollTargetBehavior(.paging)
        //Use position for scroll to current place
        .scrollPosition(id: $selectedPlaceID, anchor: .center)
        .onChange(of: selectedPlaceID) { oldValue, newValue in
            guard let coordinates = places.first(where: { $0.id == newValue })?.coordinates else { return }
            withAnimation(animation) {
                cameraPosition = .camera(.init(centerCoordinate: coordinates, distance: 25000))
            }
        }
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
                    withAnimation(animation) {
                        expendedItem = place
                    }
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
                }
                .disabled(true)
                .redacted(reason: redacted ? .placeholder : .invalidated)
            }
        }
        .padding()
        //Applying custom modifier
        .optionalGlassEffect(colorScheme)
    }
    
    @ViewBuilder func AnnotationView(_ place: Place) -> some View {
        let selectedPlace = place.id == selectedPlaceID
        let size: CGFloat = selectedPlace ? 50 : 20
        
        Image(.starbucks)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size)
            .background(Circle().fill(.white).padding(-1))
            .animation(animation, value: selectedPlace)
            .background {
                if selectedPlace {
                    PulseRingView(tint: colorScheme == .dark ? .white : .gray, size: 50)
                }
            }
            .contentShape(.rect)
            .onTapGesture {
                withAnimation(animation) {
                    selectedPlaceID = place.id
                }
            }
    }
    
    //Fetching Lookup Places
    private func fetchPlaces() {
        Task {
            let request = MKLocalSearch.Request()
            request.region = userRegion
            request.naturalLanguageQuery = lookupText
            
            let search = MKLocalSearch(request: request)
            if let items = try? await search.start().mapItems {
                //Add Optional Delay for any animation to get's completed, such a fullscreencover
                try? await Task.sleep(for: .seconds(0.5))
                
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
                withAnimation(animation) {
                    self.places = places
                    //Set first place position for init
                    selectedPlaceID = places.first?.id
                }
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
    )
    .preferredColorScheme(.dark)
}

//#warning("сообщение")
//#error("сообщение")
