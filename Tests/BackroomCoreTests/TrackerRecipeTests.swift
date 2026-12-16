import Foundation
import Testing
@testable import BackroomCore

struct TrackerRecipeTests {
    let example = TrackerRecipeBrief.example

    func lines(_ recipe: TrackerRecipe) -> [String] { recipe.problems.map(\.line) }

    @Test func theExampleIsAGoodRecipe() {
        #expect(example.problems.isEmpty, "the brief's example must be a recipe Backroom accepts: \(lines(example))")
        #expect(example.script != nil)
    }

    @Test func aRecipeReadsBackFromItsJSON() throws {
        #expect(try TrackerRecipe.reading(example.json) == example)
        #expect(TrackerRecipe.readingProblem(example.json) == nil)
        #expect(TrackerRecipe.readingProblem("{\"id\": \"x\",") != nil, "broken JSON says so")
        #expect(TrackerRecipe.readingProblem("{\"hosts\": \"api.example.com\"}") == "hosts: has the wrong kind of value.",
                "a wrong value names its place, so an agent can fix it")
        let partial = try TrackerRecipe.reading("{\"name\": \"Half Done\"}")
        #expect(partial.name == "Half Done", "a half-written recipe still opens, and its problems say what's left")
        #expect(partial.problems.map(\.path).contains("tracker.url"))
    }

    @Test func everyServerItReadsOrPlaysFromIsListed() {
        var recipe = example
        recipe.hosts = ["api.mytracker.net"]
        #expect(lines(recipe).contains { $0.hasPrefix("links[0].play:") }, "a playable address on an unlisted server")
        recipe = example
        recipe.tracker.url = "https://elsewhere.example/{id}"
        #expect(lines(recipe).contains("tracker.url: its server elsewhere.example must be in hosts."))
        recipe = example
        recipe.hosts = ["https://api.mytracker.net/", "*.mytracker.net"]
        #expect(recipe.problems.filter { $0.path.hasPrefix("hosts[") }.count == 2, "only exact server names")
        recipe = example
        recipe.tracker.url = "http://api.mytracker.net/{id}"
        #expect(lines(recipe).contains("tracker.url: must be a full https address."))
    }

    @Test func namesAndShapeAreChecked() {
        var recipe = example
        recipe.id = "trackers"
        #expect(lines(recipe).contains { $0.hasPrefix("id: \"trackers\" is a Backroom module's name") })
        recipe.id = "My Tracker"
        #expect(lines(recipe).contains { $0.hasPrefix("id: use 2 to 40") })
        recipe = example
        recipe.tracker.url = "https://api.mytracker.net/tracker"
        #expect(lines(recipe).contains { $0.hasPrefix("tracker.url: put {id}") }, "with an artist list, each artist needs their own tracker")
        recipe.artists = nil
        #expect(recipe.problems.isEmpty, "a site with one tracker needs no {id}")
        recipe.tracker.eras = nil
        #expect(lines(recipe).contains { $0.hasPrefix("tracker: say where the songs are") })
        recipe.tracker.format = "csv"
        #expect(recipe.problems.isEmpty, "a CSV tracker's songs are its rows")
        recipe.links = [.init(match: "(", play: "{0}")]
        #expect(lines(recipe) == ["links[0].match: isn't a pattern that can be read."])
        #expect(recipe.script == nil, "a recipe with problems makes no module")
    }

    @Test func theModuleCarriesTheRecipeAndTheSharedCode() throws {
        let script = try #require(example.script)
        #expect(script.hasPrefix("/* @8spine-meta\n * type: TRACKER"))
        #expect(script.contains("const RECIPE = {"))
        #expect(script.contains(TrackerRecipeRuntime.code))
        #expect(script.contains("getArtists: getArtists"), "a recipe with an artist list lists its artists")
        var single = example
        single.artists = nil
        single.tracker.url = "https://api.mytracker.net/tracker"
        #expect(single.script?.contains("getArtists: getArtists") == false)
        if let out = ProcessInfo.processInfo.environment["TRACKER_RECIPE_SCRIPT_OUT"] {
            try script.write(toFile: out, atomically: true, encoding: .utf8)
        }
    }

    @Test func builtModulesLiveAtTheirOwnAddress() throws {
        let address = try #require(example.address)
        #expect(address.absoluteString == "https://built.backroom.invalid/mytracker.js")
        #expect(TrackerRecipe.isBuilt(address))
        #expect(!TrackerRecipe.isBuilt(URL(string: ModuleMoves.trackers)!))
        #expect(!ModuleHostConsent.verified(address.absoluteString), "a built module is never marked made by Backroom")
        let review = ModuleReview.of(sourceURL: address.absoluteString, hosts: example.hosts, previous: nil)
        #expect(!review.verified)
        #expect(review.lines.first == "Made on this iPhone from a tracker recipe. Unverified: Backroom didn't check the site.")
        #expect(review.lines.contains("Talks to: api.mytracker.net, cdn.mytracker.net."), "the review lists the recipe's servers")
    }

    @Test func aRecipeTravelsInALink() throws {
        let link = try #require(example.handOff)
        #expect(link.absoluteString.hasPrefix("backroom://tracker-recipe?r="))
        let json = try #require(TrackerRecipe.handedOff(link))
        #expect(try TrackerRecipe.reading(json) == example)
        #expect(TrackerRecipe.handedOff(URL(string: "backroom://other?r=e30")!) == nil)
        #expect(TrackerRecipe.handedOff(URL(string: "backroom://tracker-recipe?r=%%%")!) == nil)
    }

    @Test func anAgentsReplyIsReadWhateverItIsWrappedIn() throws {
        let fenced = "Here is the recipe:\n```json\n" + example.json + "\n```\nHope it helps!"
        #expect(try TrackerRecipe.reading(try #require(TrackerRecipe.fromReply(fenced))) == example)
        let linked = "Open this: " + (example.handOff?.absoluteString ?? "") + " to add it."
        #expect(try TrackerRecipe.reading(try #require(TrackerRecipe.fromReply(linked))) == example)
        #expect(TrackerRecipe.fromReply("no recipe here") == nil)
    }

    @Test func theBriefHoldsWhatAnAgentNeeds() {
        let brief = TrackerRecipeBrief.text(site: "https://mytracker.net", recipe: example,
                                            problems: ["hosts: list every server"], report: "2 eras, 14 songs")
        #expect(brief.contains("The site: https://mytracker.net"))
        #expect(brief.contains("\"tracker\""), "the example recipe")
        #expect(brief.contains("- hosts: list every server"))
        #expect(brief.contains("Last test in Backroom:\n2 eras, 14 songs"))
        #expect(brief.contains("Answer with the recipe JSON only."))
    }
}
