import SwiftUI
import Core

struct TaskListView: View {
    @StateObject var viewModel = TaskViewModel()
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
                
                VStack {
                    CategoryScrollView(selectedCategory: $viewModel.selectedCategory)
                    
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView("Syncing Tasks...")
                            .tint(.blue)
                        Spacer()
                    } else {
                        List {
                            Section {
                                ForEach(viewModel.filteredTasks) { task in
                                    TaskRowView(task: task) {
                                        viewModel.toggleCompletion(for: task)
                                    }
                                }
                                .onDelete(perform: viewModel.deleteTasks)
                            } header: {
                                Text("Upcoming Tasks")
                            }
                        }
                        .listStyle(.insetGrouped)
                    }
                }
            }
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet.toggle()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.blue)
                    }
                }
            }
            .task {
                await viewModel.loadTasks()
            }
        }
    }
}

struct CategoryScrollView: View {
    @Binding var selectedCategory: Category?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryButton(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                
                ForEach(Category.allCases, id: \.self) { category in
                    CategoryButton(title: category.rawValue, isSelected: selectedCategory == category) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color.white)
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)
        }
    }
}

struct TaskRowView: View {
    let task: TaskItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headline)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                
                HStack(spacing: 8) {
                    Label(task.category.rawValue, systemImage: categoryIcon)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .foregroundStyle(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    
                    Text(task.priority.rawValue)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(priorityColor)
                }
            }
            
            Spacer()
            
            if let dueDate = task.dueDate {
                VStack(alignment: .trailing) {
                    Text(dueDate, style: .date)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    var priorityColor: Color {
        switch task.priority {
        case .urgent: return .purple
        case .high: return .red
        case .medium: return .orange
        case .low: return .blue
        }
    }
    
    var categoryIcon: String {
        switch task.category {
        case .work: return "briefcase.fill"
        case .personal: return "person.fill"
        case .health: return "heart.fill"
        case .finance: return "dollarsign.circle.fill"
        case .shopping: return "cart.fill"
        }
    }
}
