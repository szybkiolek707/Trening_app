import SwiftUI
import UIKit

struct RestTimerBar: View {
    let restEndDate: Date?
    let defaultDurationSeconds: Int
    let onStart: (Int) -> Void
    let onAdjust: (Int) -> Void
    let onStop: () -> Void

    @State private var didNotifyFinished = false

    private let quickPresets = [60, 90, 120]

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { context in
            let remaining = restEndDate.map { max(0, Int(ceil($0.timeIntervalSince(context.date)))) }
            let isRunning = (remaining ?? 0) > 0
            let isFinished = restEndDate != nil && !isRunning

            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: isFinished ? "bell.badge.fill" : "timer")
                        .font(.title3)
                        .foregroundStyle(isFinished ? .green : Color.accentColor)

                    if let remaining, isRunning {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Przerwa")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(Formatting.duration(from: remaining))
                                .font(.title2.weight(.bold))
                                .monospacedDigit()
                        }
                    } else if isFinished {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Przerwa zakończona")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.green)
                            Text("Czas na kolejną serię")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Timer przerwy")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(Formatting.duration(from: defaultDurationSeconds))
                                .font(.headline)
                                .monospacedDigit()
                        }
                    }

                    Spacer()

                    if isRunning {
                        HStack(spacing: 6) {
                            Button("-15s") {
                                onAdjust(-15)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button("+15s") {
                                onAdjust(15)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            Button {
                                onStop()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                            .controlSize(.small)
                            .accessibilityLabel("Zatrzymaj timer")
                        }
                    } else if isFinished {
                        Button("OK") {
                            onStop()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        .controlSize(.small)
                    } else {
                        HStack(spacing: 6) {
                            ForEach(quickPresets, id: \.self) { preset in
                                Button(Formatting.duration(from: preset)) {
                                    onStart(preset)
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .tint(defaultDurationSeconds == preset ? .accentColor : .secondary)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
            .overlay(alignment: .top) {
                Divider()
            }
            .onChange(of: isFinished) { _, finished in
                if finished && !didNotifyFinished {
                    didNotifyFinished = true
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                } else if !finished {
                    didNotifyFinished = false
                }
            }
        }
    }
}
