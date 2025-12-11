//
//  VideoPlayerManager.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import SwiftUI
import AVKit
import Combine

@MainActor
final class ViewModel: ObservableObject {

    // MARK: - Playback
    private let playbackManager: PlaybackManager
    private var subscriptions = Set<AnyCancellable>()

    var player: AVPlayer { playbackManager.player }

    // MARK: - UI State
    @Published var isMuted: Bool = true
    @Published var progressText: String = "00:00 / 00:00"
    @Published var isFullscreen = false
    @Published var isControlHidden = false
    @Published var state: PlaybackState = .stopped
    @Published var speed: Float = 1
    @Published var progress: Float = 0

    private var previousState: PlaybackState = .stopped
    private let userInteractionSubject = PassthroughSubject<Void, Never>()

    // MARK: - Init
    init(playbackManager: PlaybackManager) {
        self.playbackManager = playbackManager
        bindPlayback()
        bindAutoHide()
        loadVideo()
    }

    // MARK: - Bindings con PlaybackManager
    private func bindPlayback() {
        playbackManager.$currentTime
            .combineLatest(playbackManager.$duration)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] current, duration in
                guard let self,
                      duration.isNumeric,
                      duration.seconds > 0 else { return }

                let newProgress = Float(current.seconds / duration.seconds)
                if abs(newProgress - self.progress) >= 0.0005 {
                    withAnimation {
                        self.progress = newProgress
                    }
                }

                self.progressText = "\(current.formatTime()) / \(duration.formatTime())"
            }
            .store(in: &subscriptions)

        playbackManager.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newState in
                self?.state = newState
            }
            .store(in: &subscriptions)
    }

    private func bindAutoHide() {
        userInteractionSubject
            .debounce(for: .seconds(4), scheduler: DispatchQueue.main)
            .sink { [weak self] in
                guard let self else { return }
                if self.state == .playing {
                    withAnimation {
                        self.isControlHidden = true
                    }
                }
            }
            .store(in: &subscriptions)
    }

    // MARK: - Load video
    @MainActor
    func loadVideo() {
        guard let endpoint = Bundle.main.object(forInfoDictionaryKey: "URL_ENDPOINT") as? String,
              let url = URL(string: endpoint)
        else { return }

        isMuted = true
        playbackManager.player.isMuted = true
        playbackManager.load(url: url)
    }

    // MARK: - Progreso (solo para drag UI)
    func setProgress(_ progress: Double) {
        self.progress = Float(progress)
        let time = playbackManager.progressToCMTime(self.progress)
        let duration = playbackManager.duration
        guard duration.isNumeric else {
            progressText = "00:00 / 00:00"
            return
        }
        progressText = "\(time.formatTime()) / \(duration.formatTime())"
    }

    // MARK: - Auto-hide
    func userInteracted() {
        guard !isControlHidden else {
            isControlHidden = true
            return
        }
        withAnimation {
            isControlHidden = false
        }
        if state == .playing {
            userInteractionSubject.send()
        }
    }

    func userLongPressInteracted() {
        userInteracted()
    }

}

// MARK: - Play / Pause
extension ViewModel {

    func pauseForSliding() {
        previousState = state
        if state == .playing {
            playbackManager.pause()
        }
    }

    func resumeFromSliding() {
        playbackManager.seek(progress: progress)
        if previousState == .playing {
            playbackManager.play()
        }
    }

    func pause() {
        playbackManager.pause()
    }

    @MainActor
    func playPauseAction() {
        previousState = state

        switch state {
        case .playing:
            playbackManager.pause()
        case .paused, .stopped:
            if state == .stopped {
                progress = 0
                playbackManager.seek(progress: 0)
            }
            playbackManager.play()
        case .buffering:
            break
        }
    }
}

// MARK: - Sound & Speed
extension ViewModel {

    func toggleSpeedMode() {
        if speed >= 2 {
            speed = 0.25
        }
        speed *= 2
        playbackManager.setRate(speed)
    }

    func changeSoundStatus() {
        isMuted = playbackManager.toggleMute()
    }
}

// MARK: - Fullscreen / orientation
extension ViewModel {

    func changeFullScreenMode(enable: Bool? = nil) {
        if let enable {
            isFullscreen = enable
        } else {
            isFullscreen.toggle()
        }
        if isFullscreen {
            enableFullScreen()
        } else {
            disableFullScreen()
        }
    }

    func orientationChanged(isRegular: Bool) {
        changeFullScreenMode(enable: isRegular)
    }

    func enableFullScreen() {
        isFullscreen = true
        AppDelegate.force(.landscapeLeft)
    }

    func disableFullScreen() {
        isFullscreen = false
        AppDelegate.force(.portrait)
    }
}
