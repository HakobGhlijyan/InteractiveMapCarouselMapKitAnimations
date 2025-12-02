//
//  MKCoordinateRegion+Ext.swift
//  InteractiveMapCarouselMapKitAnimations
//
//  Created by Hakob Ghlijyan on 11/30/25.
//

import SwiftUI
import MapKit

extension MKCoordinateRegion {
    static var applePark: Self {
        Self(
            center: CLLocationCoordinate2D(latitude: 37.334606, longitude: -122.009102),
            latitudinalMeters: 250000,
            longitudinalMeters: 250000
        )
    }
}

extension MKCoordinateRegion {
    static var applePark1000: MKCoordinateRegion {
        let center = CLLocationCoordinate2D(latitude: 37.334606, longitude: -122.009102)
        return .init(center: center, latitudinalMeters: 1000, longitudinalMeters: 1000)
    }
}
