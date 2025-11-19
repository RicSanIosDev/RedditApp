//
//  Theme.swift
//  RedditPostApp
//
//  Created by Ricardo on 18/11/25.
//

import SwiftUI

enum DesignSystem {
    enum ColorPalette {
        static let primaryText = Color("textColor")
        static let accent = Color("accentColor")
        static let appBackground = Color("backgroundColor")
        static let primaryColor = Color("PrimaryColor")
        static let secondaryColor = Color("SecondaryColor")
    }
}

extension Color {
    static let primaryText = DesignSystem.ColorPalette.primaryText
    static let accentColor = DesignSystem.ColorPalette.accent
    static let appBackground = DesignSystem.ColorPalette.appBackground
    static let primaryColor = DesignSystem.ColorPalette.primaryColor
    static let secondaryColor = DesignSystem.ColorPalette.secondaryColor
}
