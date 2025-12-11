//
//  TrackOnlySlider.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import SwiftUI

struct TrackOnlySlider: View {

    @ObservedObject var viewModel: ViewModel

    @State private var initialProgress: Float = 0
    @State private var height: CGFloat = 6
    @State private var circleHeight: CGFloat = 8

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.gray)
                    .frame(height: height)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(.foreground)
                            .frame(
                                width: geo.size.width * CGFloat(viewModel.progress),
                                height: height
                            )
                            .clipped()
                    }
                    .clipShape(Capsule())
                    .overlay(alignment: .leading) {
                        Circle()
                            .offset(x: (geo.size.width) * CGFloat(viewModel.progress) - (circleHeight / 2))
                            .frame(width: circleHeight, height: circleHeight)

                    }


            }
            .animation(.bouncy, value: height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        height = 12
                        circleHeight = 32
                        if value.startLocation == value.location {
                            // Primer frame del drag → guarda progreso inicial
                            initialProgress = viewModel.progress
                            viewModel.pauseForSliding()
                        }

                        let delta = value.translation.width / geo.size.width
                        let newProgress = Double(initialProgress) + Double(delta)

                        viewModel.setProgress(max(0, min(newProgress, 1)))
                        viewModel.userLongPressInteracted()
                    }
                    .onEnded { value in
                        height = 6
                        circleHeight = 8
                        let delta = value.translation.width / geo.size.width
                        let newProgress = Double(initialProgress) + Double(delta)

                        viewModel.setProgress(max(0, min(newProgress, 1)))
                        viewModel.resumeFromSliding()
                        viewModel.userInteracted()
                    }
            )
        }
        .frame(height: 20)
    }
}
