//
//  FontDebugHelper.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI
import UIKit

/// Helper to verify custom fonts are loaded correctly
struct FontDebugHelper {

    /// Print all available font families and their fonts to console
    static func printAvailableFonts() {
        print("\n========== AVAILABLE FONTS ==========")
        for family in UIFont.familyNames.sorted() {
            print("Family: \(family)")
            for name in UIFont.fontNames(forFamilyName: family) {
                print("  - \(name)")
            }
        }
        print("=====================================\n")
    }

    /// Check if GeneralSans fonts are loaded
    static func verifyGeneralSans() -> Bool {
        let generalSansFonts = UIFont.fontNames(forFamilyName: "General Sans")
        let isLoaded = !generalSansFonts.isEmpty

        if isLoaded {
            print("✅ GeneralSans fonts loaded successfully:")
            generalSansFonts.forEach { print("  - \(String(describing: $0))") }
        } else {
            print("❌ GeneralSans fonts NOT loaded")
            print("Check:")
            print("1. Fonts are added to Xcode project")
            print("2. Target membership is checked for 'dotty'")
            print("3. Info.plist has UIAppFonts array")
        }

        return isLoaded
    }
}

// MARK: - Font Preview View

/// Debug view to visually verify all custom fonts are working
struct FontPreviewView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Font Verification")
                    .font(.largeTitle)
                    .padding(.bottom, 10)

                Divider()

                fontSample(title: "Large Title", font: .customLargeTitle, text: "The quick brown fox")
                fontSample(title: "Title", font: .customTitle, text: "The quick brown fox")
                fontSample(title: "Title 2", font: .customTitle2, text: "The quick brown fox")
                fontSample(title: "Title 3", font: .customTitle3, text: "The quick brown fox")
                fontSample(title: "Headline", font: .customHeadline, text: "The quick brown fox")
                fontSample(title: "Body", font: .customBody, text: "The quick brown fox jumps over the lazy dog")
                fontSample(title: "Callout", font: .customCallout, text: "The quick brown fox")
                fontSample(title: "Subheadline", font: .customSubheadline, text: "The quick brown fox")
                fontSample(title: "Footnote", font: .customFootnote, text: "The quick brown fox")
                fontSample(title: "Caption", font: .customCaption, text: "The quick brown fox")
                fontSample(title: "Caption 2", font: .customCaption2, text: "The quick brown fox")

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("System Default (for comparison)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("The quick brown fox")
                        .font(.system(.body))
                }
                .padding()
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(8)
            }
            .padding()
        }
        .onAppear {
            FontDebugHelper.printAvailableFonts()
            _ = FontDebugHelper.verifyGeneralSans()
        }
    }

    private func fontSample(title: String, font: Font, text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(text)
                .font(font)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

// MARK: - Preview

#Preview {
    FontPreviewView()
}
