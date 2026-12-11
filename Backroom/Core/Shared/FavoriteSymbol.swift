enum FavoriteSymbol {
    static func state(_ favorited: Bool) -> String { favorited ? "star.fill" : "star" }
    static func action(_ favorited: Bool) -> String { favorited ? "star.slash" : "star" }
    static func actionTitle(_ favorited: Bool) -> String { favorited ? "Unfavorite" : "Favorite" }
}
