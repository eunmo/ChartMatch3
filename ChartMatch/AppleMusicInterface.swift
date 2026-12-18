//
//  AppleMusicInterface.swift
//  ChartMatch
//
//  Created by Eunmo Yang on 2020/09/25.
//

import MediaPlayer
import MusicKit
import StoreKit

func openMusic() {
    if let url = URL(string: "music://") {
        UIApplication.shared.open(url)
    }
}

func playSongsAuthorized(_ songs: [Song]) {
    let systemMusicPlayer = MPMusicPlayerController.systemMusicPlayer
    let ids = songs.map { $0.id }
    systemMusicPlayer.setQueue(with: ids)
    systemMusicPlayer.play()
    openMusic()
}

func playSongs(_ songs: [Song]) {
    SKCloudServiceController.requestAuthorization {(status : SKCloudServiceAuthorizationStatus) in
        switch status {
        case .authorized:
            playSongsAuthorized(songs)
        case .denied, .restricted: break
        default: break
        }
    }
}

func queueSongsAuthorized(_ songs: [Song]) {
    let systemMusicPlayer = MPMusicPlayerController.systemMusicPlayer
    let ids = songs.map { $0.id }
    let queue = MPMusicPlayerStoreQueueDescriptor(storeIDs: ids)
    systemMusicPlayer.append(queue)
    openMusic()
}

/// Keeps one playlist in the user's library in sync with `songs`: the first
/// call creates it, later calls replace its tracks (MusicKit has no delete).
/// Returns a summary for the user. Needs the MusicKit app service on the App ID.
/// Labels a failure with the step it happened in and the full underlying error.
struct StepError: LocalizedError {
    let step: String
    let underlying: Error
    var errorDescription: String? { "\(step): \(String(describing: underlying))" }
}

@MainActor
func step<T>(_ name: String, _ body: () async throws -> T) async throws -> T {
    do {
        return try await body()
    } catch {
        print("ChartMatch playlist \(name) failed: \(String(reflecting: error))")
        throw StepError(step: name, underlying: error)
    }
}

@MainActor
func updatePlaylist(name: String, songs: [Song]) async throws -> String {
    guard await MusicAuthorization.request() == .authorized else {
        return "Allow Apple Music access in Settings to make playlists."
    }

    // Look up the chart's catalog songs, then put them back in chart order.
    let ids = songs.map { MusicItemID($0.id) }
    let request = MusicCatalogResourceRequest<MusicKit.Song>(matching: \.id, memberOf: ids)
    let found = try await step("catalog lookup") { try await request.response().items }
    let byID = Dictionary(found.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    let tracks = ids.compactMap { byID[$0] }
    let missing = songs.count - tracks.count

    let library = MusicLibrary.shared
    let description = "Chart Match · updated \(Date().formatted(date: .abbreviated, time: .omitted))"
    let key = "playlistID.\(name)"

    var existing: Playlist?
    if let saved = UserDefaults.standard.string(forKey: key) {
        var lookup = MusicLibraryRequest<Playlist>()
        lookup.filter(matching: \.id, equalTo: MusicItemID(saved))
        existing = try await step("library lookup") { try await lookup.response().items.first }
    }

    let playlist: Playlist
    if let existing {
        playlist = try await step("edit playlist") { try await library.edit(existing, description: description, items: tracks) }
    } else {
        // First time, or the user deleted the old one in the Music app.
        playlist = try await step("create playlist") {
            try await library.createPlaylist(
                name: name, description: description, authorDisplayName: "Chart Match", items: tracks)
        }
    }
    UserDefaults.standard.set(playlist.id.rawValue, forKey: key)

    var message = "\(existing == nil ? "Made" : "Updated") \"\(name)\" with \(tracks.count) songs."
    if missing > 0 { message += " \(missing) songs weren't found in Apple Music." }
    return message
}

func queueSongs(_ songs: [Song]) {
    SKCloudServiceController.requestAuthorization {(status : SKCloudServiceAuthorizationStatus) in
        switch status {
        case .authorized:
            queueSongsAuthorized(songs)
        case .denied, .restricted: break
        default: break
        }
    }
}
