//
//  InteractiveAvatarVideoView.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//

import SwiftUI
import SDWebImageSwiftUI
import LiveKit

struct InteractiveAvatarVideoView: View {
    @EnvironmentObject private var viewModel: InteractiveAvatarView.ViewModel
    @Binding var isRendering: Bool
    var videoViewMode: VideoView.LayoutMode = .fit
    
    
    var body: some View {
        ZStack(alignment: .bottom) {
            if viewModel.shouldShowRoomView,
               let publication = viewModel.interactiveAvatar?.mainVideoPublication,
               let track = publication.track as? VideoTrack
            {
                ZStack(alignment: .topLeading) {
                    if viewModel.shouldShowRoomView{
                        SwiftUIVideoView(track,
                                         layoutMode: videoViewMode,
                                         isRendering: $isRendering)
                    }
                    
                    if !isRendering {
                        ZStack {
                            LoadingIndicator()
                            
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
    }
}

#Preview {
    InteractiveAvatarVideoView(isRendering: .constant(false), videoViewMode: .fit)
}
