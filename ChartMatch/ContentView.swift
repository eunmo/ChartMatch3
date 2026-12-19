//
//  ContentView.swift
//  ChartMatch
//
//  Created by Eunmo Yang on 2020/09/24.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var singles = CurrentSongs(.current)
    @StateObject private var albums = CurrentAlbums()
    @StateObject private var shuffle = CurrentSongs(.shuffle)

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        SongListView(title: "Current Singles", canMakePlaylist: true).environmentObject(singles)
                    } label: {
                        MenuRow(title: "Current Singles", systemImage: "music.note")
                    }
                    NavigationLink {
                        AlbumListView().environmentObject(albums)
                    } label: {
                        MenuRow(title: "Current Albums", systemImage: "opticaldisc.fill")
                    }
                    NavigationLink {
                        SongListView(title: "Random Shuffle").environmentObject(shuffle)
                    } label: {
                        MenuRow(title: "Random Shuffle", systemImage: "shuffle")
                    }
                }
            }
            .navigationTitle("Chart Match")
        }
    }
}

/// Menu row: an accent-coloured symbol and a title.
struct MenuRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(.tint)
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    ContentView()
}
