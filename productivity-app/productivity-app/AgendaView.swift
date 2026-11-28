//
//  AgendaView.swift
//  productivity-app
//
//  Created by csuftitan on 10/28/26.
//

import SwiftUI
import SwiftData

struct AgendaView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ContributionItem.createdAt, order: .reverse) private var items: [ContributionItem]
    @State private var showingAddSheet = false
    
    private var openItems: [ContributionItem] {
        items.filter { !$0.isCompleted }
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(openItems) { item in
                    HStack {
                        Image(systemName: item.category.symbolName)
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(item.category.color)
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading){
                            Text(item.title)
                            
                            Text(item.category.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(item.category.color.opacity(0.2))
                                .clipShape(Capsule())
                        }
                        
                        Spacer()
                        
                        Button {
                            withAnimation {
                                item.isCompleted = true
                            }
                        } label: {
                            Image(systemName: "circle")
                                .font(.title2)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .onDelete(perform: deleteItems)
            }
            .navigationTitle("Agenda")
            .toolbar {
                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddContributionView()
            }
            .overlay {
                if openItems.isEmpty {
                    ContentUnavailableView (
                        "All caught up",
                        systemImage: "checkmark.circle",
                        description: Text("Tap + to add something.")
                    )
                }
            }
        }
    }
    
    func deleteItems(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(openItems[index])
        }
    }
}

#Preview {
    AgendaView()
        .modelContainer(for: ContributionItem.self, inMemory: true)
}
