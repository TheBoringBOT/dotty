//
//  CustomFontModifier.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI

/// ViewModifier that applies GeneralSans font family app-wide by intercepting text rendering.
///
/// Unfortunately, SwiftUI doesn't provide a way to globally override system fonts.
/// This modifier provides the cleanest workaround by applying custom fonts
/// using the font(_:) modifier with our custom font extensions.
///
/// Usage:
/// ```swift
/// // In dottyApp.swift
/// ContentView()
///     .applyCustomFont()
/// ```
struct CustomFontModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            // Apply GeneralSans-Regular as the base font
            .font(.customBody)
    }
}

extension View {
    /// Applies GeneralSans font family throughout the view hierarchy.
    ///
    /// This sets GeneralSans-Regular as the default font for all text.
    /// Individual text views should use the custom font extensions:
    /// - `.font(.customBody)` - GeneralSans-Regular
    /// - `.font(.customTitle2)` - GeneralSans-Semibold
    /// - `.font(.customHeadline)` - GeneralSans-Semibold
    /// - `.font(.customCaption)` - GeneralSans-Regular
    ///
    /// NOTE: SwiftUI doesn't support truly overriding .body, .title, etc.
    /// This is the standard pattern for using custom fonts in SwiftUI.
    func applyCustomFont() -> some View {
        self.modifier(CustomFontModifier())
    }
}
