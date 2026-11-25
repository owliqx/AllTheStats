//
//  StatCardView.swift
//  AllTheStats
//
//  Created by Robin Stahl on 26.11.26.
//
import SwiftUI

struct StatCardView: View {
    
    let title: String
    let value: String
    let symbol: String
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 8) {
            
            Label(title, systemImage: symbol)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.semibold)
            
        }
        
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            .quaternary,
            in: RoundedRectangle(cornerRadius: 12)
        )
    }
}
