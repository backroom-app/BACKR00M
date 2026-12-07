import os

struct PublicFormat {
    func report(_ item: MediaItem, source: String, error: Error) {
        os_log(.info, "[Playback] %{public}@ via %{public}@ failed",
               item.title, source)
    }
}
