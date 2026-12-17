//  HapticManager.swift
//  mrkd

import UIKit

struct Haptic {

    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func mark() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    static func resurface() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }

    static func pin() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }

    static func got() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }

    static func delete() {
        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
    }
}
