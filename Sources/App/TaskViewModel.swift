import Foundation
import Core
import MockData
import SwiftUI

@MainActor
public class TaskViewModel: ObservableObject {
    @Published public var tasks: [TaskItem] = []
    @Published public var isLoading: Bool = false
    @Published public var selectedCategory: Category? = nil
    
    private let service: any TaskService
    
    public init(service: any TaskService = MockTaskService()) {
        self.service = service
    }
    
    public var filteredTasks: [TaskItem] {
        if let category = selectedCategory {
            return tasks.filter { $0.category == category }
        }
        return tasks
    }
    
    public func loadTasks() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            self.tasks = try await service.fetchTasks()
        } catch {
            print("❌ Error loading tasks: \(error.localizedDescription)")
        }
    }
    
    public func toggleCompletion(for task: TaskItem) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                tasks[index].isCompleted.toggle()
            }
        }
    }
    
    public func deleteTasks(at offsets: IndexSet) {
        tasks.remove(atOffsets: offsets)
    }
}
