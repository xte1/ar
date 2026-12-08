import SwiftUI

struct ContentView: View {
    @State private var openWindows: [FloatingWindowItem] = []
    @State private var showLauncherMenu: Bool = true
    @State private var resetARTrigger: Bool = false
    
    var body: some View {
        ZStack {
            // Live AR Camera Feed
            ARCameraContainer(resetTrigger: $resetARTrigger)
                .ignoresSafeArea()
            
            // Floating Spatial Windows Layer
            ZStack {
                ForEach($openWindows) { $window in
                    FloatingAppWindowView(item: $window) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            openWindows.removeAll { $0.id == window.id }
                        }
                    }
                }
            }
            
            // VisionOS-style Floating App Launcher Grid
            if showLauncherMenu {
                VStack(spacing: 22) {
                    Text("البيئة المكانية")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.9))
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 20)], spacing: 20) {
                        ForEach(MiniAppType.allCases) { app in
                            Button {
                                launchApp(app)
                            } label: {
                                VStack(spacing: 8) {
                                    ZStack {
                                        Circle()
                                            .fill(.ultraThinMaterial)
                                            .frame(width: 68, height: 68)
                                            .overlay(
                                                Circle()
                                                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
                                            )
                                            .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
                                        
                                        Image(systemName: app.icon)
                                            .font(.system(size: 28))
                                            .foregroundStyle(app.color)
                                    }
                                    
                                    Text(app.rawValue)
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .shadow(radius: 2)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.vertical, 26)
                .background(.ultraThinMaterial.opacity(0.65))
                .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(Color.white.opacity(0.35), lineWidth: 1)
                )
                .padding(.horizontal, 24)
                .transition(.scale.combined(with: .opacity))
            }
            
            // Bottom VisionOS Control Bar
            VStack {
                Spacer()
                HStack(spacing: 18) {
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                            showLauncherMenu.toggle()
                        }
                    } label: {
                        Image(systemName: showLauncherMenu ? "square.grid.2x2.fill" : "square.grid.2x2")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    
                    Button {
                        resetARTrigger = true
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    
                    if !openWindows.isEmpty {
                        Button {
                            withAnimation {
                                openWindows.removeAll()
                            }
                        } label: {
                            Image(systemName: "trash")
                                .font(.title3)
                                .foregroundStyle(.red)
                                .padding(12)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial.opacity(0.8))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
                .padding(.bottom, 16)
            }
        }
    }
    
    private func launchApp(_ type: MiniAppType) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            var newItem = FloatingWindowItem(type: type)
            let offsetShift = CGFloat(openWindows.count * 18)
            newItem.offset = CGSize(width: offsetShift, height: offsetShift - 30)
            openWindows.append(newItem)
            showLauncherMenu = false
        }
    }
}
