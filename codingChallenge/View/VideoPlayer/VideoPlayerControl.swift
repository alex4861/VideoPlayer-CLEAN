//
//  VideoPlayerControl.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import SwiftUI

struct VideoPlayerControl: View {

    @ObservedObject var viewModel: ViewModel

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                VStack(alignment: .leading) {
                    Text(viewModel.progressText)
                        .font(.caption)
                        .shadow(color: .black, radius: 2)
                    VideoButton(viewModel.state == .playing ? "pause.fill" : "play.fill") {
                        viewModel.playPauseAction()
                        viewModel.userInteracted()
                    }
                }
                Spacer()
                VideoButton(viewModel.isMuted ? "speaker.slash.fill" : "speaker.fill") {
                    viewModel.changeSoundStatus()
                    viewModel.userInteracted()
                }
            }
            .padding(.horizontal, 10)
            TrackOnlySlider(viewModel: viewModel)
                .padding(.horizontal, 10)
                .shadow(color: .black.opacity(0.3), radius: 6)
        }
    }
}

#Preview {
    VideoPlayerControl(viewModel: ViewModel(playbackManager: PlaybackManager()))
}


