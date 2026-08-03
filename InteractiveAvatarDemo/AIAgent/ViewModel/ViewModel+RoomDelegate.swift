//
//  ViewModel+RoomDelegate.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//
import SwiftUI
import LiveKit
import AVFoundation
import Combine

extension InteractiveAvatarView.ViewModel: RoomDelegate {
    
    func room(_ room: Room, didUpdateConnectionState connectionState: ConnectionState, from oldValue: ConnectionState) {
        Task.detached { @MainActor [weak self] in
            guard let self else { return }
            self.roomConnectionState = connectionState
            if case .disconnected = connectionState,
               let error = room.disconnectError,
               error.type != .cancelled
            {
                self.errorMessage = error.message
            }
        }
    }


    func room(_: Room, participant _: RemoteParticipant?, didReceiveData data: Data, forTopic topic: String, encryptionType _: EncryptionType) {
        // LiveAvatar multiplexes by topic; everything we care about arrives on
        // the agent-response channel.
        guard topic == ApiConfig.agentResponseTopic else { return }

        do {
            let decoder = StreamingEventDecoder()
            let event = try decoder.decodeMessage(data)

            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                switch event {
                case let avatarStartTalkingEvent as AvatarStartTalkingEvent:
                    self.avatarTalkingEvents.append(avatarStartTalkingEvent)

                case let avatarStopTalkingEvent as AvatarStopTalkingEvent:
                    self.avatarTalkingEvents.removeAll { $0.taskId == avatarStopTalkingEvent.taskId }
                    // A finished utterance closes out whatever transcript we
                    // accumulated for it.
                    self.currentMessageId = UUID()
                    self.currentMessage = ""

                case let messageEvent as AvatarTalkingMessageEvent:
                    // Chunks accumulate; the final event carries the whole
                    // utterance, so it replaces rather than appends.
                    if messageEvent.isFinal {
                        self.currentMessage = messageEvent.message
                    } else {
                        self.currentMessage += messageEvent.message.hasPrefix(" ") || self.currentMessage.isEmpty
                            ? messageEvent.message
                            : " " + messageEvent.message
                    }

                case is UserStartTalkingEvent:
                    self.isUserTalking = true

                case is UserStopTalkingEvent:
                    self.isUserTalking = false

                case let userMessage as UserTalkingMessageEvent:
                    if userMessage.isFinal {
                        self.transcript = userMessage.message
                    }

                case let stopped as SessionStoppedEvent:
                    print("Session stopped: \(stopped.reason ?? "unknown")")
                    self.hasFinishedSession = true

                default: ()
                }
            }
        } catch {
            // Unknown event types are expected as LiveAvatar adds new ones.
            if case StreamingEventDecoder.MessageError.unknownEventType = error { return }
            print("Failed to decode message: \(error)")
        }
    }
    
    func room(_: Room, participant _: LocalParticipant, didPublishTrack publication: LocalTrackPublication) { }
    
    func room(_ room: Room, localParticipant: LocalParticipant, didFailToPublish track: LocalTrackPublication, error: Error) { }
    
    func room(_ room: Room, participant: RemoteParticipant, didSubscribeTrack publication: RemoteTrackPublication) {
        // `interactiveAvatar` and `shouldShowRoomView` are computed from the
        // room's publications, which SwiftUI can't observe on its own. The
        // avatar's video track lands after the room connects, so nudge the view
        // to re-evaluate once it does.
        Task { @MainActor [weak self] in
            self?.objectWillChange.send()
        }
    }

    func room(_ room: Room, participant: RemoteParticipant, didUnsubscribeTrack publication: RemoteTrackPublication) {
        Task { @MainActor [weak self] in
            self?.objectWillChange.send()
        }
    }

    func room(_ room: Room, participantDidConnect participant: RemoteParticipant) {
        Task { @MainActor [weak self] in
            self?.objectWillChange.send()
        }
    }

    func room(_ room: Room, participantDidDisconnect participant: RemoteParticipant) {
        Task { @MainActor [weak self] in
            self?.objectWillChange.send()
        }
    }
    
    func room(_ room: Room, participant: LocalParticipant, remoteDidSubscribeTrack publication: LocalTrackPublication) { }
    
    func room(_ room: Room, participant: LocalParticipant, didUnpublishTrack publication: LocalTrackPublication) { }

    func room(_: Room, participant _: Participant, trackPublication _: TrackPublication, didReceiveTranscriptionSegments segments: [TranscriptionSegment]) { }
    
    func room(_: Room, trackPublication _: TrackPublication, didUpdateE2EEState state: E2EEState) { }

    func room(_ room: Room, participant: Participant, didUpdatePermissions permissions: ParticipantPermissions) { }
}
