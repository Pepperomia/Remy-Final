import SwiftUI

struct RecipeCardRow: View {

    let recipe: RecipeRow

    private func caloriesColor(_ calories: Int) -> Color {
        switch calories {
        case 0..<200: return .green
        case 200..<400: return .orange
        default: return .red
        }
    }

    var body: some View {
        HStack {

            VStack(alignment: .leading, spacing: 6) {

                Text(recipe.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                HStack(spacing: 6) {

                    HStack(spacing: 2) {
                        Image(systemName: "clock")
                            .font(.caption2)
                        Text(recipe.timeText)
                            .font(.caption2)
                    }

                    if !recipe.difficultyText.isEmpty {
                        Text("•")
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Text(recipe.difficultyText)
                            .font(.caption2)
                    }

                    if let calories = recipe.calories, calories > 0 {
                        Text("•")
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        HStack(spacing: 2) {
                            Image(systemName: "flame")
                                .font(.caption2)
                                .foregroundStyle(caloriesColor(calories))
                            Text("\(calories) ккал")
                                .font(.caption2)
                                .foregroundStyle(caloriesColor(calories))
                        }
                    }
                }
                .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
                .font(.caption2)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .opacity(0.7)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(
            color: .black.opacity(0.1),
            radius: 10,
            x: 0,
            y: 4
        )
    }
}
