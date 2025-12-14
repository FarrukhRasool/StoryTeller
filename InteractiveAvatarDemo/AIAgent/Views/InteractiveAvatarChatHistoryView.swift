//
//  InteractiveAvatarChatHistoryView.swift
//  TodoPharma
//
//  Created by Farrukh on 20/07/2025.
//



import SwiftUI
import SDWebImageSwiftUI
import LiveKit


@available(iOS 15.0, *)

struct InteractiveAvatarChatHistoryView: View {
    
    private let scrollToBottomId: String = "scrollToBottomId"
    
    @EnvironmentObject private var viewModel: InteractiveAvatarView.ViewModel
    @Binding var isTextFieldFocus: Bool
    var height: CGFloat = 350
    
    var body: some View {
        ScrollViewReader { proxy in
            if #available(iOS 17.0, *) {
                ScrollView {
                    VStack(spacing: 0) {
                        HStack(alignment: .bottom) {
                            VStack(spacing: 8) {
                                ForEach(viewModel.chatMessages, id: \.self) { message in
                                    ChatMessageView(chatMessage: message)
                                }
                            }
                            .padding(8)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 250, alignment: .bottom)
                        Spacer().frame(height: 0).id(scrollToBottomId)
                    }
                }
//                .frame(maxHeight: isTextFieldFocus ? 150 : height, alignment: .bottom)
                .frame(maxHeight: height, alignment: .bottom)
                .onChange(of: viewModel.chatMessages) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
                .onAppear {
                    scrollToBottom(proxy: proxy)
                }
                .mask(LinearGradient(
                    gradient: Gradient(colors: [ Color.black.opacity(0), Color.black, Color.black ]),
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .opacity(viewModel.showChatHistory ? 1 : 0)
            } else {
                // Fallback on earlier versions
            }
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation {
                proxy.scrollTo(scrollToBottomId, anchor: .bottom)
            }
        }
    }
    
}
