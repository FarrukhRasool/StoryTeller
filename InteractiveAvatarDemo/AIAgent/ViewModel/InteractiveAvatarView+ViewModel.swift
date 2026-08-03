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
        private var keepAliveTask: Task<Void, Error>?

        var currentMessageId: UUID = UUID()
        var currentMessage: String = ""

        private let avatarOpeningMessage: String = ""

        private let room: Room
        private var _connectTask: Task<Void, Error>?
        
        let preview: InteractiveAvatarPreview
        private var cancellables = Set<AnyCancellable>()
        
        @State var showToast = false
        @State var toastMessage = ""
        
        var conversationId: Int?
        public init(preview: InteractiveAvatarPreview, conversationId: Int? = nil) {
            self.preview = preview
            self.conversationId = conversationId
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
            print("ViewModel deinit")

               room.remove(delegate: self)
               keepAliveTask?.cancel()

               try? AudioManager.shared.stopLocalRecording()

               _connectTask?.cancel()
               cancellables.removeAll()
        }

        enum SessionError: LocalizedError {
            case missingSession(String?)

            var errorDescription: String? {
                switch self {
                case .missingSession(let message):
                    return message ?? "Could not start the avatar session."
                }
            }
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
            // A LiveAvatar room has two remotes: a control agent that publishes
            // only muted audio, and "heygen" which publishes the avatar's video.
            // Dictionary order is not stable, so pick by what they publish
            // rather than taking whichever happens to be first.
            room.remoteParticipants.values.first { $0.mainVideoPublication != nil }
                ?? room.remoteParticipants.values.first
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
                    // 1. Mint a session token for this avatar + persona.
                    let tokenResponse = try await Streaming.createSessionToken(
                        param: preview.streamingSessionParam()
                    ).request()
                    guard let sessionToken = tokenResponse.data else {
                        throw SessionError.missingSession(tokenResponse.message ?? tokenResponse.msg)
                    }

                    // 2. Start it — this is the call that allocates the room.
                    let sessionResponse = try await Streaming.start(
                        sessionToken: sessionToken.sessionToken
                    ).request()
                    guard let session = sessionResponse.data else {
                        throw SessionError.missingSession(sessionResponse.message ?? sessionResponse.msg)
                    }
                    await MainActor.run { self.session = session }

                    // 3. Join the LiveKit room the avatar publishes into.
                    try await connect(url: session.livekitUrl, token: session.livekitClientToken)
                    startKeepAlive(sessionId: session.sessionId)

                    try await Task.sleep(nanoseconds: UInt64(4 * Double(NSEC_PER_SEC)))
                    await MainActor.run {
                        withAnimation {
                            isPreparingRoom = false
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
                stopKeepAlive()
                do {
                    guard let sessionId = session?.sessionId else { return }
                    let _ = try await Streaming.stop(sessionId: sessionId).request()
                    try await room.localParticipant.setMicrophone(enabled: false)
                    await room.disconnect()

                } catch { }
                await MainActor.run {
                    cancelConnect()
                    session = nil
                    hasFinishedSession = true
                    chatMessages = []
                }
            }
        }

        /// LiveAvatar tears a session down at `max_session_duration` unless it
        /// is pinged, so hold it open for as long as the view is on screen.
        private func startKeepAlive(sessionId: String) {
            keepAliveTask?.cancel()
            keepAliveTask = Task { [weak self] in
                while !Task.isCancelled {
                    try await Task.sleep(nanoseconds: UInt64(ApiConfig.keepAliveInterval * Double(NSEC_PER_SEC)))
                    guard !Task.isCancelled, self != nil else { return }
                    _ = try? await Streaming.keepAlive(sessionId: sessionId).request()
                }
            }
        }

        private func stopKeepAlive() {
            keepAliveTask?.cancel()
            keepAliveTask = nil
        }
        
        
        func send(_ text: String, useAI: Bool = true) {
            Task {
                guard session != nil else {
                    print("Missing session")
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
                    try await speak(reply.story)

                    await MainActor.run {
                        withAnimation {
                            self.appendToCurrentMessage(reply, isUserMessage: false)
                        }
                    }

                } catch {
                    print("❌ Failed during send flow: \(error.localizedDescription)")
                    await MainActor.run {
                            if let apiError = error as? ApiError, apiError.isOutOfCredits {
                                toastMessage = "You have reached your free limit please upgrade your plan."
                            } else {
                                toastMessage = error.localizedDescription
                            }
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
                        message: chatMessage.story
                    )
                    self.chatMessages.append(message)
                    self.currentMessageId = UUID()
                    self.currentMessage = ""
            }
        }
        
        func generateAIResponse(for text: String) async throws -> StoryCreateResponse {
            try await withCheckedThrowingContinuation { continuation in
                Streaming.generateResponse(text: text, conversationId: self.conversationId) { result in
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
            let chatMessage = StoryCreateResponse(status: "", conversationId: 0, title: "", story: text, model: "", storysource: "", intentDecisionSource: "")
            self.appendToCurrentMessage(chatMessage, isUserMessage: true)
        }
        
        
        /// Makes the avatar speak `text` verbatim — the replacement for the
        /// retired `streaming.task` / `task_type: "repeat"` call. Commands go
        /// out over the LiveKit data channel on the agent-control topic.
        private func speak(_ text: String) async throws {
            guard let session else { throw SessionError.missingSession(nil) }

            let payload: [String: Any] = [
                "event_id": UUID().uuidString,
                "event_type": "avatar.speak_text",
                "session_id": session.sessionId,
                "text": text
            ]
            let data = try JSONSerialization.data(withJSONObject: payload)
            try await room.localParticipant.publish(
                data: data,
                options: DataPublishOptions(topic: ApiConfig.agentControlTopic, reliable: true)
            )
        }

        /// Cuts the avatar off mid-sentence.
        func interrupt() {
            guard let session else { return }
            Task {
                let payload: [String: Any] = [
                    "event_id": UUID().uuidString,
                    "event_type": "avatar.interrupt",
                    "session_id": session.sessionId
                ]
                guard let data = try? JSONSerialization.data(withJSONObject: payload) else { return }
                try? await room.localParticipant.publish(
                    data: data,
                    options: DataPublishOptions(topic: ApiConfig.agentControlTopic, reliable: true)
                )
            }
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
