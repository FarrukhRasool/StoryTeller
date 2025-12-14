//
//  InteractiveAvatarView+ViewModel.swift
//  HeyGen
//
//  Created by Hwan Moon Lee on 3/10/25.
//

import SwiftUI
import LiveKit
import AVFoundation
import Combine

extension InteractiveAvatarView {
    final class ViewModel: ObservableObject {
        @Published var isPreparingRoom: Bool = false
        @Published var hasFinishedSession: Bool = false
        @Published var chatMessages: [InteractiveAvatarChatMessage] = []
        @Published var isSendingMessage: Bool = false
        @Published var showChatHistory: Bool = true
        @Published var isUserTalking: Bool = false
        @Published var isTextInputMode: Bool = true
        @Published var errorMessage: String?
        @Published var roomConnectionState: ConnectionState = .disconnected
        @Published var avatarTalkingEvents: [AvatarStartTalkingEvent] = []
        
        @Published var showDialog = false
        @Published var facialResultModel: ProcessVideoAPIResponse? = nil
        @Published var transcript: String = ""
       
       
        
        private var session: Streaming.Session?
        private var accessToken: String?

        var currentMessageId: UUID = UUID()
        var currentMessage: String = ""
        
        private let avatarOpeningMessage: String = ""

        let webSocketManager = WebSocketManager()
        
        private let room: Room
        private var _connectTask: Task<Void, Error>?
        
        let preview: InteractiveAvatarPreview
        private var cancellables = Set<AnyCancellable>()
        
        @State var showToast = false
        @State var toastMessage = ""
        
        public init(preview: InteractiveAvatarPreview) {
            self.preview = preview
            room = Room(roomOptions: RoomOptions(defaultAudioCaptureOptions:
                                                    AudioCaptureOptions(
                                                        echoCancellation: true,
                                                        autoGainControl: true,
                                                        noiseSuppression: true),
                                                 adaptiveStream: true,
                                                 dynacast: true)
            )
            room.add(delegate: self)
            self.start()
            UIApplication.shared.isIdleTimerDisabled = true
            
            Task {
                await self.setup()
            }
            
        }
        private func setup() async {
            try? await AudioManager.shared.setRecordingAlwaysPreparedMode(false)
        }
        
        deinit {
//            DispatchQueue.main.async {
//                try? AudioManager.shared.stopLocalRecording()
//                UIApplication.shared.isIdleTimerDisabled = false
//                self.stop()
//                print("deinit called")
//            }
            print("ViewModel deinit")

               room.remove(delegate: self)
               webSocketManager.disconnect()

               try? AudioManager.shared.stopLocalRecording()

               _connectTask?.cancel()
               cancellables.removeAll()
        }
        
        
        
        
        var avatarName: String {
            preview.avatarName
        }
        
        var previewImageUrl: URL? {
            preview.previewImageUrl
        }
        
        var isAvatarTalking: Bool {
            !avatarTalkingEvents.isEmpty
        }
        
        var showUserSpeakingState: Bool {
            isUserTalking && !isTextInputMode
        }
        
        var shouldShowRoomView: Bool {
            guard interactiveAvatar != nil else { return false }
            return roomConnectionState == .connected || roomConnectionState == .reconnecting
        }
        
        var interactiveAvatar: Participant? {
            room.remoteParticipants.first?.value
        }
        
        var localParticipant: LocalParticipant {
            room.localParticipant
        }
        
