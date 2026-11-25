//
//  MenuBarView.swift
//  AllTheStats
//
//  Created by Robin Stahl on 26.11.26.
//

import SwiftUI
import AppKit

struct MenuBarView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 24))
                
                VStack(alignment: .leading) {
                    Text("AllTheStats")
                        .font(.headline)
                    
                    Text("System Overview")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                
                Circle()
                    .fill(.green)
                    .frame(width: 8, height: 8)
            }
            
            Divider()
            
            HStack(spacing: 12) {
                
                StatCardView(
                    title: "CPU",
                    value: "18 %",
                    symbol: "cpu"
                )
                
                StatCardView(
                    title: "RAM",
                    value: "8,4 GB",
                    symbol: "memorychip"
                                )
            }
            
            HStack(spacing: 12) {

                StatCardView(
                    title: "Speicher",
                    value: "256 GB",
                    symbol: "internaldrive"
                )

                StatCardView(
                    title: "Netzwerk",
                    value: "45 MB/s",
                    symbol: "network"
                )
            }
            
            Divider()
            
            HStack {
                Text("AllTheStats")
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
    }
}
