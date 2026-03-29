import SwiftUI

struct FavoritesView: View {

    @State private var items: [RecipeRow] = []
    @State private var isLoading = false
    @State private var errorText: String?

    var body: some View {
        NavigationStack {

            VStack(spacing: 0) {

                header
                    .padding(.top, 6)

                Divider()

                resultsSection
            }
            .background(AppBackground(.list))
            .navigationTitle("Избранное")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            loadFavorites()
        }
    }

    // MARK: HEADER

    private var header: some View {
        HStack {

            Text("Избранное")
                .font(.title3.weight(.semibold))

            Spacer()

            if !items.isEmpty {
                Text("\(items.count)")
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: RESULTS

    private var resultsSection: some View {
        ScrollView(showsIndicators: false) {

            VStack(spacing: 20) {

                if isLoading {

                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)

                } else if let errorText {

                    Text(errorText)
                        .foregroundStyle(.red)
                        .padding(.top, 20)

                } else if items.isEmpty {

                    emptyState

                } else {

                    // Заголовок как в RecipesList
                    HStack {

                        Spacer()

                            Text("\(items.count) рецептов")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                    LazyVStack(spacing: 12) {

                        ForEach(items) { recipe in
                            NavigationLink {
                                RecipeDetailView(recipeId: recipe.id)
                            } label: {
                                RecipeCardRow(recipe: recipe)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }

    // MARK: EMPTY

    private var emptyState: some View {
        VStack(spacing: 20) {

            Image("mouse_love")
                .resizable()
                .scaledToFit()
                .frame(width: 110)

            VStack(spacing: 8) {
                Text("Пока пусто")
                    .font(.headline)

                Text("Добавьте любимые рецепты")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Image("mouse_look")
                .resizable()
                .scaledToFit()
                .frame(width: 200)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: DATA

    private func loadFavorites() {
        isLoading = true
        errorText = nil

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let favorites = try DatabaseManager.shared.fetchFavoriteRecipes()

                DispatchQueue.main.async {
                    self.items = favorites
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorText = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}
