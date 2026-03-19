import SwiftUI

struct ShoppingListView: View {
    
    // MARK: - State
    
    @State private var items: [ShoppingItem] = []
    @State private var isLoading = false
    @State private var errorText: String?
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground(.list)
                
                content
            }
            .navigationTitle("Список покупок")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                }
            }
        }
        .onAppear {
            load()
        }
    }
    
    // MARK: - Content
    
    @ViewBuilder
    private var content: some View {
        if isLoading {
            loadingView
        } else if let errorText {
            errorView(errorText)
        } else if items.isEmpty {
            emptyView
        } else {
            itemsList
        }
    }
    
    // MARK: - Items List
    
    private var itemsList: some View {
        List {
            Section {
                ForEach(items) { item in
                    itemRow(item)
                }
                .onDelete(perform: delete)
            } header: {
                headerView
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .refreshable {
            load()
        }
    }
    
    private func itemRow(_ item: ShoppingItem) -> some View {
        HStack(spacing: 14) {
            // Checkbox
            Button {
                toggle(item)
            } label: {
                Image(systemName: item.isChecked ? "checkmark.square.fill" : "square")
                    .font(.title3)
                    .foregroundStyle(item.isChecked ? .mint : .secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            
            // Информация о продукте
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.body)
                    .foregroundStyle(item.isChecked ? .secondary : .primary)
                    .strikethrough(item.isChecked)
                
                if let amount = item.amountText, !amount.isEmpty {
                    Text(amount)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    private var headerView: some View {
        HStack(spacing: 20) {
            Image("mouse_shop")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .colorMultiply(.white)
                .brightness(0.10)
                .saturation(1.5)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Список покупок")
                    .font(.title2.bold())
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.primary, .brown],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("\(items.count) \(itemWord(for: items.count))")
                    .font(.headline)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.secondary, .brown.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Helper Views
    
    private var loadingView: some View {
        ProgressView()
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 40)
    }
    
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            
            Text("Ошибка: \(error)")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 20)
    }
    
    private var emptyView: some View {
        VStack(spacing: 20) {
            Image("mouse_shop")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .clipShape(Circle())
                .background(
                    Circle()
                        .fill(.regularMaterial)
                        .shadow(radius: 4)
                )
            
            Text("Список покупок пуст")
                .font(.title2.bold())
                .foregroundStyle(.primary)
            
            Text("Добавляйте ингредиенты из рецептов,\nчтобы не забыть ничего купить")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .padding(.horizontal, 20)
    }
    
    // MARK: - Data Operations
    
    private func load() {
        isLoading = true
        errorText = nil
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let fetchedItems = try DatabaseManager.shared.fetchShoppingList()
                
                DispatchQueue.main.async {
                    items = fetchedItems
                    isLoading = false
                    print("📋 Загружено \(fetchedItems.count) товаров")
                }
            } catch {
                DispatchQueue.main.async {
                    errorText = error.localizedDescription
                    isLoading = false
                    print("❌ Ошибка загрузки: \(error)")
                }
            }
        }
    }
    
    private func toggle(_ item: ShoppingItem) {
        // Сразу обновляем UI через создание копии с измененным значением
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            let updatedItem = ShoppingItem(
                id: item.id,
                name: item.name,
                amountText: item.amountText,
                isChecked: !item.isChecked
            )
            items[index] = updatedItem
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try DatabaseManager.shared.toggleShoppingItem(id: item.id)
                
                // Проверяем актуальное состояние после успешного обновления
                DispatchQueue.main.async {
                    // Можно либо перезагрузить, либо оставить как есть
                    // load() // если хотите гарантированно свежие данные
                }
            } catch {
                print("❌ Ошибка при переключении: \(error)")
                
                // Откатываем изменение в случае ошибки
                DispatchQueue.main.async {
                    if let index = items.firstIndex(where: { $0.id == item.id }) {
                        let revertedItem = ShoppingItem(
                            id: item.id,
                            name: item.name,
                            amountText: item.amountText,
                            isChecked: item.isChecked // возвращаем исходное значение
                        )
                        items[index] = revertedItem
                    }
                }
            }
        }
    }
    
    private func delete(at offsets: IndexSet) {
        let itemsToDelete = offsets.map { items[$0] }
        
        // Оптимистичное обновление UI
        items.remove(atOffsets: offsets)
        
        DispatchQueue.global(qos: .userInitiated).async {
            for item in itemsToDelete {
                do {
                    try DatabaseManager.shared.deleteShoppingItem(id: item.id)
                } catch {
                    print("❌ Ошибка при удалении \(item.name): \(error)")
                    
                    // В случае ошибки перезагружаем список
                    DispatchQueue.main.async {
                        load()
                    }
                }
            }
        }
    }
    
    // MARK: - Helpers
    
    private func itemWord(for count: Int) -> String {
        let mod10 = count % 10
        let mod100 = count % 100
        
        if mod10 == 1 && mod100 != 11 {
            return "товар"
        } else if mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20) {
            return "товара"
        } else {
            return "товаров"
        }
    }
}

// MARK: - Preview

#Preview {
    ShoppingListView()
}
