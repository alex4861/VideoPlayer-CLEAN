//
//  VideoPlayerController+Extension.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import AVKit

extension AVPlayerViewController {

    open override func viewDidLoad() {
        super.viewDidLoad()
        showsPlaybackControls = false
    }
}
