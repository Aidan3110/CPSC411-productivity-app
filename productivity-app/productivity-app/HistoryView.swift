//
//  HistoryView.swift
//  productivity-app
//
//  Created by csuftitan on 12/3/26.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \ContributionItem.createdAt, order: .reverse) private var items: [ContributionItem]
    
    private var groupedByDay: [(day: Date, items: [ContributionItem])] {
        let groups = Dictionary(grouping: items) { item in
            Calendar.current.startOfDay(for: item.createdAt)
        }
        
        return groups
            .sorted { $0.key > $1.key }
            .map { (day: $0.key, items: $0.value)}
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(groupedByDay, id: \.day) { group in
                    Section(group.day.formatted(date: .abbreviated, time: .omitted)) {
                        ForEach(group.items) { item in
                            HStack {
                                Text(item.title)
                                Spacer()
                                
                                if item.isCompleted {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                }
                                
                                Text(item.category.rawValue)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            
            .navigationTitle("History")
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView("No history yet", systemImage: "clock")
                }
            }
        }
    }
}
#Preview {
    HistoryView()
        .modelContainer(for: ContributionItem.self, inMemory: true)
}

