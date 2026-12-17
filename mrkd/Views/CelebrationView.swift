//  CelebrationView.swift
//  mrkd

import SwiftUI

private let dupeRotations: [Double] = [7, 12, 16, 19, 21, 33, 37]

private let confettiColors: [Color] = [
    Color(red: 0.0, green: 0.0, blue: 1.0),    // blue
    Color(red: 0.53, green: 0.81, blue: 0.98),  // baby blue
    Color(red: 0.53, green: 0.81, blue: 1.0),   // sky blue
    Color(red: 0.0, green: 1.0, blue: 0.2),     // neon green
    Color(red: 1.0, green: 0.1, blue: 0.1),     // neon red
    Color(red: 0.0, green: 0.6, blue: 1.0),     // neon blue
    Color(red: 0.9, green: 1.0, blue: 0.0),     // neon yellow
    Color(red: 1.0, green: 0.2, blue: 0.6),     // neon pink
    Color(red: 1.0, green: 0.71, blue: 0.76),   // baby pink
]

// MARK: - ꩜ burst (for been / will / want)

struct StarBurstView: View {

    let color: Color
    @State private var particles: [SymbolParticle] = []
    @State private var timer: Timer?
    @State private var elapsed: Double = 0

    private let symbols = "꩜𖦹಄࿔"

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { _ in
                Canvas { context, size in
                    for p in particles {
                        var ctx = context
                        ctx.opacity = p.opacity
                        ctx.translateBy(x: p.x, y: p.y)
                        ctx.rotate(by: .degrees(p.rotation))

                        let sym = String(symbols.randomElement() ?? "꩜")
                        let resolved = ctx.resolve(Text(sym).font(.system(size: p.size)).foregroundColor(p.color))
                        ctx.draw(resolved, at: .zero)

                        for i in 0..<7 {
                            var dCtx = context
                            dCtx.opacity = p.opacity * (0.3 - Double(i) * 0.03)
                            dCtx.translateBy(x: p.x, y: p.y)
                            dCtx.rotate(by: .degrees(p.rotation + dupeRotations[i]))
                            let dupe = dCtx.resolve(Text("꩜").font(.system(size: p.size)).foregroundColor(p.color))
                            dCtx.draw(dupe, at: .zero)
                        }
                    }
                }
            }
            .onAppear { launch(width: geo.size.width) }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onDisappear { timer?.invalidate() }
    }

    private func launch(width: CGFloat) {
        let screenW = width

        particles = (0..<37).map { _ in
            SymbolParticle(
                x: CGFloat.random(in: 20...screenW - 20),
                y: -CGFloat.random(in: 20...120),
                targetX: 0, targetY: 0,
                size: CGFloat.random(in: 14...36),
                color: [color, color.opacity(0.7), .white.opacity(0.8)].randomElement()!,
                rotation: Double.random(in: 0...360),
                targetRotation: 0,
                opacity: 1,
                vy: Double.random(in: 200...500),
                spinRate: Double.random(in: 60...200) * (Bool.random() ? 1 : -1),
                swayPhase: Double.random(in: 0...(.pi * 2)),
                swayAmount: CGFloat.random(in: 20...60)
            )
        }

        let dt = 1.0 / 60.0
        timer = Timer.scheduledTimer(withTimeInterval: dt, repeats: true) { _ in
            elapsed += dt

            for i in particles.indices {
                particles[i].y += CGFloat(particles[i].vy * dt)
                particles[i].x += sin(elapsed * 2.0 + particles[i].swayPhase) * particles[i].swayAmount * CGFloat(dt)
                particles[i].rotation += particles[i].spinRate * dt
            }

            if elapsed > 1.0 {
                for i in particles.indices {
                    particles[i].opacity = max(0, particles[i].opacity - dt * 1.5)
                }
            }

            if elapsed > 1.8 {
                timer?.invalidate()
            }
        }
    }
}

// MARK: - iMessage paper confetti (for got)

struct ConfettiCanvasView: View {

