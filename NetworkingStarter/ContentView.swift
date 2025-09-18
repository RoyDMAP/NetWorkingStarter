//
//  ContentView.swift
//  NetworkingStarter
//
//  Created by Roy Dimapilis on 9/17/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PostsViewModel()
    @State private var selectedFilter = 0
    
    var body: some View {
        NavigationView {
            VStack {
                Picker("Filter by User", selection: $selectedFilter) {
                    Text("All").tag(0)
                    Text("User 1").tag(1)
                    Text("User 2").tag(2)
                    Text("User 3").tag(3)
                    Text("User 4").tag(4)
                    Text("User 5").tag(5)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .onChange(of: selectedFilter) { newValue in
                    Task {
                        let userId = newValue == 0 ? nil : newValue
                        viewModel.selectedUserId = userId
                        await viewModel.load()
                    }
                }
                
                switch viewModel.state {
                case .idle:
                    VStack {
                        Image(systemName: "doc.text")
                            .imageScale(.large)
                            .foregroundStyle(.tint)
                        Text("Tap to load posts")
                    }
                    
                case .loading:
                    VStack {
                        ProgressView()
                        Text("Loading posts...")
                    }
                    
                case .loaded:
                    List(viewModel.posts) { post in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(post.title)
                                .font(.headline)
                                .lineLimit(2)
                            Text(post.body)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(3)
                            HStack {
                                Text("User \(post.userId)")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                Spacer()
                                Text("ID: \(post.id)")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .refreshable {
                        await viewModel.load()
                    }
                    
                case .failed(let error):
                    VStack {
                        Image(systemName: "exclamationmark.triangle")
                            .imageScale(.large)
                            .foregroundStyle(.red)
                        Text("Error")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task {
                                await viewModel.load()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .navigationTitle("Posts")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Load") {
                        Task {
                            await viewModel.load()
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.load()
        }
    }
}

#Preview {
    ContentView()
}
