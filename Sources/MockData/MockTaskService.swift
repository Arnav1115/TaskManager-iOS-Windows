import Foundation
import Core

public protocol TaskService: Sendable {
    func fetchTasks() async throws -> [TaskItem]
}

public struct MockTaskService: TaskService {
    public init() {}
    
    public func fetchTasks() async throws -> [TaskItem] {
        // Simulate high-fidelity network delay
        try await Task.sleep(for: .seconds(1.2))
        
        let now = Date()
        return [
            TaskItem(title: "Finalize iOS Architecture", notes: "Review Swift 6 concurrency patterns", isCompleted: false, priority: .urgent, category: .work, dueDate: now.addingTimeInterval(3600 * 2)),
            TaskItem(title: "Update Project README", notes: "Add premium mockups and badges", isCompleted: true, priority: .high, category: .personal),
            TaskItem(title: "Morning Run", notes: "5km around the park", isCompleted: false, priority: .medium, category: .health, dueDate: now.addingTimeInterval(3600 * 12)),
            TaskItem(title: "Buy Groceries", notes: "Milk, Bread, Eggs, Coffee", isCompleted: false, priority: .low, category: .shopping),
            TaskItem(title: "Invest in Stocks", notes: "Analyze tech sector performance", isCompleted: false, priority: .medium, category: .finance)
        ]
    }
}