    @State private var pieces: [ConfettiPiece] = []
    @State private var timer: Timer?
    @State private var elapsed: Double = 0

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { _ in
                Canvas { context, size in
                    for piece in pieces {
                        let scaleX = abs(cos(piece.flipX * .pi / 180))
                        let scaleY = abs(cos(piece.flipY * .pi / 180))
                        let w = max(piece.width * scaleX, 1)
                        let h = max(piece.height * scaleY, 1)

                        var ctx = context
                        ctx.opacity = piece.opacity
                        ctx.translateBy(x: piece.x, y: piece.y)
                        ctx.rotate(by: .degrees(piece.rotation))
                        ctx.fill(
                            Path(roundedRect: CGRect(x: -w/2, y: -h/2, width: w, height: h), cornerRadius: 1),
                            with: .color(piece.color)
                        )
                    }
                }
            }
            .onAppear { launch(size: geo.size) }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onDisappear { timer?.invalidate() }
    }

    private func launch(size: CGSize) {
        let screenW = size.width
        let screenH = size.height
        let centerX = screenW / 2

        pieces = (0..<222).map { _ in
            let angle = Double.random(in: -85 ..< -25) * .pi / 180
            let speed = CGFloat.random(in: 900...1500)

            return ConfettiPiece(
                x: centerX + CGFloat.random(in: -40...40),
                y: screenH + 20,
                vx: cos(angle) * Double(speed) * (Bool.random() ? 1 : -1),
                vy: sin(angle) * Double(speed),
                width: CGFloat.random(in: 5...12),
                height: CGFloat.random(in: 12...26),
                color: confettiColors.randomElement()!,
                rotation: Double.random(in: 0...360),
                spinRate: Double.random(in: 200...700) * (Bool.random() ? 1 : -1),
                flipX: Double.random(in: 0...360),
                flipXRate: Double.random(in: 300...1000),
                flipY: Double.random(in: 0...360),
                flipYRate: Double.random(in: 300...1000),
                swayPhase: Double.random(in: 0...(.pi * 2)),
                swayAmount: CGFloat.random(in: 30...90),
                opacity: 1
            )
        }

        let dt = 1.0 / 60.0
        timer = Timer.scheduledTimer(withTimeInterval: dt, repeats: true) { _ in
            elapsed += dt
            let gravity: Double = 550

            for i in pieces.indices {
                pieces[i].vy += gravity * dt
                pieces[i].x += CGFloat(pieces[i].vx * dt)
                pieces[i].y += CGFloat(pieces[i].vy * dt)
                pieces[i].x += sin(elapsed * 2.5 + pieces[i].swayPhase) * pieces[i].swayAmount * CGFloat(dt)
                pieces[i].vx *= 0.994
                pieces[i].rotation += pieces[i].spinRate * dt
                pieces[i].flipX += pieces[i].flipXRate * dt
                pieces[i].flipY += pieces[i].flipYRate * dt
            }

            if elapsed > 5.0 {
                for i in pieces.indices {
                    pieces[i].opacity = max(0, pieces[i].opacity - dt * 1.0)
                }
            }

            if elapsed > 7.0 {
                timer?.invalidate()
            }
        }
    }
}

struct GotCelebrationView: View {

    var markType: MarkType = .got
    let onDone: () -> Void

    @State private var showGlitch = true
    @State private var showContent = false
    @State private var showConfetti = false
    @State private var glitchOffset: CGFloat = 0
    @State private var glitchTimer: Timer?

    var body: some View {
        ZStack {
            MrkdTheme.bg.ignoresSafeArea()

            if showGlitch {
                ZStack {
                    Text(markType.rawValue)
                        .font(MrkdTheme.vt(80))
                        .foregroundStyle(markType == .been ? MrkdTheme.neonBlue : MrkdTheme.neonGreen)
                        .offset(x: glitchOffset, y: -2)
                        .opacity(0.7)

                    Text(markType.rawValue)
                        .font(MrkdTheme.vt(80))
                        .foregroundStyle(MrkdTheme.neonPink)
                        .offset(x: -glitchOffset, y: 2)
                        .opacity(0.7)

                    Text(markType.rawValue)
                        .font(MrkdTheme.vt(80))
                        .foregroundStyle(MrkdTheme.textMain)
                }
            }

            if showConfetti {
                ConfettiCanvasView()
            }

            if showContent {
                VStack(spacing: 16) {
                    Text(markType == .been ? "you been there" : "you got it")
                        .font(MrkdTheme.vt(36))
                        .foregroundStyle(markType == .been ? MrkdTheme.beenColor : MrkdTheme.gotColor)

                    Text("mrkd")
                        .font(MrkdTheme.vt(20))
                        .foregroundStyle(MrkdTheme.textSub)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
        .onAppear {
            runGlitch()
        }
        .onDisappear {
            glitchTimer?.invalidate()
            glitchTimer = nil
        }
        .onTapGesture {
            onDone()
        }
    }

    private func runGlitch() {
        Haptic.got()

        glitchTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            glitchOffset = CGFloat.random(in: -8...8)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            glitchTimer?.invalidate()
            glitchTimer = nil
            showGlitch = false
            showConfetti = true

            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showContent = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) {
                onDone()
            }
        }
    }
}

// MARK: - Data types

struct SymbolParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var targetX: CGFloat
    var targetY: CGFloat
    var size: CGFloat
    var color: Color
    var rotation: Double
    var targetRotation: Double
    var opacity: Double
    var vy: Double = 0
    var spinRate: Double = 0
    var swayPhase: Double = 0
    var swayAmount: CGFloat = 0
}

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: Double
    var vy: Double
    var width: CGFloat
    var height: CGFloat
    var color: Color
    var rotation: Double
    var spinRate: Double
    var flipX: Double
    var flipXRate: Double
    var flipY: Double
    var flipYRate: Double
    var swayPhase: Double
    var swayAmount: CGFloat
    var opacity: Double
}
