//
//  SettingsView.swift
//  dotty
//
//  Created by Gareth Richards on 2025-10-19.
//

import SwiftUI

/// Minimal settings view for app configuration
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var fontPreference = FontPreference.shared

    var body: some View {
        NavigationStack {
            List {
                // Font selection section
                Section {
                    ForEach(FontChoice.allCases) { choice in
                        fontChoiceRow(choice)
                    }
                } header: {
                    Text("Font")
                        .font(.customCaption)
                        .foregroundStyle(.secondary)
                        .textCase(nil)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))

                // Preview section
                Section {
                    previewText
                } header: {
                    Text("Preview")
                        .font(.customCaption)
                        .foregroundStyle(.secondary)
                        .textCase(nil)
                }
                .listRowInsets(EdgeInsets(top: 16, leading: 20, bottom: 16, trailing: 20))
            }
            .listStyle(.plain)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.customBody)
                    .foregroundStyle(.primary)
                }
            }
        }
    }

    // MARK: - Font Choice Row

    private func fontChoiceRow(_ choice: FontChoice) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                fontPreference.selectedFont = choice
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(choice.displayName)
                        .font(.customBody)
                        .foregroundStyle(.primary)

                    Text(choice.description)
                        .font(.customCaption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if fontPreference.selectedFont == choice {
                    Image(systemName: "checkmark")
                        .font(.customBody)
                        .foregroundStyle(.blue)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Preview Text

    private var previewText: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("The quick brown fox")
                .font(.customTitle2)

            Text("Jumps over the lazy dog. ABCDEFG 12345")
                .font(.customBody)

            Text("Pack my box with five dozen liquor jugs.")
                .font(.customCaption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
}
