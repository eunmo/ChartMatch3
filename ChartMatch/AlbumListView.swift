//
//  AlbumListView.swift
//  ChartMatch
//
//  Created by Eunmo Yang on 2020/09/25.
//

import SwiftUI

struct AlbumListView: View {
    @EnvironmentObject private var currentAlbums: CurrentAlbums
    @StateObject private var artwork = ArtworkStore()

    var body: some View {
        List {
            Section {
                ActionButton(title: currentAlbums.loading ? "Loading" : "Refresh", systemImage: "arrow.clockwise", busy: currentAlbums.loading) {
                    currentAlbums.refresh()
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }
            if !currentAlbums.albums.isEmpty {
                Section {
                    ForEach(currentAlbums.albums) { album in
                        Link(destination: URL(string: album.url)!) {
                            ChartRow(rank: album.rank, title: album.name, artist: album.artist,
                                     artwork: artwork.artworks[album.id], trailing: "arrow.up.right")
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("\(currentAlbums.albums.count) albums")
                } footer: {
                    Text("Tap an album to open it in Music.")
                }
            }
        }
        .listStyle(.insetGrouped)
        .overlay {
            if currentAlbums.albums.isEmpty && !currentAlbums.loading {
                ContentUnavailableView("No chart loaded", systemImage: "opticaldisc",
                                       description: Text("Tap Refresh to load it."))
                    .padding(.top, 120)
            }
        }
        .navigationTitle(Text("Current Albums"))
        .task(id: currentAlbums.albums.map(\.id)) {
            await artwork.loadAlbums(currentAlbums.albums.map(\.id))
        }
    }
}

#Preview {
    NavigationStack {
        AlbumListView().environmentObject(CurrentAlbums())
    }
}
