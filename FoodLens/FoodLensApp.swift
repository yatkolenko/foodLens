//
//  FoodLensApp.swift
//  FoodLens
//

import SwiftUI

@main
struct FoodLensApp: App {
    @StateObject private var store = FoodStore()
    @State private var localization = AppLocalization.shared

    var body: some Scene {
        WindowGroup {
            RootContainerView()
                .environmentObject(store)
                .environment(localization)
                .environment(\.locale, localization.language.locale)
                .dismissKeyboardOnTap()
        }
    }
}
