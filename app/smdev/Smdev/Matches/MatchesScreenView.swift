//
//  MatchesScreenView.swift
//  smdev
//
//  Created by Екатерина Батеева on 16.12.2025.
//

import SwiftUI

struct MatchesScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MatchesScreenViewModel()

    private enum Constants {
        static let horizontalPadding: CGFloat = 18
    }

    var body: some View {
        ZStack {
            Colors.appBackground
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.horizontal, Constants.horizontalPadding)
                    .padding(.top, 8)
                    .padding(.bottom, 12)

                feedScroll
            }
        }
        .navigationBarBackButtonHidden()
    }

    // MARK: - Sections

    private var header: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(10)
            }

            Spacer()

            Text("Matches")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Color.clear
                .frame(width: 40, height: 40)
        }
    }

    private var feedScroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                sectionHeader("TODAY")

                todayRows
                    .padding(.horizontal, Constants.horizontalPadding)

                sectionHeader("YESTERDAY")
                    .padding(.top, 10)

                yesterdayRows
                    .padding(.horizontal, Constants.horizontalPadding)

                Spacer(minLength: 80)
            }
            .padding(.top, 4)
        }
    }

    private var todayRows: some View {
        VStack(spacing: 10) {
            ForEach(viewModel.todayItems) { item in
                NotificationRowView(item: item)
            }
        }
    }

    private var yesterdayRows: some View {
        VStack(spacing: 10) {
            ForEach(viewModel.yesterdayItems) { item in
                NotificationRowView(item: item)
            }
        }
    }

    // MARK: - Components

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(Colors.sectionTitleMuted)
            .padding(.horizontal, Constants.horizontalPadding)
    }
}

#Preview {
    MatchesScreenView()
}
