// xcode: set sdk=iOS

//
//  GreetingView.swift
//  Files.xcfilescontainer
//
//  Created by csuftitan on 10/27/26.
//

import SwiftUI

struct GreetingView: View {
    @AppStorage("hasSeenGreeting") private var hasSeenGreeting = false
    
    var body: some View {
        NavigationStack{
            VStack(spacing:20) {
                Text("Welcome!")
                    .font(.largeTitle.bold())
                
                Button("Let's get started") {
                    hasSeenGreeting=true
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

#Preview {
    GreetingView()
}
