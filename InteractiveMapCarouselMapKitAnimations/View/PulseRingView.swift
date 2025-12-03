//
//  PulseRingView.swift
//  InteractiveMapCarouselMapKitAnimations
//
//  Created by Hakob Ghlijyan on 12/3/25.
//

import SwiftUI

struct PulseRingView: View {
    var tint: Color
    var size: CGFloat
    //View Properties
    @State private var animate: [Bool] = [false, false, false]
    @State private var showView: Bool = false
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        ZStack {
            if showView {
                //Ring View
                ZStack {
                    RingView(index: 0)
                    RingView(index: 1)
                    RingView(index: 2)
                }
            }
        }
        .onChange(of: scenePhase, initial: true) { oldValue, newValue in
            //Hiding Animation View when the scene is not active
            showView = newValue != .background
            if showView { start() } else { reset() }
        }
        .onAppear {
            showView = true
            start()
        }
        .onDisappear {
            reset()
            showView = false
        }
        .frame(width: size, height: size)
    }
    
    @ViewBuilder private func RingView(index: Int) -> some View {
        Circle()
            .tint(tint)
            .opacity(animate[index] ? 0 : 0.4)
            .scaleEffect(animate[index] ? 2 : 0)
    }
    
    private func start() {
        //start animation
        for index in 0..<animate.count {
            let delay = Double(index) * 0.2
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: false).delay(delay)) {
                animate[index] = true
            }
        }
    }
    
    private func reset() {
        //stop animation
        animate = [false, false, false]
    }
}

#Preview {
    PulseRingView(tint: .primary, size: 100)
}
