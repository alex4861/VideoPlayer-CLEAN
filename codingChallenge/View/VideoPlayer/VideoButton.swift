//
//  VideoButton.swift
//  codingChallenge
//
//  Created by Andres Alejandro Rodriguez Oronzor on 11/12/25.
//

import SwiftUI


struct VideoButton: View {

    var systemName: String
    var action: () -> Void
    var size: CGFloat

    init(_ systemName: String, size: CGFloat = 18, action: @escaping () -> Void) {
        self.systemName = systemName
        self.action = action
        self.size = size
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        }
        .foregroundStyle(.white)
        .shadow(color: .black, radius: 6)
    }

}
