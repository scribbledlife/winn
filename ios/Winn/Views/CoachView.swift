import SwiftUI

struct CoachView: View {
    @Bindable var store: WinnStore
    var onOpenSettings: () -> Void

    @State private var inputText: String = ""
    @FocusState private var inputFocused: Bool

    private let quickPrompts = [
        "What should I eat tonight?",
        "How do I track progress without a scale?",
        "10m bedroom fat-burn",
        "IB stress, keep me locked in"
    ]

    private var hasKey: Bool {
        !store.geminiApiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 8) {
            // Mode pill
            HStack {
                Button {
                    HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                    onOpenSettings()
                } label: {
                    HStack(spacing: 6) {
                        Rectangle()
                            .fill(hasKey ? WinnColor.green : WinnColor.amber)
                            .frame(width: 6, height: 6)
                        Text(hasKey ? "GEMINI 2.5 FLASH // LIVE" : "LOCAL COACH // ADD KEY IN ⚙")
                            .font(WinnFont.mono(9, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(WinnColor.surface)
                    .overlay(Rectangle().stroke(WinnColor.border, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Spacer()
            }

            // Telemetry bar
            HStack {
                Text("STREAK \(store.cutStreak)D")
                Spacer()
                Text("TODAY \(store.state.daily.executionScore)%")
                Spacer()
                Text("RULES \(store.state.daily.rulesDoneCount)/3")
                Spacer()
                Text("FIT \(store.latestFitCheckIn?.fit.rawValue ?? "--")")
            }
            .font(WinnFont.mono(9))
            .foregroundStyle(WinnColor.muted)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color(red: 5 / 255, green: 5 / 255, blue: 5 / 255))
            .overlay(Rectangle().stroke(WinnColor.border, lineWidth: 1))

            // Messages stream
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 8) {
                        ForEach(store.state.coachMessages) { msg in
                            messageBubble(msg)
                                .id(msg.id)
                        }

                        if store.isCoachLoading {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("WINN // AI")
                                            .foregroundStyle(WinnColor.green)
                                        Spacer()
                                        Text("THINKING...")
                                            .foregroundStyle(WinnColor.muted)
                                    }
                                    .font(WinnFont.mono(8, weight: .bold))

                                    HStack(spacing: 6) {
                                        BlinkingLED(color: WinnColor.green, size: 7)
                                        Text("ANALYZING HABITS...")
                                            .font(WinnFont.mono(10.5))
                                            .foregroundStyle(.white)
                                    }
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 4 / 255, green: 8 / 255, blue: 5 / 255))
                                .overlay(Rectangle().stroke(WinnColor.green.opacity(0.35), lineWidth: 1))
                                .padding(.trailing, 14)
                                .id("loading-indicator")
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                .onChange(of: store.state.coachMessages.count) { _, _ in
                    if let last = store.state.coachMessages.last {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: store.isCoachLoading) { _, loading in
                    if loading {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo("loading-indicator", anchor: .bottom)
                        }
                    }
                }
            }

            // Quick prompts
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(quickPrompts, id: \.self) { qp in
                        Button(qp) {
                            inputFocused = false
                            Task {
                                await store.sendCoachPrompt(qp)
                            }
                        }
                        .font(WinnFont.mono(9))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .foregroundStyle(Color(red: 212 / 255, green: 212 / 255, blue: 212 / 255))
                        .background(Color(red: 10 / 255, green: 10 / 255, blue: 10 / 255))
                        .overlay(Rectangle().stroke(WinnColor.borderHi, lineWidth: 1))
                        .disabled(store.isCoachLoading)
                    }
                }
            }

            // Input bar
            HStack(spacing: 6) {
                TextField(
                    "",
                    text: $inputText,
                    prompt: Text("ASK ABOUT FAT LOSS, FOOD, IB...")
                        .foregroundStyle(WinnColor.muted)
                )
                .font(WinnFont.mono(11))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 9)
                .background(Color(red: 5 / 255, green: 5 / 255, blue: 5 / 255))
                .overlay(Rectangle().stroke(inputFocused ? WinnColor.green : WinnColor.borderHi, lineWidth: 1))
                .focused($inputFocused)
                .submitLabel(.send)
                .onSubmit { submitInput() }

                Button {
                    submitInput()
                } label: {
                    PixelIcons.send(size: 14)
                        .frame(height: 16)
                }
                .buttonStyle(PixelButtonStyle(variant: .primary))
                .disabled(store.isCoachLoading || inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(store.isCoachLoading || inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1)
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(WinnColor.black)
    }

    private func submitInput() {
        let text = inputText
        inputText = ""
        inputFocused = false
        Task {
            await store.sendCoachPrompt(text)
        }
    }

    private func messageBubble(_ msg: CoachMessage) -> some View {
        let isUser = msg.role == .user
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(isUser ? "YOU" : "WINN // AI")
                    .foregroundStyle(isUser ? WinnColor.muted : WinnColor.green)
                Spacer()
                Text(msg.timestamp)
                    .foregroundStyle(WinnColor.muted)
            }
            .font(WinnFont.mono(8, weight: .bold))

            Text(msg.text)
                .font(WinnFont.mono(11, weight: .regular))
                .lineSpacing(3)
                .foregroundStyle(Color(red: 236 / 255, green: 236 / 255, blue: 236 / 255))
                .textSelection(.enabled)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isUser ? Color(red: 18 / 255, green: 18 / 255, blue: 18 / 255) : Color(red: 4 / 255, green: 8 / 255, blue: 5 / 255))
        .overlay(
            Rectangle()
                .stroke(isUser ? WinnColor.borderHi : WinnColor.green.opacity(0.32), lineWidth: 1)
        )
        .padding(.leading, isUser ? 26 : 0)
        .padding(.trailing, isUser ? 0 : 12)
    }
}
