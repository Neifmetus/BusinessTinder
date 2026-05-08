//
//  EventCardView.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import SwiftUI
import UIKit

struct EventCardView: View {
    @ObservedObject var vm: EventFeedViewModel
    let event: EventFeedModel
    let accentYellow: Color
    let background: Color
    /// Картинка ивента из ассетов (через `ImageService`), если есть.
    let image: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            heroSection
            eventDetails
        }
        .padding(16)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(accentYellow, lineWidth: event.category == "New" ? 2 : 0)
        )
        .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 8)
    }

    // MARK: - Sections

    private var heroSection: some View {
        ZStack(alignment: .topLeading) {
            heroImageBackground

            HStack {
                statusPill
                    .padding(14)

                Spacer()

                likeButton
                    .padding(12)
            }
        }
    }

    private var heroImageBackground: some View {
        Group {
            if let uiImage = image {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .clipped()
            } else {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.green)
                    .frame(height: 220)
            }
        }
    }

    private var eventDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(event.dateLabel.uppercased())
                    .font(.footnote.weight(.semibold))
                Text("•")
                Text(event.timeLabel)
                    .font(.footnote.weight(.semibold))
            }
            .foregroundColor(accentYellow.opacity(0.95))

            Text(event.title)
                .font(.title3.weight(.bold))
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Image(systemName: "mappin.and.ellipse")
                    .foregroundColor(.white.opacity(0.8))
                Text(event.location)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Components

    private var statusPill: some View {
        Text(event.status)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(accentYellow)
            .foregroundColor(.black)
            .clipShape(Capsule())
    }

    private var likeButton: some View {
        Button(action: {
            vm.toggleLike(for: event.id)
        }) {
            Image(systemName: vm.isLiked(event.id) ? "heart.fill" : "heart")
                .foregroundColor(vm.isLiked(event.id) ? .red : .white.opacity(0.9))
                .font(.title3)
        }
    }
}
