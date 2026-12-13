import SwiftUI

struct ContentView: View {
    // 1. State — data the screen remembers
    @State private var expenses: [Expense] = []
    @State private var titleText = ""
    @State private var amountText = ""
    @State private var selectedCategory: Category = .food
    @State private var errorMessage = ""
    @State private var filter: Category? = nil   // nil = "All"

    // 2. Filtered list, total and biggest expense
    private var visibleExpenses: [Expense] {
        guard let filter else { return expenses }
        return expenses.filter { $0.category == filter }
    }

    private var total: Double {
        visibleExpenses.reduce(0) { $0 + $1.amount }
    }

    private var biggestTitle: String {
        visibleExpenses.max { $0.amount < $1.amount }?.title ?? "—"
    }

    // 3. The screen
    var body: some View {
        VStack(spacing: 0) {
            SummaryView(total: total, count: visibleExpenses.count, biggest: biggestTitle)

            Form {
                Section("New expense") {
                    TextField("Title", text: $titleText)
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(Category.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                    Button("Add") {
                        addExpense()
                    }
                    .disabled(titleText.isEmpty || amountText.isEmpty)
                }

                Section("Filter") {
                    Picker("Category", selection: $filter) {
                        Text("All").tag(Category?.none)
                        ForEach(Category.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(Category?.some(category))
                        }
                    }
                }

                Section("Expenses") {
                    ForEach(visibleExpenses) { expense in
                        ExpenseRow(expense: expense)
                    }
                    .onDelete(perform: deleteExpenses)
                }
            }
        }
    }

    // 4. Add a new expense (with validation)
    private func addExpense() {
        let title = titleText.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else {
            errorMessage = "Please enter a title"
            return
        }
        let cleanAmount = amountText.replacingOccurrences(of: ",", with: ".")
        guard let amount = Double(cleanAmount), amount > 0, amount.isFinite else {
            errorMessage = "Please enter a valid amount"
            return
        }
        expenses.append(Expense(title: title, amount: amount, category: selectedCategory))
        titleText = ""
        amountText = ""
        errorMessage = ""
    }

    // 5. Delete by swiping (by id, so it works with a filter)
    private func deleteExpenses(at offsets: IndexSet) {
        let idsToDelete = offsets.map { visibleExpenses[$0].id }
        expenses.removeAll { idsToDelete.contains($0.id) }
    }
}

// Top block
struct SummaryView: View {
    let total: Double
    let count: Int
    let biggest: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Total: \(total, specifier: "%.0f") so'm")
                .font(.title2)
                .bold()
            Text("Expenses: \(count)")
            Text("Biggest: \(biggest)")
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.15))
    }
}

// One row in the list
struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(expense.title)
                    .font(.headline)
                Text(expense.category.rawValue)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            Spacer()
            Text("\(expense.amount, specifier: "%.0f")")
        }
    }
}

#Preview {
    ContentView()
}
