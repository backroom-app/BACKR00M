import Foundation
import Testing
@testable import BackroomCore

struct TrailColorTests {
    private func hsl(_ color: TrailRGB) -> (hue: Double, saturation: Double, lightness: Double) {
        let high = max(color.red, color.green, color.blue)
        let low = min(color.red, color.green, color.blue)
        let lightness = (high + low) / 2
        let chroma = high - low
        let saturation = chroma == 0 ? 0 : chroma / (1 - abs(2 * lightness - 1))
        var hue = 0.0
        if chroma > 0 {
            if high == color.red { hue = ((color.green - color.blue) / chroma).truncatingRemainder(dividingBy: 6) }
            else if high == color.green { hue = (color.blue - color.red) / chroma + 2 }
            else { hue = (color.red - color.green) / chroma + 4 }
        }
        return ((hue * 60 + 360).truncatingRemainder(dividingBy: 360), saturation, lightness)
    }

    @Test func keepsTheAlbumsHue() {
        let blue = TrailColor.of(average: TrailRGB(red: 0.1, green: 0.2, blue: 0.6), key: "x")
        #expect(abs(hsl(blue).hue - 228) < 1, "a blue cover gives a blue path")
    }

    @Test func neverBeigeWhiteOrBlack() {
        let samples = [
            TrailRGB(red: 0.93, green: 0.88, blue: 0.78),
            TrailRGB(red: 1, green: 1, blue: 1),
            TrailRGB(red: 0, green: 0, blue: 0),
            TrailRGB(red: 0.5, green: 0.5, blue: 0.5),
            TrailRGB(red: 0.05, green: 0.02, blue: 0.0)
        ]
        for sample in samples.map(Optional.some) + [nil] {
            let color = hsl(TrailColor.of(average: sample, key: "Frank Ocean"))
            #expect(TrailColor.lightness.contains((color.lightness * 1000).rounded() / 1000), "\(String(describing: sample)) is neither near white nor near black")
            #expect(color.saturation >= TrailColor.leastSaturation - 0.001, "\(String(describing: sample)) is a real color, not beige or gray")
        }
    }

    @Test func grayCoversGetASteadyColorFromTheirName() {
        let one = TrailColor.of(average: TrailRGB(red: 0.5, green: 0.5, blue: 0.5), key: "Frank Ocean")
        let again = TrailColor.of(average: TrailRGB(red: 0.9, green: 0.9, blue: 0.9), key: "Frank Ocean")
        let other = TrailColor.of(average: TrailRGB(red: 0.5, green: 0.5, blue: 0.5), key: "SZA")
        #expect(hsl(one).hue == hsl(again).hue, "the same artist keeps one color across launches")
        #expect(hsl(one).hue != hsl(other).hue, "different artists usually differ")
    }
}
