//
//  Untitled.swift
//  HCIdemo
//
//  Created by 한서연 on 5/26/26.
//

import SwiftUI

struct PlaceholderView: View {
    let title: String

    var body: some View {
        VStack {
            Spacer()

            Text(title)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.secondary)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
    }
}
