import SwiftUI

struct StatsComponent: View {
    @Binding var recipe: Recipe
    @Environment(\.dynamicTypeSize) private var typeSize
    var body: some View {
        let columns = Array(repeating: GridItem(.flexible()), count: typeSize.isAccessibilitySize ? 1 : 2)
        LazyVGrid(columns: columns, spacing: 12) {
            stat("Tempo de preparo", value: recipe.time, icon: "stopwatch")
            stat("Dificuldade", value: recipe.security.first.map { "\($0.dificulty) de 5" } ?? "Não informada", icon: "exclamationmark.triangle")
        }
    }
    private func stat(_ title: String, value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Label(title, systemImage: icon).font(.callout)
            Text(value).font(.title3.bold())
        }
        .frame(maxWidth: .infinity, minHeight: 90)
        .padding()
        .foregroundStyle(.white)
        .background(Color.mainGreen, in: RoundedRectangle(cornerRadius: 15))
        .accessibilityElement(children: .combine)
    }
}
