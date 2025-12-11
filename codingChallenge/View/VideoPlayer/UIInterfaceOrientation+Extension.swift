//
//  UIInterfaceOrientation+Extension.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import SwiftUI

extension UIInterfaceOrientation {

    func toMask() -> UIInterfaceOrientationMask {
        switch self {
        case .unknown:
                .all
        case .portrait:
                .portrait
        case .portraitUpsideDown:
                .portraitUpsideDown
        case .landscapeLeft:
                .landscapeLeft
        case .landscapeRight:
                .landscapeRight
        @unknown default: .all
        }
    }
}
