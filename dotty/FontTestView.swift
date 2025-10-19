//
//  FontTestView.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI

/// TEMPORARY TEST VIEW - Shows if custom fonts are loading
/// Replace ContentView with this in dottyApp.swift to test fonts
struct FontTestView: View {
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 40) {
                // Test 1: Side by side comparison
                VStack(spacing: 20) {
                    Text("SYSTEM FONT")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.red)

                    Text("CUSTOM FONT")
                        .font(.custom("GeneralSans-Bold", size: 40))
                        .foregroundColor(.green)

                    Text("These should look DIFFERENT ↑")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Divider()

                // Test 2: Regular weight
                VStack(spacing: 20) {
                    Text("System Regular: The quick brown fox")
                        .font(.system(size: 24, weight: .regular))

                    Text("GeneralSans Regular: The quick brown fox")
                        .font(.custom("GeneralSans-Regular", size: 24))
                        .foregroundColor(.blue)
                }

                Divider()

                // Test 3: All available GeneralSans fonts
                VStack(alignment: .leading, spacing: 8) {
                    Text("If these all look the same, fonts are NOT loaded:")
                        .font(.caption)
                        .foregroundColor(.gray)

                    testFont("GeneralSans-Light", text: "Light")
                    testFont("GeneralSans-Regular", text: "Regular")
                    testFont("GeneralSans-Medium", text: "Medium")
                    testFont("GeneralSans-Semibold", text: "Semibold")
                    testFont("GeneralSans-Bold", text: "Bold")
                }

                Spacer()

                // Status indicator
                statusView
            }
            .padding()
        }
        .onAppear {
            checkFonts()
        }
    }

    private func testFont(_ fontName: String, text: String) -> some View {
        Text("\(text): ABCDEFG 12345")
            .font(.custom(fontName, size: 20))
    }

    private var statusView: some View {
        VStack(spacing: 12) {
            if UIFont.fontNames(forFamilyName: "General Sans").isEmpty {
                Text("❌ FONTS NOT LOADED")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(12)

                Text("Check Xcode target membership!")
                    .font(.caption)
            } else {
                Text("✅ FONTS ARE LOADED")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
            }
        }
    }

    private func checkFonts() {
        print("\n========================================")
        print("🔍 FONT CHECK")
        print("========================================")

        let generalSansFonts = UIFont.fontNames(forFamilyName: "General Sans")

        if generalSansFonts.isEmpty {
            print("❌ GeneralSans fonts NOT FOUND")
            print("\nTO FIX:")
            print("1. In Xcode, select the 'dotty' folder in left panel")
            print("2. Right-click → Add Files to 'dotty'")
            print("3. Select the Fonts folder")
            print("4. Check 'Copy items if needed'")
            print("5. Check 'dotty' target")
            print("6. Clean Build (Cmd+Shift+K) and rebuild")
        } else {
            print("✅ GeneralSans fonts LOADED:")
            generalSansFonts.forEach { print("   - \($0)") }
        }

        print("\nAll font families:")
        UIFont.familyNames.sorted().forEach { family in
            print("- \(family)")
        }

        print("========================================\n")
    }
}

#Preview {
    FontTestView()
}
