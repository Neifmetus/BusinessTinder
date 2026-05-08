//
//  LoginScreenView.swift
//  smdev
//
//  Created by ilya ilyansky on 17.12.2025.
//

import SwiftUI
import LocalAuthentication

struct LoginScreen: View {
    @State private var pinCode = ""
    @State private var showBioAuth = false
    @State private var isAuthenticated = false
    @State private var authError: String?
    @State private var showTabView = false

    var body: some View {
        ZStack {
            Colors.appBackground.ignoresSafeArea()

            VStack(spacing: 30) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Colors.accentYellow)

                    Text("Вход в систему")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)

                    Text("Используйте Face ID или введите PIN-код")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 50)

                // PIN Code Display
                HStack(spacing: 20) {
                    ForEach(0..<4) { index in
                        Circle()
                            .stroke(Colors.accentYellow, lineWidth: 2)
                            .background(
                                Circle()
                                    .fill(index < pinCode.count ? Colors.accentYellow : .clear)
                            )
                            .frame(width: 20, height: 20)
                    }
                }
                .padding(.vertical, 20)

                // Keypad
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 20) {
                    ForEach(1...9, id: \.self) { number in
                        KeypadButton(number: "\(number)") {
                            if pinCode.count < 4 {
                                pinCode.append("\(number)")
                            }
                        }
                    }

                    Color.clear
                        .frame(width: 70, height: 70)

                    // Number 0
                    KeypadButton(number: "0") {
                        if pinCode.count < 4 {
                            pinCode.append("0")
                        }
                    }

                    // Delete Button
                    KeypadButton(number: "", icon: "delete.left") {
                        if !pinCode.isEmpty {
                            pinCode.removeLast()
                        }
                    }
                }
                .padding(.horizontal, 40)

                // Bio Auth Button (alternative)
                if showBioAuth {
                    Button {
                        authenticateWithBiometrics()
                    } label: {
                        HStack {
                            Image(systemName: "faceid")
                            Text("Войти с Face ID")
                        }
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Colors.accentYellow)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 20)
                }

                if let error = authError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.top, 10)
                }

                Spacer()
            }
        }
        .fullScreenCover(isPresented: $showTabView) {
            MainTabView()
        }
        .onAppear {
            checkBiometricAvailability()
        }
        .onChange(of: pinCode) { newValue in
            if newValue.count == 4 {
                verifyPinCode(newValue)
            }
        }
    }

    private func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            showBioAuth = true
        }
    }

    private func requestBiometricPermission() {
        let context = LAContext()

        // Первый запрос - проверка доступности и запрос пермишена
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                             localizedReason: "Для быстрой авторизации в приложении") { success, error in
            DispatchQueue.main.async {
                if success {
                    // Если пермишен дан, сразу запускаем аутентификацию
                    authenticateWithBiometrics()
                } else {
                    authError = error?.localizedDescription ?? "Ошибка авторизации"
                }
            }
        }
    }

    private func authenticateWithBiometrics() {
        let context = LAContext()

        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                             localizedReason: "Вход в приложение") { success, error in
            DispatchQueue.main.async {
                if success {
                    // Успешная аутентификация
                    showTabView = true
                } else {
                    authError = error?.localizedDescription ?? "Ошибка аутентификации"
                }
            }
        }
    }

    private func verifyPinCode(_ pin: String) {
        // Здесь должна быть логика проверки PIN (например, сравнение с сохраненным в Keychain)
        let savedPin = UserDefaults.standard.string(forKey: "user_pin") ?? "1234"

        if pin == savedPin {
            showTabView = true
        } else {
            authError = "Неверный PIN-код"
            pinCode = ""
        }
    }
}

struct KeypadButton: View {
    let number: String
    let icon: String?
    let action: () -> Void

    init(number: String, icon: String? = nil, action: @escaping () -> Void) {
        self.number = number
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Colors.cardBackground)
                    .frame(width: 70, height: 70)

                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(Colors.accentYellow)
                } else {
                    Text(number)
                        .font(.title.bold())
                        .foregroundColor(.white)
                }
            }
        }
    }
}

struct MainTabView: View {
    @StateObject private var tabCoordinator = TabCoordinator()

    var body: some View {
        ZStack(alignment: .bottom) {
            tabCoordinator.currentTabView
            TabBarView()
        }
        .environmentObject(tabCoordinator)
        .ignoresSafeArea(.container, edges: .vertical)
    }
}
