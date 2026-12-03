import Combine
import SwiftUI

enum WinnTab: String, CaseIterable {
    case today = "TODAY"
    case focus = "FOCUS"
    case coach = "COACH"
}

struct ContentView: View {
    @Bindable var store: WinnStore

    @State private var activeTab: WinnTab = .today
    @State private var showCheckInSheet: Bool = false
    @State private var showSettingsSheet: Bool = false

    private let ticker = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    private var onTrack: Bool {
        store.state.daily.executionScore >= 75
    }

    var body: some View {
        VStack(spacing: 0) {
            appHeader
            tabContent
            bottomNavBar
        }
        .background(WinnColor.black.ignoresSafeArea())
        .onReceive(ticker) { now in
            store.syncActiveTimers(now: now)
        }
        .sheet(isPresented: $showCheckInSheet) {
            CheckInSheet(store: store)
        }
        .sheet(isPresented: $showSettingsSheet) {
            SettingsSheet(store: store)
        }
    }

    private var appHeader: some View {
        HStack {
            HStack(spacing: 10) {
                Text("WINN")
                    .font(WinnFont.pixel(20, bold: true))
                    .tracking(1.6)
                    .foregroundStyle(.white)

                HStack(spacing: 5) {
                    BlinkingLED(color: onTrack ? WinnColor.green : WinnColor.amber, size: 5)
                    Text(onTrack ? "ON TRACK" : "LOCK IN")
                        .font(WinnFont.mono(9, weight: .bold))
                        .tracking(0.6)
                }
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .foregroundStyle(onTrack ? WinnColor.green : WinnColor.amber)
                .background(onTrack ? WinnColor.greenDim : WinnColor.amberDim)
                .overlay(
                    Rectangle()
                        .stroke((onTrack ? WinnColor.green : WinnColor.amber).opacity(0.35), lineWidth: 1)
                )
            }

            Spacer()

            Button {
                HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
                showSettingsSheet = true
            } label: {
                PixelIcons.gear(size: 16)
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(WinnColor.surface)
                    .overlay(Rectangle().stroke(WinnColor.border, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(WinnColor.black)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(WinnColor.border)
                .frame(height: 1)
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        Group {
            switch activeTab {
            case .today:
                TodayView(store: store) {
                    showCheckInSheet = true
                }
            case .focus:
                FocusView(store: store) {
                    withAnimation(.easeOut(duration: 0.16)) {
                        activeTab = .today
                    }
                }
            case .coach:
                CoachView(store: store) {
                    showSettingsSheet = true
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var bottomNavBar: some View {
        HStack(spacing: 0) {
            navButton(.today) { PixelIcons.scale(size: 16) }
            navButton(.focus) { PixelIcons.timer(size: 16) }
            navButton(.coach) { PixelIcons.terminal(size: 16) }
        }
        .background(Color(red: 4 / 255, green: 4 / 255, blue: 4 / 255))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(WinnColor.border)
                .frame(height: 1)
        }
    }

    private func navButton<Icon: View>(_ tab: WinnTab, @ViewBuilder icon: () -> Icon) -> some View {
        let isActive = activeTab == tab
        return Button {
            guard activeTab != tab else { return }
            HapticsManager.shared.light(sound: store.state.settings.soundEnabled)
            withAnimation(.easeOut(duration: 0.15)) {
                activeTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                icon()
                Text(tab.rawValue)
                    .font(WinnFont.mono(9, weight: .bold))
                    .tracking(0.8)
            }
            .foregroundStyle(isActive ? WinnColor.green : WinnColor.muted)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(isActive ? WinnColor.green.opacity(0.05) : .clear)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(isActive ? WinnColor.green : .clear)
                    .frame(height: 2)
            }
        }
        .buttonStyle(.plain)
    }
}
