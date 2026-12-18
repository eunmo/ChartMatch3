//
//  SongListView.swift
//  ChartMatch
//
//  Created by Eunmo Yang on 2020/09/25.
//

import SwiftUI

struct SongListView: View {
    @EnvironmentObject private var songs: CurrentSongs
    var title: String
    var canMakePlaylist = false
    @State private var makingPlaylist = false
    @State private var playlistResult: String?

    var body: some View {
        List {
            Section {
                if songs.loading {
                    Text("Loading...")
                } else {
                    Button("Refresh") {
                        songs.refresh()
                    }
                }
                if !songs.songs.isEmpty {
                    Button("Add to queue") {
                        queueSongs(songs.songs)
                    }
                    if canMakePlaylist {
                        if makingPlaylist {
                            Text("Updating playlist...")
                        } else {
                            Button("Update playlist") {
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
                    }
                }
            }
            Section(header: Text("Singles")) {
                ForEach(songs.songs) { song in
                    Button(action: {
                        playSongs(songs.songsFrom(song))
                    }) {
                        SongListCellView(song: song)
                    }
                }
            }
        }
        .navigationBarTitle(Text(verbatim: title))
        .alert(playlistResult ?? "", isPresented: Binding(
            get: { playlistResult != nil },
            set: { if !$0 { playlistResult = nil } })) {
            Button("OK") {}
        }
    }
}

struct SongListView_Previews: PreviewProvider {
    static var previews: some View {
        SongListView(title: "Title").environmentObject(CurrentSongs(.current))
    }
}
