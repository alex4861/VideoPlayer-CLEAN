//
//  PlaybackManager.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import AVFoundation
import Combine

protocol PlaybackManagerProtocol { }

@MainActor
final class PlaybackManager: ObservableObject {

    let player = AVPlayer()

    @Published var state: PlaybackState = .stopped
    @Published var duration: CMTime = .zero
    @Published var currentTime: CMTime = .zero

    private var subscriptions = Set<AnyCancellable>()
    private var timeObserverToken: Any?

    // MARK: - Load
    func load(url: URL) {
        cleanup()
        player.actionAtItemEnd = .pause
        player.automaticallyWaitsToMinimizeStalling = true
        try? AVAudioSession.sharedInstance().setActive(true)
        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 5
        observeDuration(item)
        observeBufferState(item)
        observeProgress()
        player.replaceCurrentItem(with: item)
        state = .paused
    }

    // MARK: - Observers
    private func observeDuration(_ item: AVPlayerItem) {
        item.publisher(for: \.duration)
            .compactMap { $0.isNumeric ? $0 : nil }
            .assign(to: &$duration)
    }

    private func observeBufferState(_ item: AVPlayerItem) {
        item.publisher(for: \.isPlaybackBufferEmpty)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] empty in
                guard let self else { return }
                if empty {
                    self.state = .buffering
                }
            }
            .store(in: &subscriptions)

        item.publisher(for: \.isPlaybackLikelyToKeepUp)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] canKeepUp in
                guard let self else { return }
                if canKeepUp {
                    if self.player.rate > 0 {
                        self.state = .playing
                    } else {
                        self.state = .paused
                    }
                } else {
                    self.state = .buffering
                }
            }
            .store(in: &subscriptions)

        NotificationCenter.default.publisher(for: .AVPlayerItemPlaybackStalled)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.state = .buffering
            }
            .store(in: &subscriptions)
    }

    private func observeProgress() {
        stopObservingProgress()
        timeObserverToken = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.1, preferredTimescale: 600),
            queue: .main
        ) { time in
            Task { @MainActor [weak self] in
                guard let self else { return }
                currentTime = time
            }
        }
    }

    // MARK: - Cleanup
    private func cleanup() {
        subscriptions.removeAll()
        stopObservingProgress()
    }

    private func stopObservingProgress() {
        if let token = timeObserverToken {
            player.removeTimeObserver(token)
        }
        timeObserverToken = nil
    }

    // MARK: - Commands
    func play() {
        player.play()
        state = .playing
    }

    func pause() {
        player.pause()
        state = .paused
    }

    func seek(progress: Float) {
        let t = progressToCMTime(progress)
        player.seek(to: t)
    }

    func setRate(_ rate: Float) {
        player.rate = rate
    }

    func toggleMute() -> Bool {
        player.isMuted.toggle()
        return player.isMuted
    }

    func progressToCMTime(_ p: Float) -> CMTime {
        guard duration.isNumeric else { return .zero }
        let seconds = duration.seconds * Double(p)
        return CMTime(seconds: seconds, preferredTimescale: duration.timescale)
    }

}
