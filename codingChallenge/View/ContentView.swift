//
//  ContentView.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import SwiftUI
import AVKit

struct ContentView: View {

    @StateObject var viewModel: ViewModel

    @Environment(\.verticalSizeClass) var verticalSizeClass

    var isRegular: Bool {
        verticalSizeClass == .regular
    }


    var body: some View {
        VideoPlayer(player: viewModel.player) {
            ZStack {
                if viewModel.state == .buffering {
                    HStack {
                        ProgressView()
                            .tint(.blue)
                            .shadow(color: .black.opacity(0.3), radius: 6)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                }
                HStack {
                    VideoButton("arrow.down.left.and.arrow.up.right.square.fill",
                                size: 24) {
                        withAnimation {
                            viewModel.changeFullScreenMode()
                            viewModel.userInteracted()
                        }
                    }
                    .padding(.all, 4)
                    Spacer()
                    Button {
                        viewModel.toggleSpeedMode()
                        viewModel.userInteracted()
                    } label: {
                        Text("x\(String(format: "%.1f", viewModel.speed) )")
                            .font(.callout)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.white, lineWidth: 2)
                            )
                    }
                    .foregroundStyle(.white)
                    .padding(.all, 4)
                }
                .opacity(viewModel.isControlHidden ? 0 : 1)
                .offset(y: viewModel.isControlHidden ? -20 : 0)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                HStack(alignment: .bottom) {
                    VideoPlayerControl(viewModel: viewModel)
                }
                .opacity(viewModel.isControlHidden ? 0 : 1)
                .offset(y: viewModel.isControlHidden ? 20 : 0)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            .animation(.bouncy, value: viewModel.isControlHidden)
            .padding(.all, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .background(Color.black.opacity(0.01))
            .onTapGesture {
                viewModel.isControlHidden.toggle()
                viewModel.userInteracted()
            }
            .onChange(of: verticalSizeClass) { newValue in
                viewModel.orientationChanged(isRegular: isRegular)
                viewModel.userInteracted()
            }
        }
        .onDisappear() {
            viewModel.pause()
        }
        .edgesIgnoringSafeArea(viewModel.isFullscreen ? .all : .init())

    }

}

#Preview {
    ContentView(viewModel: ViewModel(playbackManager: PlaybackManager()))
}
