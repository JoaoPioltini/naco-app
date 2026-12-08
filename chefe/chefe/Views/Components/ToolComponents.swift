import SwiftUI

struct ToolComponents: View {
    @Binding var recipe: Recipe
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Utensílios").font(.headline).accessibilityAddTraits(.isHeader)
            ForEach(Array(recipe.tool.enumerated()), id: \.offset) { _, tool in
                Label(tool.name, systemImage: tool.image).font(.body)
                Divider().accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.mainGreen, lineWidth: 1))
    }
}
