//
//  SettingsViewModel.swift.swift
//  Habitrue
//
//  Created by Project on 01/12/26.
//

import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var pushNotificationsEnabled = true
}