        func start() {
            withAnimation {
                errorMessage = nil
                isPreparingRoom = true
                chatMessages = []
            }
            Task {
                do {
                    let sessionResponse = try await Streaming.new(param: preview.streamingSessionParam()).request()
                    await MainActor.run { session = sessionResponse.data }
                    if let sessionId = sessionResponse.data?.sessionId {
                        let _ = try await Streaming.start(sessionId: sessionId).request()
                        let accessTokenResponse = try await Streaming.createToken(sessionId: sessionId).request()
                        if let token = accessTokenResponse.data?.token, let url = ApiConfig.streamingWebSocketUrl(sessionId: sessionId, sessionToken: token) {
                            accessToken = token
                            webSocketManager.connect(sessionId: sessionId, sessionToken: token, url: url)
                        }
                        if let accessToken = sessionResponse.data?.accessToken, let url = sessionResponse.data?.url {
                            try await connect(url: url,
                                              token: accessToken)
                            try await Task.sleep(nanoseconds: UInt64(4 * Double(NSEC_PER_SEC)))
                            await MainActor.run {
                                withAnimation {
                                    isPreparingRoom = false
                                }
                            }
                        }
                    }
                } catch {
                    await MainActor.run {
                        withAnimation {
                            isPreparingRoom = false
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            }
        }

        func stop() {
            Task {
                do {
                    guard let sessionId = session?.sessionId else { return }
                    let _ = try await Streaming.stop(sessionId: sessionId).request()
                    webSocketManager.disconnect()
                    try await room.localParticipant.setMicrophone(enabled: false)
                    await room.disconnect()
                
                } catch { }
                await MainActor.run {
                    cancelConnect()
                    session = nil
                    accessToken = nil
                    hasFinishedSession = true
                    chatMessages = []
                }
            }
        }
        
        
        func send(_ text: String, useAI: Bool = true) {
            Task {
                guard let session, let accessToken else {
                    print("Missing session or access token")
                    return
                }

                await MainActor.run {
                    withAnimation {
                        isSendingMessage = true
                    }
                }

                defer {
                    Task { @MainActor in
                        withAnimation {
                            self.isSendingMessage = false
                        }
                    }
                }

                do {
                    let reply: StoryCreateResponse
                    reply = try await generateAIResponse(for: text)
                    let resultOfStreaming = try await Streaming.task(
                        sessionId: session.sessionId,
                        accessToken: accessToken,
//                        text: reply.story,
                        text: reply.response,
                        isRepeat: true
                    ).request()
                   
                    if resultOfStreaming.code == 100 {
                        await MainActor.run {
                            withAnimation {
                                self.appendToCurrentMessage(reply, isUserMessage: false)
                            }
                        }
                    }
                    
                } catch {
                    print("❌ Failed during send flow: \(error.localizedDescription)")
                    await MainActor.run {
                            toastMessage = "You have reached your free limit please upgrade your plan."
                            showToast = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                withAnimation {
                                    self.showToast = false
                                }
                            }
                    }
                }
            }
        }
        
       
        func appendToCurrentMessage(_ chatMessage: StoryCreateResponse, isUserMessage: Bool) {
            withAnimation {
                    let message = InteractiveAvatarChatMessage(
                        id: self.currentMessageId,
                        isUserMessage: isUserMessage,
//                        message: chatMessage.story
                        message: chatMessage.response
                    )
                    self.chatMessages.append(message)
                    self.currentMessageId = UUID()
                    self.currentMessage = ""
            }
        }
        
        func generateAIResponse(for text: String) async throws -> StoryCreateResponse {
            try await withCheckedThrowingContinuation { continuation in
                Streaming.generateResponse(text: text) { result in
                    switch result {
                    case .success(let reply):
                        continuation.resume(returning: reply)
                    case .failure(let error):
                        continuation.resume(throwing: error)
                    }
                }
            }
        }
        
        

        func sendWithAI(_ text: String) {
            send(text, useAI: true)
//            let chatMessage = GenerateApiResponse(response: text, documents: [])
//            self.appendToCurrentMessage(chatMessage, isUserMessage: true)
        }

        func sendDirect(_ reply: String) {
            send(reply, useAI: false)
        }
        
        
        private func connect(url: String, token: String) async throws {
            let connectTask = Task.detached { [weak self] in
                guard let self else { return }
                try await self.room.connect(url: url,token: token)
            }
            _connectTask = connectTask
            try await connectTask.value
        }
        
        private func cancelConnect() {
            _connectTask?.cancel()
        }
        
    }
    
   
}



struct ToastViewUI: View {
    let message: String
    
    var body: some View {
        Text(message)
            .font(.subheadline)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.red.opacity(0.9))
            .cornerRadius(10)
            .shadow(radius: 4)
            .padding(.top, 40) 
    }
}



struct ToastModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String
    
    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            
            if isPresented {
                ToastViewUI(message: message)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(1)
            }
        }
    }
}

extension View {
    func toast(isPresented: Binding<Bool>, message: String) -> some View {
        self.modifier(ToastModifier(isPresented: isPresented, message: message))
    }
}
