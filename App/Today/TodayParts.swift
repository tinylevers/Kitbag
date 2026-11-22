import KitbagCore
import SwiftUI

/// The parts of Today (the weather, the next class, today's classes, what is due, the pinned notes): one under another in a
/// narrow pane, which is how the iPhone shows them, and in columns in a wider one. How many columns follows the room the
/// pane has (`detailWidth`); at the largest text sizes it is one, because two columns would be too narrow to read.
struct TodayParts<Content: View>: View {
  @Environment(\.detailWidth) private var width
  @Environment(\.dynamicTypeSize) private var textSize
  let spacing: CGFloat
  /// The space between two columns; the rows of one column are `spacing` apart.
  var gutter: CGFloat?
  @ViewBuilder var content: Content

  private var columns: Int {
    if textSize >= .accessibility1 { return 1 }
    switch width {
    case .narrow: return 1
    case .medium: return 2
    case .wide: return 2
    }
  }

  var body: some View {
    if columns == 1 {
      VStack(alignment: .leading, spacing: spacing) { content }
    } else {
      ColumnsLayout(columns: columns, spacing: spacing, gutter: gutter ?? spacing) { content }
    }
  }
}

/// Puts its views into columns, each into the column that is shortest at that moment (`ColumnPlacement`), using the heights
/// the views really have at the width of a column.
struct ColumnsLayout: Layout {
  var columns: Int
  var spacing: CGFloat
  var gutter: CGFloat

  private func columnWidth(in total: CGFloat) -> CGFloat {
    max((total - gutter * CGFloat(columns - 1)) / CGFloat(columns), 1)
  }

  private func place(_ subviews: Subviews, columnWidth: CGFloat) -> (heights: [CGFloat], result: ColumnPlacement.Result)
  {
    let heights = subviews.map { $0.sizeThatFits(ProposedViewSize(width: columnWidth, height: nil)).height }
    return (
      heights, ColumnPlacement.place(heights: heights.map(Double.init), columns: columns, spacing: Double(spacing))
    )
  }

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let total = proposal.width ?? 700
    let (_, result) = place(subviews, columnWidth: columnWidth(in: total))
    return CGSize(width: total, height: CGFloat(result.height))
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let width = columnWidth(in: bounds.width)
    let (heights, result) = place(subviews, columnWidth: width)
    for (index, subview) in subviews.enumerated() {
      let spot = result.spots[index]
      subview.place(
        at: CGPoint(x: bounds.minX + CGFloat(spot.column) * (width + gutter), y: bounds.minY + CGFloat(spot.y)),
        anchor: .topLeading, proposal: ProposedViewSize(width: width, height: heights[index]))
    }
  }
}
