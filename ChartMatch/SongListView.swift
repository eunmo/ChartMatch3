//
//  SongListView.swift
//  ChartMatch
//
//  Created by Eunmo Yang on 2020/09/25.
//

import SwiftUI

struct SongListView: View {
    @EnvironmentObject private var songs: CurrentSongs
    @StateObject private var artwork = ArtworkStore()
    var title: String
    var canMakePlaylist = false
    @State private var makingPlaylist = false
    @State private var playlistResult: String?

    var body: some View {
        List {
            Section {
                HStack(spacing: 10) {
                    ActionButton(title: songs.loading ? "Loading" : "Refresh", systemImage: "arrow.clockwise", busy: songs.loading) {
                        songs.refresh()
                    }
                    ActionButton(title: "Add to queue", systemImage: "text.line.last.and.arrowtriangle.forward") {
                        queueSongs(songs.songs)
                    }
                    .disabled(songs.songs.isEmpty)
                    .opacity(songs.songs.isEmpty ? 0.4 : 1)
                    if canMakePlaylist {
                        ActionButton(title: makingPlaylist ? "Updating" : "Playlist", systemImage: "music.note.list", busy: makingPlaylist, action: updatePlaylistTapped)
                            .disabled(songs.songs.isEmpty)
                            .opacity(songs.songs.isEmpty ? 0.4 : 1)
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if !songs.songs.isEmpty {
                Section {
                    ForEach(songs.songs) { song in
                        Button {
                            playSongs(songs.songsFrom(song))
                        } label: {
                            ChartRow(rank: song.rank, title: song.name, artist: song.artist,
                                     artwork: artwork.artworks[song.id])
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("\(songs.songs.count) singles")
                } footer: {
                    Text("Tap a song to play the chart from there.")
                }
            }
        }
        .listStyle(.insetGrouped)
        .overlay {
            if songs.songs.isEmpty && !songs.loading {
                ContentUnavailableView("No chart loaded", systemImage: "music.note.list",
                                       description: Text("Tap Refresh to load it."))
                    .padding(.top, 120)
            }
        }
        .navigationTitle(Text(verbatim: title))
        .task(id: songs.songs.map(\.id)) {
            await artwork.loadSongs(songs.songs.map(\.id))
        }
        .alert(playlistResult ?? "", isPresented: Binding(
            get: { playlistResult != nil },
            set: { if !$0 { playlistResult = nil } })) {
            Button("OK") {}
        }
    }

    private func updatePlaylistTapped() {
        makingPlaylist = true
        let chart = songs.songs
        Task {
            let start = Date()
            var message: String
            do {
                message = try await updatePlaylist(name: title, songs: chart)
            } catch {
                message = "Failed: \(error.localizedDescription)"
            }
            message += String(format: " (%.1fs)", Date().timeIntervalSince(start))
            makingPlaylist = false
            playlistResult = message
        }
    }
}

#Preview {
    NavigationStack {
        SongListView(title: "Title").environmentObject(CurrentSongs(.current))
    }
}
