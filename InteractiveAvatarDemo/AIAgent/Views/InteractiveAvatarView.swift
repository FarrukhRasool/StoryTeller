//
//  InteractiveAvatarView.swift
//  HeyGen
//
//  Created by Hwan Moon Lee on 3/10/25.
//

import SwiftUI
import SDWebImageSwiftUI
import LiveKit

struct InteractiveAvatarView: View {
    
    @StateObject var viewModel: ViewModel
    @State var videoAspectRatio: CGFloat = 1280/720
    @State var isRendering: Bool = false
    @State var isTextFieldFocused: Bool = false
 
    
    init(preview: InteractiveAvatarPreview) {
        _viewModel = StateObject(wrappedValue:
                                    ViewModel(preview: preview,
                                              category: category,
                                              language: language ,
                                              onCloseTap: onCloseTap))
        
    }
    
    var isLandscape: Bool {
        videoAspectRatio >= 1
    }
    
    var body: some View {
        
        ZStack {
            
            ZStack {
                ZStack(alignment: .bottom) {
                    VStack(spacing: 16) {
                        InteractiveAvatarChatHistoryView(isTextFieldFocus: $isTextFieldFocused)
                        InteractiveAvatarChatControlView(isTextFieldFocus: $isTextFieldFocused)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                VStack {
                    ZStack {
                        InteractiveAvatarVideoView(isRendering: self.$isRendering)
                            .aspectRatio(1.7, contentMode: .fit)
                            .background(Color.white.opacity(0.3))
                            .cornerRadius(8)
                            .transition(.opacity)
                            .animation(.easeInOut(duration: 0.3), value: viewModel.shouldShowRoomView)
                        
                    }
                    .frame(maxWidth: .infinity)
                    .overlay {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(viewModel.isAvatarTalking ? Color.primaryHighlight.opacity(0.5) : Color.white.opacity(0.2), lineWidth: viewModel.isAvatarTalking ? 3 : 1)
                        }
                        .padding(viewModel.isAvatarTalking ? 1.5 : 0.5)
                    }
                    if isLandscape {
                        Spacer()
                    }
                }
//                .overlay {
//                    if viewModel.shouldShowRoomView {
//                        ZStack(alignment: .topTrailing) {
//                            Button {
//                                viewModel.stop()
//                            } label: {
//                                Image("icon_close_md")
//                                    .opacity(0.5)
//                                    .foregroundColor(.red)
//                                    .shadow(radius: 5)
//                            }.buttonStyle(PlainButtonStyle())
//                        }
//                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
//                        .padding(16)
//                    }
//                }
            }
            .onDisappear {
                self.viewModel.stop()
            }
            .environmentObject(viewModel)
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(viewModel.avatarName)
            .navigationBarBackButtonHidden(true)
            .background(
                LinearGradient(colors: [Color.black], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .edgesIgnoringSafeArea(.all)
            )
            .toast(isPresented: $viewModel.showToast, message: viewModel.toastMessage)
            if viewModel.showDialog, let model = viewModel.facialResultModel {
                VideoAnalysisDialog(response: model) {
                    viewModel.showDialog = false
                }
            }
        }
        
    }
}


public extension Participant {
    var mainVideoPublication: TrackPublication? {
        firstCameraPublication
    }
    
    var mainVideoTrack: VideoTrack? {
        firstCameraVideoTrack
    }
    
}
