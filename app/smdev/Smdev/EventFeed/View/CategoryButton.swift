//
//  CategoryButton.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import SwiftUI

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let accent: Color
    let background: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(isSelected ? Color.white : background.opacity(0.9))
                .foregroundColor(isSelected ? .black : .white)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 3)
        }
    }
}
