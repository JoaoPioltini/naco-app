import SwiftUI

struct GridComponent: View {
    let recipe: Recipe
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let image = UIImage(named: recipe.recipeImage) {
                GeometryReader { geometry in
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: geometry.size.width, height: 140)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .frame(height: 140)
                .accessibilityHidden(true)
            } else {
                Image(systemName: "fork.knife").frame(maxWidth: .infinity, minHeight: 140)
                    .accessibilityHidden(true)
            }
            Text(recipe.name).font(.headline).foregroundStyle(.mainGreen)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
