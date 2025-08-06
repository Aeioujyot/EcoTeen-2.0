//
//  SplashScreenView.swift
//  EcoTeen
//
//  Simple splash screen implementation
//

import SwiftUI

struct SplashScreenView: View {
    @State private var logoOpacity: Double = 0.0
    @State private var logoScale: CGFloat = 0.8
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            // Background adapts to color scheme
            (colorScheme == .dark ? Color(red: 0.4, green: 0.2, blue: 0.6) : Color(red: 0.6, green: 0.9, blue: 0.6))
                .ignoresSafeArea()
            
            VStack {
                // Logo with smooth animations
                Image("SplashLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 150, height: 150)
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
            }
        }
        .onAppear {
            // Smooth fade-in and scale animation
            withAnimation(.easeOut(duration: 0.8)) {
                logoOpacity = 1.0
                logoScale = 1.0
            }
        }
    }
}

struct SplashScreenView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            SplashScreenView()
                .preferredColorScheme(.light)
                .previewDisplayName("Light Mode")
            
            SplashScreenView()
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}