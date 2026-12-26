import Flutter
import UIKit
import XCTest
@testable import Runner

@available(iOS 16.1, *)
class RunnerTests: XCTestCase {

  func testStaleStateDoesNotBringTakenItemBack() {
    var taken = TakenItems()
    taken.take("milk")

    let state = taken.removed(from: trip(["milk"], total: 3))

    XCTAssertTrue(state.isFinished)
    XCTAssertTrue(state.items.isEmpty)
    XCTAssertEqual(state.done, 3)
  }

  func testOtherItemsStayInTheTrip() {
    var taken = TakenItems()
    taken.take("bread")

    let state = taken.removed(from: trip(["bread", "milk"], total: 3))

    XCTAssertEqual(state.items.map(\.id), ["milk"])
    XCTAssertEqual(state.left, 1)
  }

  func testItemReturnsOnceTheAppHasConfirmedIt() {
    var taken = TakenItems()
    taken.take("bread")
    _ = taken.removed(from: trip(["milk"], total: 2))

    let state = taken.removed(from: trip(["bread", "milk"], total: 2))

    XCTAssertEqual(state.items.map(\.id), ["bread", "milk"])
    XCTAssertEqual(state.left, 2)
  }

  private func trip(_ ids: [String], total: Int) -> ShoppingTripAttributes.ContentState {
    .init(
      total: total,
      left: ids.count,
      items: ids.map {
        .init(id: $0, name: $0, amount: "", face: ProductFace(art: $0, tint: 0))
      })
  }

}
