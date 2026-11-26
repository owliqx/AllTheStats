
import SwiftUI
import AppKit

struct MenuBarView: View {

    @StateObject private var stats = StatsMonitor()

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            // Header
            HStack {

                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 24))

                VStack(alignment: .leading) {
                    Text("AllTheStats")
                        .font(.headline)

                    Text("Systemübersicht")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Circle()
                    .fill(.green)
                    .frame(width: 8, height: 8)
            }

            Divider()

            // CPU und RAM
            HStack(spacing: 12) {

                StatCardView(
                    title: "CPU",
                    value: String(
                        format: "%.1f %%",
                        stats.cpuUsage
                    ),
                    symbol: "cpu"
                )

                StatCardView(
                    title: "RAM",
                    value: StatsFormatter.bytes(
                        stats.ramUsedBytes
                    ),
                    symbol: "memorychip"
                )
            }

            // Speicher und CPU-Kerne
            HStack(spacing: 12) {

                StatCardView(
                    title: "Speicher",
                    value: StatsFormatter.bytes(
                        stats.storageUsedBytes
                    ),
                    symbol: "internaldrive"
                )

                StatCardView(
                    title: "CPU-Kerne",
                    value: "\(stats.coreCount)",
                    symbol: "cpu"
                )
            }

            Divider()

            // Diagnose
            VStack(alignment: .leading, spacing: 4) {

                Text("DIAGNOSE")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)

                Text(stats.cpuStatus)
                Text(stats.ramStatus)
                Text(stats.storageStatus)
            }
            .font(.system(size: 10, design: .monospaced))
            .foregroundStyle(.secondary)
            .textSelection(.enabled)

            Divider()

            HStack {

                Text("Live-Systemdaten")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Beenden") {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .padding(16)
        .frame(width: 340)

        .task {

            while !Task.isCancelled {

                stats.refresh()

                try? await Task.sleep(
                    nanoseconds: 1_000_000_000
                )
            }
        }
    }
}
