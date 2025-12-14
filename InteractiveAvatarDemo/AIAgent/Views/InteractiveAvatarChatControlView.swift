//
//  InteractiveAvatarChatControlView.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//

import SwiftUI

#if os(iOS)
@available(iOS 15.0, *)
struct InteractiveAvatarChatControlView: View {
    
    @EnvironmentObject private var viewModel: InteractiveAvatarView.ViewModel
    
    @FocusState var isTextFieldFocused: Bool
    @Binding var isTextFieldFocus: Bool
    
    @StateObject private var audioRecorder = InMemoryWavRecorder()
    
    @State private var textMessage: String = ""
    @State var newMessage: String = ""
    @State private var isUploading = false
    
    var body: some View {
        VStack(spacing: 16) {
            if viewModel.shouldShowRoomView {
                HStack(spacing: 8) {
                    Button(action: {
                        withAnimation {
                            viewModel.showChatHistory.toggle()
                        }
                    }, label: {
                        Image(systemName: viewModel.showChatHistory ? "clock.fill" : "clock")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 24, height: 24)
                    })
                    
                    if viewModel.isTextInputMode {
                        HStack(spacing: 8) {
                            TextField("Type a message ..", text: $newMessage)
                                .focused($isTextFieldFocused)
                                .foregroundStyle(.white)
                                .submitLabel(.send)
                                .onSubmit {
                                    sendMessage()
                                }
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .onChange(of: isTextFieldFocused) { newValue in
                                    isTextFieldFocus = newValue
                                }
                            
                            Button(action: {
                                sendMessage()
                            }, label: {
                                Image(systemName: "paperplane")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 24, height: 24)
                                    .opacity(newMessage.isEmpty ? 0.5 : 1)
                            })
                            .disabled(viewModel.isSendingMessage || newMessage.isEmpty)
                        }
                        .padding(.horizontal, 12)
                        .frame(height: 36)
                        .background(Color.backgroundElevated2.cornerRadius(8))
                    } else {
                        MovingWaveformView(isAnimating: $viewModel.isUserTalking, height: 36)
                    }
                    
                    Button(action: {
                        if audioRecorder.isRecording {
                            self.viewModel.isUserTalking = false
                            audioRecorder.stopRecording(onSuccessClosure: viewModel.sendDirect(_:))
                            self.viewModel.isTextInputMode = true
                        } else {
                            try? audioRecorder.startRecording()
                            self.viewModel.isTextInputMode = false
                            self.viewModel.isUserTalking = true
                        }
                    }) {
                        Image(systemName: audioRecorder.isRecording ? "stop.circle.fill" : "microphone")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 24, height: 24)
                    }
                    
                }
            } else {
                Text(message)
                    .font(.headline)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(viewModel.errorMessage == nil ? .black : Color.errorRed)
                if viewModel.isPreparingRoom {
                    HStack {
                        Spacer()
                        LoadingIndicator()
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                }
            }
        }
        .padding(16)
        .background(Color.backgroundElevated2)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(viewModel.showUserSpeakingState ? Color.primaryHighlight.opacity(0.5) : Color.white.opacity(0.2), lineWidth: viewModel.showUserSpeakingState ? 3 : 1)
        }
    }
    
    private func sendMessage() {
        guard !newMessage.isEmpty else { return }
        viewModel.sendWithAI(newMessage)
        newMessage = ""
    }
    
    private var message: String {
        if viewModel.isPreparingRoom {
            return "Loading up your avatar now for a realtime interactive experience."
        } else if let errorMessage = viewModel.errorMessage {
            return errorMessage
        }
        self.viewModel.stop()
        return "Session has been closed!"
    }
    
}

#Preview {
    InteractiveAvatarChatControlView( isTextFieldFocus: .constant(true))
}
#endif
