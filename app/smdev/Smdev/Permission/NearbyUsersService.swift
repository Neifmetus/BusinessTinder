//
//  NearbyUsersService.swift
//  smdev
//
//  Created by ilya ilyansky on 17.12.2025.
//

import Foundation
import CoreBluetooth
import Combine

final class NearbyUsersService: NSObject, ObservableObject {

    @Published private(set) var isBluetoothAllowed = false
    @Published private(set) var users: [NearbyUser] = []
    @Published var isAdvertising = false

    var central: CBCentralManager?
    private var peripheral: CBPeripheralManager?

    private let myPayload = NearbyUserPayload(
        firstName: "You",
        lastName: "User",
        contact: "@you"
    )

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
        peripheral = CBPeripheralManager(delegate: self, queue: .main)
    }

    func toggleAdvertising() {
        guard isBluetoothAllowed else { return }

        isAdvertising.toggle()
        if isAdvertising {
            startAdvertising()
        } else {
            stopAdvertising()
        }
    }

    private func startAdvertising() {
        guard let peripheral = peripheral else { return }
        guard peripheral.state == .poweredOn else {
            print("⚠️ Peripheral not ready")
            return
        }

        // Подготавливаем данные для advertising
        // BLE ограничен ~31 байт, поэтому кодируем минимальный payload
        let payloadString = "\(myPayload.firstName),\(myPayload.lastName),\(myPayload.contact)"
        guard let payloadData = payloadString.data(using: .utf8) else { return }

        // Для рекламы используем service UUID + localName (payload в localName или manufacturer data)
        // Здесь простой вариант через localName (лучше через CBAdvertisementDataLocalNameKey)
        peripheral.startAdvertising([
            CBAdvertisementDataLocalNameKey: payloadString
            // Можно добавить CBAdvertisementDataServiceUUIDsKey, если нужно
        ])

        print("📡 Started advertising payload:", payloadString)
    }

    private func stopAdvertising() {
        guard let peripheral = peripheral else { return }
        peripheral.stopAdvertising()
        print("📴 Stopped advertising payload")
    }


    func mockDiscoverNearbyUsers() {
        users = [
            NearbyUser(firstName: "Anna", lastName: "Müller", contact: "@anna", distanceMeters: 8),
            NearbyUser(firstName: "Max", lastName: "Schneider", contact: "+49 176 111222", distanceMeters: 19),
            NearbyUser(firstName: "Lucas", lastName: "Fischer", contact: "lucas@mail.com", distanceMeters: 34)
        ]
    }
}

// MARK: - CBCentralManagerDelegate
extension NearbyUsersService: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            isBluetoothAllowed = true
            mockDiscoverNearbyUsers()
        default:
            isBluetoothAllowed = false
            users = []
            isAdvertising = false
        }
    }
}

// MARK: - CBPeripheralManagerDelegate
extension NearbyUsersService: CBPeripheralManagerDelegate {
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) { }
}

// В файле NearbyUsersService.swift измени структуру:
struct NearbyUser: Identifiable {
    let id = UUID()
    let name: String
    let age: Int
    let title: String
    let company: String
    let mutualConnections: Int
    let tags: [String]
    let distanceMeters: Int
    let profileImage: String

    // Инициализатор для BLE-данных
    init(firstName: String, lastName: String, contact: String, distanceMeters: Int) {
        self.name = "\(firstName) \(lastName)"
        self.age = Int.random(in: 24...45) // Генерируем возраст
        self.title = ["Product Manager", "iOS Engineer", "Designer", "Founder", "Analyst"].randomElement() ?? "Professional"
        self.company = ["Apple", "Google", "Startup", "Meta", "Airbnb"].randomElement() ?? "Tech Company"
        self.mutualConnections = Int.random(in: 1...10)
        self.tags = ["#Tech", "#Networking", "#Startups", "#Design", "#Mobile"].randomElement().map { [$0] } ?? ["#Networking"]
        self.distanceMeters = distanceMeters
        self.profileImage = "person\(Int.random(in: 1...5))"
    }
}

struct NearbyUserPayload: Codable {
    let firstName: String
    let lastName: String
    let contact: String
}
