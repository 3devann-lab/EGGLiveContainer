//
//  EggGate.swift
//  LiveContainer
//

import SwiftUI

enum EggLock {
	static var isUnlocked = false
}

struct EggGate<Content: View>: View {
	@ViewBuilder var content: () -> Content

	@State private var isUnlocked = EggLock.isUnlocked
	@State private var pendingURLs: [URL] = []

	var body: some View {
		Group {
			if isUnlocked {
				content()
					.transition(.opacity)
			} else {
				EggClickerView {
					EggLock.isUnlocked = true
					withAnimation(.easeInOut(duration: 0.35)) { isUnlocked = true }
					replayPendingURLs()
				}
				.transition(.opacity)
				.onOpenURL { url in
					pendingURLs.append(url)
				}
			}
		}
	}

	private func replayPendingURLs() {
		let urls = pendingURLs
		pendingURLs.removeAll()
		guard !urls.isEmpty else { return }
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
			for url in urls where !url.isFileURL {
				UIApplication.shared.open(url)
			}
		}
	}
}
