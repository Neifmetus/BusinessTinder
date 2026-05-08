//
//  EventFeedView.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import CoreLocation
import SwiftUI
import UIKit

struct EventFeedView: View {

    @Environment(\.navigationCoordinator) private var coordinator
    
    @StateObject private var vm = EventFeedViewModel()

    // опционально: ваш предварительный алерт (перед системным)
    @State private var showExplainAlert = false
    @State private var showCamera = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Source.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    header
                    searchBar
                    categoryChips
                    upcomingHeader
                    eventList
                    Color.clear.frame(height: 30)
                }
                .padding(.top, 20)
                .padding(.bottom, 64) // keeps last card clear of the tab bar
            }


            qrScanButton
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraView(onScanned: { event in
                vm.events.insert(.init(
                    title: event.title,
                    location: event.address,
                    dateLabel: event.date.dateFromServerDateTime() ?? "",
                    timeLabel: event.date.timeFromServerDateTime() ?? "",
                    status: event.tag,
                    category: "New"
                ), at: 0)
            })
        }
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack {
            Text("Discover")
                .font(.largeTitle.bold())
                .foregroundColor(.white)

            Spacer()

            Button(action: {
                coordinator?.push(NotificationsView())
            }) {
                ZStack {
                    Circle()
                        .fill(Colors.cardBackground.opacity(0.8))
                        .frame(width: 42, height: 42)
                    Image(systemName: "bell.fill")
                        .foregroundColor(Source.accentYellow)
                        .font(.title3.bold())
                }
            }
        }
        .padding(.horizontal, 18)
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.7))

            TextField(
                "",
                text: $vm.searchText,
                prompt: Text("Search conferences, meetups...")
                    .foregroundColor(.white.opacity(0.7))
            )
            .foregroundColor(.white)
            .autocorrectionDisabled()
        }
        .padding()
        .background(Colors.cardBackground.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 18)
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(vm.categories, id: \.self) { category in
                    CategoryButton(
                        title: category,
                        isSelected: vm.selectedCategory == category,
                        accent: Source.accentYellow,
                        background: Colors.cardBackground
                    ) {
                        if category == "Liked" {
                            vm.showLikedOnly = true
                            vm.selectedCategory = "All" // Сбрасываем фильтр по категории
                        } else {
                            vm.selectedCategory = category
                            vm.showLikedOnly = false
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
        }
    }

    private var upcomingHeader: some View {
        HStack {
            Text("Upcoming Events")
                .font(.title2.weight(.semibold))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
    }

    private var eventList: some View {
        // Берём массив картинок ивентов из ассетов
        let images = ImageService.shared.eventImages

        return LazyVStack(spacing: 20) {
            ForEach(Array(filteredEvents.enumerated()), id: \.element.id) { index, event in
                let image = images.isEmpty ? nil : images[index % images.count]

                EventCardView(
                    vm: vm,
                    event: event,
                    accentYellow: Source.accentYellow,
                    background: Colors.cardBackground,
                    image: image
                )
            }
        }
        .padding(.horizontal, 18)
    }
     
    
    private var qrScanButton: some View {
        // Pinned QR scan button
        Button {
            showCamera = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 20, weight: .semibold))
                Text("Отсканировать QR события")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(Source.background)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Source.accentYellow)
            .clipShape(Capsule())
            .shadow(color: Source.accentYellow.opacity(0.4), radius: 10, y: 4)
        }
        .padding(.bottom, 48)
    }

    private var filteredEvents: [EventFeedModel] {
        vm.events.filter { event in
            // Фильтр по лайкам
            if vm.showLikedOnly && !vm.likedEvents.contains(event.id) {
                return false
            }

            // Фильтр по категории
            let matchesCategory = vm.selectedCategory == "All" || event.category == vm.selectedCategory

            // Фильтр по поиску
            let matchesSearch = vm.searchText.isEmpty ||
            event.title.lowercased().contains(vm.searchText.lowercased()) ||
            event.location.lowercased().contains(vm.searchText.lowercased())

            return matchesCategory && matchesSearch
        }
    }
}


