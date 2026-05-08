//
//  EventFeedViewModel.swift
//  smdev
//
//  Created by ilya ilyansky on 16.12.2025.
//

import Combine
import CoreLocation

final class EventFeedViewModel: NSObject, ObservableObject {
    @Published var searchText = ""
    @Published var selectedCategory = "All"
    @Published var likedEvents: Set<String> = [] // ID лайкнутых событий
    @Published var showLikedOnly = false // Фильтр по лайкам
    @Published var isLocationServicesEnabled = false
    @Published var isLoc = false

    private let locationManager = CLLocationManager()
    var authStatus: LocationAuthStatus = .notDetermined

    override init() {
        super.init()
        locationManager.delegate = self
    }

    @Published var events = EventFeedModel.mockData
    let categories = ["All", "Tech", "Finance", "Marketing", "Liked"] // Добавил категорию

    // Переключение лайка
    func toggleLike(for eventID: String) {
        if likedEvents.contains(eventID) {
            likedEvents.remove(eventID)
        } else {
            likedEvents.insert(eventID)
        }
    }

    // Проверка лайка
    func isLiked(_ eventID: String) -> Bool {
        likedEvents.contains(eventID)
    }
}

extension EventFeedViewModel: CLLocationManagerDelegate {


    /*  Функция locationManagerDidChangeAuthorization(_ manager: CLLocationManager) принадлежит делегату CLLocationManagerDelegate. Она вызывается каждый раз когда создается объект класса CLLocationManager и когда меняется статус авторизации служб геолокации.
     https://developer.apple.com/documentation/corelocation/cllocationmanagerdelegate/locationmanagerdidchangeauthorization(_:)
     */
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authStatus = .notDetermined

        switch locationManager.authorizationStatus {
        case .notDetermined:
            authStatus = .notDetermined
            locationManager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            authStatus = .access
            isLocationServicesEnabled = true
        default:
            authStatus = .restricted
            isLocationServicesEnabled = false
            isLoc = true
        }
    }
}

enum LocationAuthStatus {
    case notDetermined
    case access
    case restricted
}
