//
//  AddContributionView.swift
//  productivity-app
//
//  Created by csuftitan on 11/26/26.
//

import SwiftUI
import SwiftData

struct AddContributionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var category: ItemCategory = .personal
    @State private var hasDueDate = false
    @State private var dueDate = Date.now
    
    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("What did you do or plan to do?", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(ItemCategory.allCases) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    Toggle("Has due date", isOn: $hasDueDate)
                    if hasDueDate {
                        DatePicker("Due", selection: $dueDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("Add Contribution")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
   
    func save() {
        let item = ContributionItem(
            title: title,
            category: category,
            dueDate: hasDueDate ? dueDate: nil
        )
        modelContext.insert(item)
        dismiss()
    }
}

#Preview {
    AddContributionView()
        .modelContainer(for: ContributionItem.self, inMemory: true)
}
