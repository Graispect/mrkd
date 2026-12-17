//  ResurfaceView.swift
//  mrkd

import SwiftUI
import SwiftData

struct ResurfaceOverlay: View {

    @Environment(\.modelContext) private var modelContext

    let resurfaced: [Mark]
    let nudges: [Mark]
    let onDismiss: () -> Void

    @State private var currentIndex = 0
    @State private var appeared = false
    @State private var cardOffset: CGFloat = 0

    private var allItems: [(kind: ItemKind, mark: Mark)] {
        resurfaced.map { (.resurface, $0) } + nudges.map { (.nudge, $0) }
    }

    var body: some View {
        ZStack {
            // blurred backdrop
            Color.black.opacity(appeared ? 0.6 : 0)
                .ignoresSafeArea()
                .onTapGesture { close() }

            // blur layer
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(appeared ? 1 : 0)
                .ignoresSafeArea()
                .onTapGesture { close() }

            VStack {
                // x button
                HStack {
                    Spacer()
                    Button {
                        close()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18))
                            .foregroundStyle(MrkdTheme.textSub)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)

                Spacer()

                if allItems.isEmpty {
                    Text("nothing to see")
                        .font(MrkdTheme.vt(20))
                        .foregroundStyle(MrkdTheme.textSub)
                } else if currentIndex < allItems.count {
                    let item = allItems[currentIndex]

                    Group {
                        if item.kind == .resurface {
                            resurfaceCard(item.mark)
                        } else {
                            nudgeCard(item.mark)
                        }
                    }
                    .padding(.horizontal, 24)
                    .offset(y: appeared ? cardOffset : 80)
                    .opacity(appeared ? 1 : 0)
                    .gesture(
                        DragGesture()
                            .onChanged { v in cardOffset = v.translation.height * 0.4 }
                            .onEnded { v in
                                if v.translation.height < -60 {
                                    advanceWithDrift()
                                } else {
                                    withAnimation(.spring(response: 0.3)) { cardOffset = 0 }
                                }
                            }
                    )
                }

                Spacer()

                // progress dots
                if !allItems.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(0..<allItems.count, id: \.self) { i in
                            Circle()
                                .fill(i == currentIndex ? Color.white : Color.white.opacity(0.2))
                                .frame(width: 6, height: 6)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .padding(20)
        }
        .onAppear {
            Haptic.resurface()
            withAnimation(.easeOut(duration: 0.5)) {
                appeared = true
            }
        }
    }

    @ViewBuilder
    private func resurfaceCard(_ mark: Mark) -> some View {
        VStack(spacing: 20) {
            Text("from \(daysAgo(mark.createdAt)) days ago")
                .font(MrkdTheme.vt(16))
                .foregroundStyle(MrkdTheme.textSub)

            if let data = mark.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                    .clipShape(RoundedRectangle(cornerRadius: MrkdTheme.radiusControl))
            }

            Text(mark.note)
                .font(MrkdTheme.vt(24))
                .foregroundStyle(MrkdTheme.textMain)
                .multilineTextAlignment(.center)

            if let name = mark.locationName {
                Text(name)
                    .font(MrkdTheme.vt(16))
                    .foregroundStyle(MrkdTheme.lightGray)
            }

            Text(mark.createdAt, style: .date)
                .font(MrkdTheme.vt(14))
                .foregroundStyle(MrkdTheme.textSub)

            Button {
                ResurfaceManager.markAsResurfaced(mark)
                advanceWithDrift()
            } label: {
                Text("seen")
                    .font(MrkdTheme.vt(20))
                    .foregroundStyle(MrkdTheme.textMain)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 9)
                    .frame(minHeight: 44)
                    .background(MrkdTheme.buttonBG)
                    .overlay(
                        RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                            .stroke(MrkdTheme.beenColor.opacity(0.4), lineWidth: 1)
                    )
                    .cornerRadius(MrkdTheme.radiusControl)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .background(MrkdTheme.cardDark)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(MrkdTheme.hairline, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.4), radius: 20, y: 8)
    }

    @ViewBuilder
    private func nudgeCard(_ mark: Mark) -> some View {
        VStack(spacing: 20) {
            Text("still want this?")
                .font(MrkdTheme.vt(22))
                .foregroundStyle(MrkdTheme.wantColor)

            Text(mark.note)
                .font(MrkdTheme.vt(24))
                .foregroundStyle(MrkdTheme.textMain)
                .multilineTextAlignment(.center)

            if let data = mark.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: MrkdTheme.radiusControl))
            }

            Text("added \(daysAgo(mark.createdAt)) days ago")
                .font(MrkdTheme.vt(14))
                .foregroundStyle(MrkdTheme.textSub)

            HStack(spacing: 12) {
                Button {
                    ResurfaceManager.nudgeAccepted(mark)
                    advanceWithDrift()
                } label: {
                    HStack(spacing: 6) {
                        Image("stillwant")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 18, height: 18)
                        Text("yes")
                            .font(MrkdTheme.vt(20))
                            .foregroundStyle(MrkdTheme.textMain)
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 9)
                    .frame(minHeight: 44)
                    .background(MrkdTheme.buttonBG)
                    .overlay(
                        RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                            .stroke(MrkdTheme.blue.opacity(0.4), lineWidth: 1)
                    )
                    .cornerRadius(MrkdTheme.radiusControl)
                }
                .buttonStyle(.plain)

                Button {
                    modelContext.delete(mark)
                    Haptic.delete()
                    advanceWithDrift()
                } label: {
                    Text("no")
                        .font(MrkdTheme.vt(20))
                        .foregroundStyle(MrkdTheme.textSub)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 9)
                        .frame(minHeight: 44)
                        .background(MrkdTheme.buttonBG)
                        .overlay(
                            RoundedRectangle(cornerRadius: MrkdTheme.radiusControl)
                                .stroke(MrkdTheme.hairline, lineWidth: 1)
                        )
                        .cornerRadius(MrkdTheme.radiusControl)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
        .background(MrkdTheme.cardDark)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(MrkdTheme.hairline, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.4), radius: 20, y: 8)
    }

    private func advanceWithDrift() {
        withAnimation(.easeIn(duration: 0.25)) {
            cardOffset = -120
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if currentIndex + 1 < allItems.count {
                cardOffset = 80
                currentIndex += 1
                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                    cardOffset = 0
                }
            } else {
                close()
            }
        }
    }

    private func close() {
        withAnimation(.easeIn(duration: 0.3)) {
            appeared = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onDismiss()
        }
    }

    private func daysAgo(_ date: Date) -> Int {
        Calendar.current.dateComponents([.day], from: date, to: Date()).day ?? 0
    }
}

private enum ItemKind {
    case resurface
    case nudge
}
