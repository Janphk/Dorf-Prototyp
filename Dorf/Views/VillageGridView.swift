import SwiftUI

/// The village map: 8 × 8 grassy squares, with each placed building shown on its square.
struct VillageGridView: View {
    /// Which building stands where (building ids from `BuildingCatalog`).
    let buildings: [GridPosition: String]

    private let grassLight = Color(red: 0.62, green: 0.80, blue: 0.47)
    private let grassDark = Color(red: 0.55, green: 0.74, blue: 0.41)
    private let border = Color(red: 0.42, green: 0.58, blue: 0.31)

    var body: some View {
        Grid(horizontalSpacing: 3, verticalSpacing: 3) {
            ForEach(0..<VillageGrid.size, id: \.self) { row in
                GridRow {
                    ForEach(0..<VillageGrid.size, id: \.self) { column in
                        square(
                            column: column,
                            row: row,
                            buildingID: buildings[GridPosition(column: column, row: row)]
                        )
                    }
                }
            }
        }
        .padding(6)
        .background(border, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .aspectRatio(1, contentMode: .fit)
    }

    private func square(column: Int, row: Int, buildingID: String?) -> some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill((column + row).isMultiple(of: 2) ? grassLight : grassDark)
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let buildingID, let building = BuildingCatalog.building(withID: buildingID) {
                    Text(verbatim: building.emoji)
                        .font(.system(size: 26))
                        .minimumScaleFactor(0.4)
                        .accessibilityLabel(Text(building.name))
                }
            }
    }
}

#Preview {
    VillageGridView(buildings: [
        GridPosition(column: 3, row: 3): "campfire",
        GridPosition(column: 2, row: 3): "path",
        GridPosition(column: 4, row: 2): "hut",
    ])
    .padding()
}
