import Foundation

enum TakedownMail {
    static let address = "support@joinbackroom.app"
    static let subject = "DMCA Takedown Notice"
    static let body = """
    The copyrighted work:

    Where it is in Backroom (the share link, or the song's title and artist):

    Your name:
    Your address:
    Your phone:
    Your email:

    I believe in good faith that the use of the material described above is not authorised by the copyright owner, its agent or the law.

    The information in this notice is accurate and, under penalty of perjury, I am the owner of the copyright or authorised to act for the owner.

    Signature (type your full name):
    """

    static var url: URL? {
        URL(string: "mailto:\(address)?subject=\(escaped(subject))&body=\(escaped(body))")
    }

    static func escaped(_ text: String) -> String {
        text.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""
    }
}
