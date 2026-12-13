import Foundation

enum Category: String, CaseIterable {
    case food = "Food"
    case transport = "Transport"
    case fun = "Fun"
    case other = "Other"
}

struct Expense: Identifiable {
    let id = UUID()
    let title: String
    let amount: Double
    let category: Category
}
