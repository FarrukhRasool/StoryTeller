//
//  ToastView.swift
//  InteractiveAvatarDemo
//
//  Created by Farrukh on 18/12/2025.
//

import Foundation
import SwiftUI


enum ToastType {
    case success
    case error

    var backgroundColor: Color {
        switch self {
        case .success:
            return AppTheme.Colors.accentSuccess
        case .error:
            return AppTheme.Colors.accentError
        }
    }

    var icon: String {
        switch self {
        case .success:
            return "checkmark.circle.fill"
        case .error:
            return "xmark.octagon.fill"
        }
    }
}



struct ToastView: View {
    let message: String
    let type: ToastType

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .foregroundColor(.white)

            Text(message)
                .font(.subheadline)
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)

            Spacer()
        }
        .padding()
        .background(type.backgroundColor.opacity(0.95))
        .cornerRadius(14)
        .shadow(radius: 8)
        .padding(.horizontal, 24)
    }
}
