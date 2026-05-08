//
//  LocationManager.swift
//  smdev
//
//  Created by Екатерина Батеева on 16.12.2025.
//

import Combine
import CoreLocation
import SwiftUI

final class LocationPermissionManager: NSObject, ObservableObject, CLLocationManagerDelegate {
//    static let shared = LocationPermissionManager()
//
//    private let manager = CLLocationManager()
//    private var hasPresentedSystemAlert = false
//    @Published var status: CLAuthorizationStatus
//
//    private override init() {
//        status = CLLocationManager.authorizationStatus()
//        super.init()
//        manager.delegate = self
//    }
//
//    func requestWhenInUse() {
//        guard !hasPresentedSystemAlert else { return }
//        manager.requestWhenInUseAuthorization()
//        hasPresentedSystemAlert = true
//    }
//
//    func openSettings() {
//        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
//        UIApplication.shared.open(url)
//    }
//
//    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
//        status = manager.authorizationStatus
//    }
}
