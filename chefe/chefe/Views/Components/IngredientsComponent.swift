import SwiftUI

struct IngredientsComponents: View {
    @Binding var recipe: Recipe
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Ingredientes").font(.headline).accessibilityAddTraits(.isHeader)
            ForEach(Array(recipe.ingredients.enumerated()), id: \.offset) { _, ingredient in
                VStack(alignment: .leading, spacing: 4) {
                    Text(ingredient.name).font(.body)
                    Text([ingredient.quantity, ingredient.unit].filter { !$0.isEmpty }.joined(separator: " "))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
                Divider().accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.mainGreen, lineWidth: 1))
    }
}
