//
//  Font+Custom.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI
import UIKit

/// Extension providing custom fonts that match iOS text styles.
///
/// Supports two font families:
/// - GeneralSans (default)
/// - OpenDyslexic (dyslexic-friendly)
///
/// All fonts support Dynamic Type for accessibility.
extension Font {

    // MARK: - Font Selection Helper

    private static func fontName(weight: String) -> String {
        if FontPreference.shared.selectedFont == .dyslexic {
            // Map GeneralSans weights to OpenDyslexic
            switch weight {
            case "Bold":
                return "OpenDyslexic-Bold"
            case "Semibold", "Medium":
                return "OpenDyslexic-Bold" // OpenDyslexic doesn't have semibold/medium
            case "Regular", "Light", "Extralight":
                return "OpenDyslexic-Regular"
            default:
                return "OpenDyslexic-Regular"
            }
        }
        return "GeneralSans-\(weight)"
    }

    // MARK: - Large Title (34pt)

    static var customLargeTitle: Font {
        .custom(fontName(weight: "Bold"),
                size: UIFont.preferredFont(forTextStyle: .largeTitle).pointSize,
                relativeTo: .largeTitle)
    }

    // MARK: - Title 1 (28pt)

    static var customTitle: Font {
        .custom(fontName(weight: "Semibold"),
                size: UIFont.preferredFont(forTextStyle: .title1).pointSize,
                relativeTo: .title)
    }

    static var customTitle1: Font {
        .custom(fontName(weight: "Semibold"),
                size: UIFont.preferredFont(forTextStyle: .title1).pointSize,
                relativeTo: .title)
    }

    // MARK: - Title 2 (22pt)

    static var customTitle2: Font {
        .custom(fontName(weight: "Semibold"),
                size: UIFont.preferredFont(forTextStyle: .title2).pointSize,
                relativeTo: .title2)
    }

    // MARK: - Title 3 (20pt)

    static var customTitle3: Font {
        .custom(fontName(weight: "Medium"),
                size: UIFont.preferredFont(forTextStyle: .title3).pointSize,
                relativeTo: .title3)
    }

    // MARK: - Headline (17pt Semibold)

    static var customHeadline: Font {
        .custom(fontName(weight: "Semibold"),
                size: UIFont.preferredFont(forTextStyle: .headline).pointSize,
                relativeTo: .headline)
    }

    // MARK: - Body (17pt Regular)

    static var customBody: Font {
        .custom(fontName(weight: "Regular"),
                size: UIFont.preferredFont(forTextStyle: .body).pointSize,
                relativeTo: .body)
    }

    // MARK: - Callout (16pt)

    static var customCallout: Font {
        .custom(fontName(weight: "Regular"),
                size: UIFont.preferredFont(forTextStyle: .callout).pointSize,
                relativeTo: .callout)
    }

    // MARK: - Subheadline (15pt)

    static var customSubheadline: Font {
        .custom(fontName(weight: "Regular"),
                size: UIFont.preferredFont(forTextStyle: .subheadline).pointSize,
                relativeTo: .subheadline)
    }

    // MARK: - Footnote (13pt)

    static var customFootnote: Font {
        .custom(fontName(weight: "Regular"),
                size: UIFont.preferredFont(forTextStyle: .footnote).pointSize,
                relativeTo: .footnote)
    }

    // MARK: - Caption 1 (12pt)

    static var customCaption: Font {
        .custom(fontName(weight: "Regular"),
                size: UIFont.preferredFont(forTextStyle: .caption1).pointSize,
                relativeTo: .caption)
    }

    static var customCaption1: Font {
        .custom(fontName(weight: "Regular"),
                size: UIFont.preferredFont(forTextStyle: .caption1).pointSize,
                relativeTo: .caption)
    }

    // MARK: - Caption 2 (11pt)

    static var customCaption2: Font {
        .custom(fontName(weight: "Regular"),
                size: UIFont.preferredFont(forTextStyle: .caption2).pointSize,
                relativeTo: .caption2)
    }
}

// MARK: - View Extension for Easy Application

extension View {
    /// Applies GeneralSans font family to all text in this view hierarchy.
    ///
    /// This modifier maps standard font sizes to GeneralSans weights:
    /// - Regular for body, callout, subheadline, footnote, captions
    /// - Medium for title3
    /// - Semibold for title, title1, title2, headline
    /// - Bold for largeTitle
    ///
    /// Usage:
    /// ```swift
    /// ContentView()
    ///     .withCustomFont()
    /// ```
    func withCustomFont() -> some View {
        self
            .font(.customBody) // Default font for all text
    }
}
