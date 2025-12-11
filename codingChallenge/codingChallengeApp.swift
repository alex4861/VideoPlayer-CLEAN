//
//  codingChallengeApp.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import SwiftUI

@main
struct codingChallengeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: ViewModel(playbackManager: PlaybackManager()))
        }
    }
}
