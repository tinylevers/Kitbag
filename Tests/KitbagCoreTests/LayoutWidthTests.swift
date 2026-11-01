import Testing

@testable import KitbagCore

struct LayoutWidthTests {
  @Test func widthsFallIntoThreeSteps() {
    #expect(LayoutWidth(width: 0) == .narrow)
    #expect(LayoutWidth(width: 320) == .narrow)  // an iPhone SE, or an iPad at one third
    #expect(LayoutWidth(width: 430) == .narrow)  // the widest iPhone
    #expect(LayoutWidth(width: 639.5) == .narrow)
    #expect(LayoutWidth(width: 640) == .medium)
    #expect(LayoutWidth(width: 744) == .medium)  // an iPad mini in portrait, without a sidebar
    #expect(LayoutWidth(width: 999.9) == .medium)
    #expect(LayoutWidth(width: 1000) == .wide)
    #expect(LayoutWidth(width: 1376) == .wide)  // an iPad Pro 13-inch in landscape
  }

  @Test func theStepsAreOrdered() {
    #expect(LayoutWidth.narrow < .medium)
    #expect(LayoutWidth.medium < .wide)
    #expect(!LayoutWidth.narrow.hasTwoPanes)
    #expect(LayoutWidth.medium.hasTwoPanes)
    #expect(LayoutWidth.wide.hasTwoPanes)
  }

  @Test func aPaneNeverGoesBackwardsWhenItGrows() {
    var last = LayoutWidth.narrow
    for width in stride(from: 0.0, through: 2000.0, by: 10.0) {
      let step = LayoutWidth(width: width)
      #expect(step >= last)
      last = step
    }
  }
}
