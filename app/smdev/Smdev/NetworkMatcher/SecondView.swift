//
//  SecondView.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import SwiftUI

/// Discovery screen mock that mirrors the provided Figma layout.
struct SecondView: View {
    @Environment(\.navigationCoordinator) var coordinator

    private enum Constants {
        static let cardCorner: CGFloat = 36
        static let horizontalPadding: CGFloat = 24
    }

    private let profileImage = URL(string: "https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=900")

    var body: some View {
        ZStack(alignment: .bottom) {
            Colors.discoveryBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, Constants.horizontalPadding)
                    .padding(.top, 12)

                Spacer(minLength: 16)

                profileCard
                    .padding(.horizontal, Constants.horizontalPadding)

                Spacer(minLength: 32)

                actionsRow
                    .padding(.horizontal, 12)
                    .padding(.bottom, 24)

            }
            .foregroundStyle(.white)
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack {
            HStack(spacing: 12) {
                Circle()
                    .fill(Colors.discoveryHeaderAvatarFill)
                    .frame(width: 56, height: 56)
                    .overlay(Image(systemName: "person.crop.circle.fill").resizable().scaledToFit().padding(8).foregroundStyle(Colors.discoveryBackground))

                Text("Discovery")
                    .font(.system(size: 30, weight: .bold))
            }

            Spacer()

            Button {
                coordinator?.push(DetailView())
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 22, weight: .bold))
                    .padding(12)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private var profileCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: Constants.cardCorner, style: .continuous)
                .fill(.white.opacity(0.06))
                .overlay(
                    AsyncImage(url: profileImage) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFit()
                        default:
                            Color.gray.opacity(0.3)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Constants.cardCorner, style: .continuous))
                )
                .frame(height: 750)
                .clipped()

            VStack(alignment: .leading, spacing: 16) {
                pill(label: "UX Summit 2024", icon: "ticket.fill")

                Spacer()

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("Sarah Jenkins")
                            .font(.system(size: 36, weight: .heavy))
                            .shadow(radius: 4)
                        Text("28")
                            .font(.system(size: 22, weight: .semibold))
                            .shadow(radius: 2)
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "briefcase.fill")
                        Text("Product Designer at Stripe")
                    }
                    .font(.system(size: 20, weight: .medium))
                    .shadow(radius: 2)

                    HStack(spacing: 8) {
                        Image(systemName: "person.3.fill")
                        Text("3 mutual connections")
                    }
                    .font(.system(size: 18, weight: .regular))
                    .shadow(radius: 2)

                    tags
                        .padding(.top, 6)
                }
            }
            .padding(24)
        }
    }

    private var tags: some View {
        FlowLayout(alignment: .leading, spacing: 10, runSpacing: 10) {
            ForEach(["#mentorship", "#hiring", "FinTech", "Design Systems"], id: \.self) { tag in
                Text(tag)
                    .font(.system(size: 17, weight: .semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.black.opacity(0.36))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(.white.opacity(0.35), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private var actionsRow: some View {
        HStack(spacing: 22) {
            actionButton(icon: "gobackward", foreground: .yellow.opacity(0.85), background: .white.opacity(0.08))
            actionButton(icon: "xmark", foreground: .red, background: .white.opacity(0.12), size: 66)
            actionButton(icon: "heart", foreground: Colors.discoveryBackground, background: Colors.discoveryAccentYellow, size: 90, glow: true)
            actionButton(icon: "star.fill", foreground: .purple.opacity(0.8), background: .white.opacity(0.12))
        }
    }
    
    // MARK: - Components

    private func pill(label: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(Colors.discoveryAccentYellow)
                .font(.system(size: 18, weight: .heavy))
            Text(label)
                .font(.system(size: 18, weight: .semibold))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.white.opacity(0.1))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.6), lineWidth: 1.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func actionButton(icon: String, foreground: Color, background: Color, size: CGFloat = 64, glow: Bool = false) -> some View {
        ZStack {
            if glow {
                Circle()
                    .fill(background.opacity(0.5))
                    .blur(radius: 18)
            }
            Circle()
                .fill(background)
                .frame(width: size, height: size)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: size * 0.38, weight: .bold))
                        .foregroundStyle(foreground)
                )
        }
    }

    private func tabItem(icon: String, label: String, isActive: Bool = false) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(isActive ? Colors.discoveryAccentYellow : .white.opacity(0.8))
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(isActive ? Colors.discoveryAccentYellow : .white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Simple flow layout for tag pills
private struct FlowLayout<Content: View>: View {
    let alignment: HorizontalAlignment
    let spacing: CGFloat
    let runSpacing: CGFloat
    let content: Content

    init(alignment: HorizontalAlignment = .leading, spacing: CGFloat = 8, runSpacing: CGFloat = 8, @ViewBuilder content: () -> Content) {
        self.alignment = alignment
        self.spacing = spacing
        self.runSpacing = runSpacing
        self.content = content()
    }

    var body: some View {
        GeometryReader { proxy in
            var width = CGFloat.zero
            var height = CGFloat.zero

            ZStack(alignment: Alignment(horizontal: alignment, vertical: .top)) {
                content
                    .alignmentGuide(.leading) { d in
                        if abs(width - d.width) > proxy.size.width {
                            width = 0
                            height -= d.height + runSpacing
                        }
                        defer { width -= d.width + spacing }
                        return width
                    }
                    .alignmentGuide(.top) { d in
                        let result = height
                        return result
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
