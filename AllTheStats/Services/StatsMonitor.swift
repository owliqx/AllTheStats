
import Foundation
import Combine
import Darwin

@MainActor
final class StatsMonitor: ObservableObject {

    // MARK: - Published Properties

    @Published private(set) var cpuUsage: Double = 0

    @Published private(set) var ramUsedBytes: UInt64 = 0
    @Published private(set) var ramTotalBytes: UInt64 =
        ProcessInfo.processInfo.physicalMemory

    @Published private(set) var storageUsedBytes: UInt64 = 0
    @Published private(set) var storageTotalBytes: UInt64 = 0

    @Published private(set) var coreCount: Int =
        ProcessInfo.processInfo.activeProcessorCount

    // Diagnoseinformationen
    @Published private(set) var cpuStatus = "Warte auf Messung"
    @Published private(set) var ramStatus = "Warte auf Messung"
    @Published private(set) var storageStatus = "Warte auf Messung"

    // MARK: - Internal Properties

    private var previousCPUTicks: [UInt64]?
    private var lastStorageUpdate = Date.distantPast

    // MARK: - Refresh

    func refresh() {
        updateCPU()
        updateRAM()

        if Date().timeIntervalSince(lastStorageUpdate) >= 15 {
            updateStorage()
            lastStorageUpdate = Date()
        }
    }

    // MARK: - CPU

    private func updateCPU() {

        var statistics = host_cpu_load_info_data_t()

        let capacity =
            MemoryLayout<host_cpu_load_info_data_t>.size /
            MemoryLayout<integer_t>.size

        var count = mach_msg_type_number_t(capacity)

        let host = mach_host_self()

        defer {
            mach_port_deallocate(mach_task_self_, host)
        }

        let result = withUnsafeMutablePointer(to: &statistics) { pointer in

            pointer.withMemoryRebound(
                to: integer_t.self,
                capacity: capacity
            ) {
                host_statistics(
                    host,
                    HOST_CPU_LOAD_INFO,
                    $0,
                    &count
                )
            }
        }

        guard result == KERN_SUCCESS else {
            previousCPUTicks = nil
            cpuStatus = "Fehler: \(result)"
            print("AllTheStats CPU Fehler: \(result)")
            return
        }

        let currentTicks: [UInt64] = [
            UInt64(statistics.cpu_ticks.0),
            UInt64(statistics.cpu_ticks.1),
            UInt64(statistics.cpu_ticks.2),
            UInt64(statistics.cpu_ticks.3)
        ]

        guard let previous = previousCPUTicks else {
            previousCPUTicks = currentTicks
            cpuStatus = "Erste Messung gespeichert"
            return
        }

        previousCPUTicks = currentTicks

        let differences = zip(currentTicks, previous)
            .map { $0.0 &- $0.1 }

        let totalTicks = differences.reduce(UInt64(0), +)

        guard totalTicks > 0 else {
            cpuStatus = "Keine Tick-Differenz"
            return
        }

        // CPU_STATE_IDLE entspricht Index 2
        let idleTicks = Double(differences[2])

        let usage = (
            1.0 - idleTicks / Double(totalTicks)
        ) * 100

        cpuUsage = min(100, max(0, usage))

        cpuStatus = "OK | Delta: \(totalTicks) Ticks"
    }

    // MARK: - RAM

    private func updateRAM() {

        var statistics = vm_statistics64_data_t()

        // Vollständige Strukturgröße in integer_t-Einheiten
        let capacity =
            MemoryLayout<vm_statistics64_data_t>.size /
            MemoryLayout<integer_t>.size

        var count = mach_msg_type_number_t(capacity)

        var pageSize: vm_size_t = 0

        let host = mach_host_self()

        defer {
            mach_port_deallocate(mach_task_self_, host)
        }

        guard host_page_size(host, &pageSize) == KERN_SUCCESS,
              pageSize > 0 else {

            ramStatus = "Page Size Fehler"
            return
        }

        let result = withUnsafeMutablePointer(to: &statistics) { pointer in

            pointer.withMemoryRebound(
                to: integer_t.self,
                capacity: capacity
            ) {
                host_statistics64(
                    host,
                    HOST_VM_INFO64,
                    $0,
                    &count
                )
            }
        }

        guard result == KERN_SUCCESS else {
            ramStatus = "Fehler: \(result)"
            print("AllTheStats RAM Fehler: \(result)")
            return
        }

        // Speicherberechnung in Speicherseiten
        let usedPages =
            Double(statistics.internal_page_count) +
            Double(statistics.wire_count) +
            Double(statistics.compressor_page_count) -
            Double(statistics.purgeable_count)

        let usedBytes = max(
            0,
            usedPages * Double(pageSize)
        )

        let totalBytes = ProcessInfo.processInfo.physicalMemory

        ramTotalBytes = totalBytes

        ramUsedBytes = UInt64(
            min(Double(totalBytes), usedBytes)
        )

        ramStatus = """
        OK | Internal: \(statistics.internal_page_count) \
        | Wired: \(statistics.wire_count) \
        | Compressor: \(statistics.compressor_page_count) \
        | Purgeable: \(statistics.purgeable_count)
        """

    }

    // MARK: - Storage

    private func updateStorage() {

        let homeDirectory =
            FileManager.default.homeDirectoryForCurrentUser

        let keys: Set<URLResourceKey> = [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityKey
        ]

        do {

            let values = try homeDirectory.resourceValues(
                forKeys: keys
            )

            guard let total = values.volumeTotalCapacity,
                  let available = values.volumeAvailableCapacity,
                  total > 0 else {

                storageStatus = "Speicherdaten nicht verfügbar"
                return
            }

            storageTotalBytes = UInt64(total)

            storageUsedBytes = UInt64(
                max(0, total - available)
            )

            storageStatus = "OK"

        } catch {

            storageStatus = "Fehler: \(error.localizedDescription)"
            print("AllTheStats Storage Fehler: \(error)")
        }
    }
}


// MARK: - Formatting

enum StatsFormatter {

    static func bytes(_ bytes: UInt64) -> String {

        ByteCountFormatter.string(
            fromByteCount: Int64(clamping: bytes),
            countStyle: .memory
        )
    }
}
