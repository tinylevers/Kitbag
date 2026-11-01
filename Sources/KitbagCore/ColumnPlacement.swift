import Foundation

/// Putting parts of different heights into columns, the way the iPad's Today does: each part, in the order given, goes into
/// the column that is shortest at that moment (the leftmost when they are level). The reading order stays left, right, left;
/// the columns end at about the same height; and no height is guessed, because the caller passes the measured ones.
public enum ColumnPlacement {
  public struct Spot: Equatable, Sendable {
    /// The column, counted from 0 at the left.
    public let column: Int
    /// How far down the column the part starts.
    public let y: Double
  }

  public struct Result: Equatable, Sendable {
    public let spots: [Spot]
    /// The height of the tallest column.
    public let height: Double
  }

  /// `heights` are the heights of the parts in order; `spacing` goes between two parts of a column.
  public static func place(heights: [Double], columns: Int, spacing: Double) -> Result {
    let count = max(columns, 1)
    var bottoms = [Double](repeating: 0, count: count)
    var used = [Bool](repeating: false, count: count)
    var spots: [Spot] = []
    for height in heights {
      var column = 0
      for candidate in 1..<count where bottoms[candidate] < bottoms[column] { column = candidate }
      let y = used[column] ? bottoms[column] + spacing : 0
      spots.append(Spot(column: column, y: y))
      bottoms[column] = y + height
      used[column] = true
    }
    return Result(spots: spots, height: bottoms.max() ?? 0)
  }
}
