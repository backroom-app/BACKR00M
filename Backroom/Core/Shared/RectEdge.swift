func uiRectEdgeFromDirectionalRectEdge(_ edge: UInt, _ rightToLeft: Bool) -> UInt {
    let left: UInt = 2
    let right: UInt = 8
    var result = edge & 5
    if edge & 2 != 0 { result |= rightToLeft ? right : left }
    if edge & 8 != 0 { result |= rightToLeft ? left : right }
    return result
}
