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
    @State private var userDescription = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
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
                Section {
                    TextField("e.g. finish reading chapter 3 by Friday", text: $userDescription, axis: .vertical)
                        .lineLimit(2...4)
                    Button {
                        Task { await parseWithGemini() }
                    } label: {
                        if isLoading {
                            ProgressView()
                        } else {
                            Label("Fill in with AI", systemImage: "sparkles")
                        }
                    }
                    .disabled(isLoading || userDescription.trimmingCharacters(in: .whitespaces).isEmpty)
                    if let errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Describe it (optional)")
                } footer: {
                    Text("Uses Google's Gemini to read your text. You can still edit it below before saving.")
                }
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
    func parseWithGemini() async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await Gemini().parse(userDescription)
            title = result.title
            category = ItemCategory(rawValue: result.category) ?? .personal
            if let dateString = result.dueDate, let date = Self.dayFormatter.date(from: dateString) {
                dueDate = date
                hasDueDate = true
            }
        } catch GeminiError.badStatus(let code, _) where code == 429 {
            errorMessage = "Too many requests. Wait and try again, or fill in the fields directly."
        } catch GeminiError.badStatus(let code, _) where code == 503 {
            errorMessage = "Cannot handle requests right now. Try again, or fill in the fields directly."
        } catch {
            errorMessage = "Couldn't parse that description. You can still fill in the fields directly."
        }
        isLoading = false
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


