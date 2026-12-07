#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
guard=scripts/create-own-session.sh
fail=0
own='final class CreateService {
    private static let http: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        return URLSession(configuration: configuration)
    }()
    func send(_ req: URLRequest) async throws -> (Data, URLResponse) { try await Self.http.data(for: req) }
}'
plant() {
  mkdir -p $tmpdir/$1/Backend/Create
  print -r -- "$2" > $tmpdir/$1/Backend/Create/CreateService.swift
}
plant good "$own"
print -r -- 'enum SocialFriends { static func path(_ q: String) -> String { q } }' > $tmpdir/good/Backend/Create/SocialFriends.swift
out=$(zsh $guard $tmpdir/good 2>&1) || { print -r -- "FAIL Create's own session was flagged:"; print -r -- "$out"; fail=1 }
plant shared "${own/Self.http.data/URLSession.shared.data}"
zsh $guard $tmpdir/shared >/dev/null 2>&1 && { print -r -- "FAIL a Create request on URLSession.shared passed"; fail=1 }
plant upload "$own"
print -r -- 'extension CreateService { func put(_ r: URLRequest, _ f: URL) async throws { _ = try await URLSession.shared.upload(for: r, fromFile: f) } }' > $tmpdir/upload/Backend/Create/Uploads.swift
zsh $guard $tmpdir/upload >/dev/null 2>&1 && { print -r -- "FAIL an upload on URLSession.shared in another Create file passed"; fail=1 }
plant cached "${own/configuration.urlCache = nil/configuration.urlCache = URLCache.shared}"
zsh $guard $tmpdir/cached >/dev/null 2>&1 && { print -r -- "FAIL a Create session with a URL cache passed"; fail=1 }
plant cookies "${own/configuration.httpShouldSetCookies = false/}"
zsh $guard $tmpdir/cookies >/dev/null 2>&1 && { print -r -- "FAIL a Create session that keeps cookies passed"; fail=1 }
plant plain "${own/URLSessionConfiguration.ephemeral/URLSessionConfiguration.default}"
zsh $guard $tmpdir/plain >/dev/null 2>&1 && { print -r -- "FAIL a Create session built on the default configuration passed"; fail=1 }
out=$(zsh $guard 2>&1) || { print -r -- "FAIL Create requests use a shared, cached session:"; print -r -- "$out"; fail=1 }
exit $fail
