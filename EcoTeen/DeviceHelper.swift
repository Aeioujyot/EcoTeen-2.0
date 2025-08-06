//
//  DeviceHelper.swift
//  EcoTeen
//
//  Helper utilities for device-specific UI scaling
//

import SwiftUI

extension View {
    /// Scales the font size for iPad
    func scaledFont(_ style: Font.TextStyle, iPad iPadScale: CGFloat = 1.3) -> some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            switch style {
            case .largeTitle:
                return self.font(.system(size: 34 * iPadScale, weight: .bold))
            case .title:
                return self.font(.system(size: 28 * iPadScale, weight: .bold))
            case .title2:
                return self.font(.system(size: 22 * iPadScale, weight: .semibold))
            case .title3:
                return self.font(.system(size: 20 * iPadScale, weight: .semibold))
            case .headline:
                return self.font(.system(size: 17 * iPadScale, weight: .semibold))
            case .body:
                return self.font(.system(size: 17 * iPadScale, weight: .regular))
            case .callout:
                return self.font(.system(size: 16 * iPadScale, weight: .regular))
            case .subheadline:
                return self.font(.system(size: 15 * iPadScale, weight: .regular))
            case .footnote:
                return self.font(.system(size: 13 * iPadScale, weight: .regular))
            case .caption:
                return self.font(.system(size: 12 * iPadScale, weight: .regular))
            case .caption2:
                return self.font(.system(size: 11 * iPadScale, weight: .regular))
            default:
                return self.font(.body)
            }
        } else {
            return self.font(.body)
        }
    }
    
    /// Scales padding for iPad
    func scaledPadding(_ edges: Edge.Set = .all, _ length: CGFloat? = nil, iPad iPadScale: CGFloat = 1.5) -> some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            return self.padding(edges, length == nil ? nil : length! * iPadScale)
        } else {
            return self.padding(edges, length)
        }
    }
    
    /// Scales frame dimensions for iPad
    func scaledFrame(width: CGFloat? = nil, height: CGFloat? = nil, iPad iPadScale: CGFloat = 1.5) -> some View {
        if UIDevice.current.userInterfaceIdiom == .pad {
            return self.frame(
                width: width == nil ? nil : width! * iPadScale,
                height: height == nil ? nil : height! * iPadScale
            )
        } else {
            return self.frame(width: width, height: height)
        }
    }
}

struct DeviceScale {
    static let isPad = UIDevice.current.userInterfaceIdiom == .pad
    
    // Text scaling
    static let textScale: CGFloat = isPad ? 1.3 : 1.0
    
    // UI element scaling
    static let uiScale: CGFloat = isPad ? 1.5 : 1.0
    static let buttonScale: CGFloat = isPad ? 1.4 : 1.0
    static let iconScale: CGFloat = isPad ? 1.5 : 1.0
    static let spacingScale: CGFloat = isPad ? 1.5 : 1.0
    
    // Specific sizes
    static let largeTitleSize: CGFloat = isPad ? 44 : 34
    static let titleSize: CGFloat = isPad ? 36 : 28
    static let headlineSize: CGFloat = isPad ? 22 : 17
    static let bodySize: CGFloat = isPad ? 22 : 17
    static let captionSize: CGFloat = isPad ? 16 : 12
    
    // Icon sizes
    static let smallIconSize: CGFloat = isPad ? 30 : 20
    static let mediumIconSize: CGFloat = isPad ? 45 : 30
    static let largeIconSize: CGFloat = isPad ? 120 : 80
    
    // Padding values
    static let smallPadding: CGFloat = isPad ? 12 : 8
    static let mediumPadding: CGFloat = isPad ? 20 : 15
    static let largePadding: CGFloat = isPad ? 30 : 20
}