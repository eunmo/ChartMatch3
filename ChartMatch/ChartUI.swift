//
//  ChartUI.swift
//  ChartMatch
//
//  Shared pieces for the chart lists: glass action buttons, rows with
//  artwork, and an artwork cache filled from the Apple Music catalog.
//

import MusicKit
import SwiftUI

/// Neutral Liquid Glass action button: accent-coloured icon, plain label.
struct ActionButton: View {
    let title: String
    let systemImage: String
    var busy = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                if busy {
                    ProgressView().frame(height: 22)
                } else {
                    Image(systemName: systemImage)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(.tint)
                        .frame(height: 22)
                }
                Text(title)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, minHeight: 68)
            .contentShape(.rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 20))
        .disabled(busy)
    }
}

/// Rank · artwork · title / artist.
struct ChartRow: View {
    let rank: Int
    let title: String
    let artist: String
    let artwork: Artwork?
    var trailing = "play.fill"

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.system(.headline, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(minWidth: 24)
            Group {
                if let artwork {
                    ArtworkImage(artwork, width: 48, height: 48)
                } else {
                    Image(systemName: "music.note")
                        .font(.system(size: 18))
                        .foregroundStyle(.tertiary)
                        .frame(width: 48, height: 48)
                        .background(Color(.tertiarySystemFill))
                }
            }
            .clipShape(.rect(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(verbatim: artist)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            Image(systemName: trailing)
                .font(.footnote)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
    }
}

/// Catalog artwork by Apple Music id. Only looks things up when the user has
/// already allowed Apple Music access, so opening a list never prompts.
@MainActor
final class ArtworkStore: ObservableObject {
    @Published private(set) var artworks: [String: Artwork] = [:]

    func loadSongs(_ ids: [String]) async {
        for chunk in missing(ids) {
            let request = MusicCatalogResourceRequest<MusicKit.Song>(matching: \.id, memberOf: chunk.map { MusicItemID($0) })
            guard let response = try? await request.response() else { continue }
            for item in response.items { artworks[item.id.rawValue] = item.artwork }
        }
    }

    func loadAlbums(_ ids: [String]) async {
        for chunk in missing(ids) {
            let request = MusicCatalogResourceRequest<MusicKit.Album>(matching: \.id, memberOf: chunk.map { MusicItemID($0) })
            guard let response = try? await request.response() else { continue }
            for item in response.items { artworks[item.id.rawValue] = item.artwork }
        }
    }

    private func missing(_ ids: [String]) -> [[String]] {
        guard MusicAuthorization.currentStatus == .authorized else { return [] }
        let todo = ids.filter { artworks[$0] == nil }
        return stride(from: 0, to: todo.count, by: 50).map { Array(todo[$0..<min($0 + 50, todo.count)]) }
    }
}
