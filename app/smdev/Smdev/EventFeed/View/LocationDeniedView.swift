//
//  LocationDeniedView.swift
//  smdev
//
//  Created by ilya ilyansky on 17.12.2025.
//

import SwiftUI

struct LocationDeniedView: View {
    let accentYellow: Color
    let cardBackground: Color
    let onRequestLocation: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "location.slash.fill")
                .font(.system(size: 70))
                .foregroundColor(accentYellow)

            Text("Доступ к местоположению отключен")
                .font(.title2.bold())
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            Text("Включите доступ в настройках, чтобы видеть события рядом с вами и строить маршруты")
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button(action: onRequestLocation) {
                Text("Открыть настройки")
                    .font(.headline)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(accentYellow)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 32)
            .padding(.top, 16)
        }
        .padding()
    }
}
