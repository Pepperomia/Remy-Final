import SwiftUI
import UIKit

struct RootView: View {
    
    // MARK: - State
    
    @State private var selectedTab = 0  // Добавляем состояние для выбранной вкладки
    
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemThinMaterial)
        appearance.backgroundColor = UIColor.white.withAlphaComponent(0.12)

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView(selection: $selectedTab) {  // Добавляем selection
            CategoriesView()
                .tabItem {
                    Label("Каталог", systemImage: "square.grid.2x2")
                }
                .tag(0)  // Добавляем tag
            
            AddRecipeView(selectedTab: $selectedTab)  // ✅ Передаём selectedTab
                .tabItem {
                    Label("Добавить", systemImage: "plus.circle")
                }
                .tag(1)  // Добавляем tag
            
            FavoritesView()
                .tabItem {
                    Label("Избранное", systemImage: "heart")
                }
                .tag(2)  // Добавляем tag
        }
    }
}
