import SwiftUI
import SwiftData

struct CategoryManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LedgerCategory.sortOrder) private var categories: [LedgerCategory]
    @State private var kind: TransactionKind = .expense
    @State private var presentingNewCategory = false
    @State private var editingCategory: LedgerCategory?
    @State private var deletingCategory: LedgerCategory?
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section {
                Picker("分类类型", selection: $kind) {
                    ForEach(TransactionKind.allCases) { kind in Text(kind.title).tag(kind) }
                }
                .pickerStyle(.segmented)
            }
            Section {
                ForEach(visibleCategories) { category in
                    CategoryRow(category: category)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if !category.isBuiltIn { editingCategory = category }
                        }
                        .swipeActions {
                            if !category.isBuiltIn {
                                Button("删除", role: .destructive) { deletingCategory = category }
                            }
                        }
                }
            } footer: {
                Text("内置分类不可删除。删除自定义分类后，原有账目会转入“未分类”。")
            }
            if let errorMessage {
                Section { Text(errorMessage).foregroundStyle(.red) }
            }
        }
        .navigationTitle("分类管理")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { presentingNewCategory = true } label: {
                    Label("新增分类", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $presentingNewCategory) {
            CategoryEditor(kind: kind, existingNames: visibleCategories.map(\.name)) { name, symbol, color in
                addCategory(name: name, symbol: symbol, color: color)
            }
        }
        .sheet(item: $editingCategory) { category in
            CategoryEditor(
                kind: category.kind,
                initialName: category.name,
                initialSymbol: category.symbolName,
                initialColor: category.colorName,
                existingNames: visibleCategories.filter { $0.id != category.id }.map(\.name)
            ) { name, symbol, color in
                category.name = name
                category.symbolName = symbol
                category.colorName = color
                try? modelContext.save()
            }
        }
        .confirmationDialog("删除“\(deletingCategory?.name ?? "")”？", isPresented: deleteConfirmation, titleVisibility: .visible) {
            Button("删除分类", role: .destructive, action: deleteSelectedCategory)
            Button("取消", role: .cancel) { deletingCategory = nil }
        } message: {
            Text("使用该分类的历史账目会转入“未分类”。")
        }
    }

    private var visibleCategories: [LedgerCategory] {
        categories.filter { $0.kind == kind }
    }

    private var deleteConfirmation: Binding<Bool> {
        Binding(
            get: { deletingCategory != nil },
            set: { if !$0 { deletingCategory = nil } }
        )
    }

    private func addCategory(name: String, symbol: String, color: String) {
        let nextOrder = (categories.map(\.sortOrder).max() ?? 0) + 1
        modelContext.insert(LedgerCategory(
            name: name,
            symbolName: symbol,
            colorName: color,
            kind: kind,
            sortOrder: nextOrder
        ))
        try? modelContext.save()
    }

    private func deleteSelectedCategory() {
        guard let category = deletingCategory else {
            deletingCategory = nil
            return
        }
        do {
            try CategoryService.delete(category, from: categories, in: modelContext)
            errorMessage = nil
        } catch {
            errorMessage = "删除分类失败，请稍后重试"
        }
        deletingCategory = nil
    }
}

private struct CategoryRow: View {
    let category: LedgerCategory

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: category.symbolName)
                .foregroundStyle(CategoryAppearance.color(named: category.colorName))
                .frame(width: 32, height: 32)
                .background(.thinMaterial, in: Circle())
            Text(category.name)
            Spacer()
            if category.isBuiltIn {
                Text("内置").font(.caption).foregroundStyle(.secondary)
            } else {
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
            }
        }
    }
}
