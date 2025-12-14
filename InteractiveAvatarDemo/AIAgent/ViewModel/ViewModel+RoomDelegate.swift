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


    func room(_: Room, participant _: RemoteParticipant?, didReceiveData data: Data, forTopic _: String, encrypted: Bool) {
        do {
            let decoder = StreamingEventDecoder()
            let event = try decoder.decodeMessage(data)
            var isTalkingEnded: Bool = false
            var isUserMessage: Bool = false
            
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                switch event {
                case let avatarStartTalkingEvent as AvatarStartTalkingEvent:
                    self.avatarTalkingEvents.append(avatarStartTalkingEvent)
                case let avatarStopTalkingEvent as AvatarStopTalkingEvent:
                    self.avatarTalkingEvents.removeAll { $0.taskId == avatarStopTalkingEvent.taskId }
                case let messageEvent as AvatarTalkingMessageEvent:
                    self.currentMessage += messageEvent.message
                    print(messageEvent.message)
                case is AvatarTalkingEndEvent:
                    isTalkingEnded = true
                case is UserStartTalkingEvent:
                    print("Speak ended...")
                case is UserStopTalkingEvent:
                    print("Speaks ended...")
                case let userMessage as UserTalkingMessageEvent:
                    print(userMessage.message)
                    self.currentMessage += userMessage.message
                case is UserTalkingEndEvent:
                    isUserMessage = true
                    isTalkingEnded = true
                default: ()
                }
                
                if isTalkingEnded {
                    self.currentMessageId = UUID()
                    self.currentMessage = ""
                   
                }
            }
        } catch {
            print("Failed to decode message: \(error)")
        }
    }
    
    func room(_: Room, participant _: LocalParticipant, didPublishTrack publication: LocalTrackPublication) { }
    
    func room(_ room: Room, localParticipant: LocalParticipant, didFailToPublish track: LocalTrackPublication, error: Error) { }
    
    func room(_ room: Room, participant: RemoteParticipant, didSubscribeTrack publication: RemoteTrackPublication) { }
    
    func room(_ room: Room, participant: LocalParticipant, remoteDidSubscribeTrack publication: LocalTrackPublication) { }
    
    func room(_ room: Room, participant: LocalParticipant, didUnpublishTrack publication: LocalTrackPublication) { }

    func room(_: Room, participant _: Participant, trackPublication _: TrackPublication, didReceiveTranscriptionSegments segments: [TranscriptionSegment]) { }
    
    func room(_: Room, trackPublication _: TrackPublication, didUpdateE2EEState state: E2EEState) { }

    func room(_ room: Room, participant: Participant, didUpdatePermissions permissions: ParticipantPermissions) { }
}
