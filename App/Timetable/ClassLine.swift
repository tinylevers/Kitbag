import KitbagCore
import SwiftUI

/// One class on one line: a colour dot, the time, the course and the room. A class that is over has a paler dot and its
/// code in the secondary grey; its text is never faded, which would take it below 4.5:1.
struct ClassLine: View {
  let slot: Timetable.Slot
  var isOver = false

  var body: some View {
    let dotOpacity = isOver ? 0.4 : 1.0
    HStack(spacing: 10) {
      Circle().fill(slot.course.color.blockColor).frame(width: 12, height: 12)
        .overlay(Circle().stroke(Color.primary.opacity(0.25), lineWidth: 0.5))
        .opacity(dotOpacity)
      Text("\(slot.meeting.start.twelveHourText)–\(slot.meeting.end.twelveHourText)")
        .font(.footnote.monospacedDigit())
        .foregroundStyle(Color.secondaryText)
        .frame(width: 88, alignment: .leading)
      Text(slot.course.code).font(.subheadline.weight(.medium))
        .foregroundStyle(isOver ? Color.secondaryText : Color.primary)
      Spacer(minLength: 8)
      Text(slot.meeting.location).font(.footnote).foregroundStyle(Color.secondaryText).lineLimit(1)
    }
    .accessibilityElement(children: .combine)
  }
}
