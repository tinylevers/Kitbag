import Testing

@testable import KitbagCore

struct ColumnPlacementTests {
  @Test func oneColumnStacksThePartsInOrder() {
    let result = ColumnPlacement.place(heights: [100, 50, 70], columns: 1, spacing: 10)
    #expect(result.spots.map(\.column) == [0, 0, 0])
    #expect(result.spots.map(\.y) == [0, 110, 170])
    #expect(result.height == 240)
  }

  @Test func theNextPartGoesIntoTheShorterColumn() {
    // 100 -> left; 50 -> right (empty); 50 -> right (50 < 100); 30 -> left or right? left is 100, right is 110: left.
    let result = ColumnPlacement.place(heights: [100, 50, 50, 30], columns: 2, spacing: 10)
    #expect(result.spots.map(\.column) == [0, 1, 1, 0])
    #expect(result.spots[2].y == 60)
    #expect(result.spots[3].y == 110)
    #expect(result.height == 140)
  }

  @Test func levelColumnsFillFromTheLeft() {
    let result = ColumnPlacement.place(heights: [40, 40, 40], columns: 3, spacing: 8)
    #expect(result.spots.map(\.column) == [0, 1, 2])
    #expect(result.spots.map(\.y) == [0, 0, 0])
    #expect(result.height == 40)
  }

  @Test func fewerPartsThanColumnsLeavesColumnsEmpty() {
    let result = ColumnPlacement.place(heights: [60], columns: 3, spacing: 12)
    #expect(result.spots == [.init(column: 0, y: 0)])
    #expect(result.height == 60)
  }

  @Test func noPartsHaveNoHeight() {
    #expect(ColumnPlacement.place(heights: [], columns: 2, spacing: 12) == .init(spots: [], height: 0))
  }

  @Test func aNonsenseColumnCountIsOneColumn() {
    #expect(ColumnPlacement.place(heights: [10, 10], columns: 0, spacing: 0).spots.map(\.column) == [0, 0])
  }
}
