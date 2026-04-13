import SwiftUI

struct ContentView: View {
    @StateObject private var manager = FocusManager.shared
    
    var body: some View {
        Group {
            if manager.isFocusSessionActive {
                KickbackView()
            } else {
                SetupView()
            }
        }
        .animation(.spring(), value: manager.isFocusSessionActive)
    }
}

struct SetupView: View {
    @ObservedObject var manager = FocusManager.shared
    
    var body: some View {
        ZStack {
            Color(uiColor: .systemBackground).ignoresSafeArea()
            
            VStack(spacing: 40) {
                VStack(spacing: 8) {
                    Text("FocusBoy")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundColor(.primary)
                    Text("Free Kickback Mode")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .kerning(2)
                }
                .padding(.top, 60)
                
                Spacer()
                
                VStack(spacing: 20) {
                    Text("\(Int(manager.sessionDurationMinutes)) min")
                        .font(.system(size: 64, weight: .light, design: .monospaced))
                    
                    Slider(value: $manager.sessionDurationMinutes, in: 1...60, step: 1)
                        .tint(.black)
                        .padding(.horizontal, 40)
                    
                    if manager.attemptCount > 0 {
                        VStack(spacing: 4) {
                            Text("\(manager.attemptCount)")
                                .font(.system(.title2, design: .monospaced))
                                .fontWeight(.bold)
                            Text("TOTAL ATTEMPTS BLOCKED")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .kerning(1)
                        }
                        .padding(.top, 10)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    manager.startSession()
                }) {
                    Text("START SESSION")
                        .font(.headline)
                        .kerning(1.5)
                        .foregroundColor(Color(uiColor: .systemBackground))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(Color.primary)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
    }
}

struct KickbackView: View {
    @ObservedObject var manager = FocusManager.shared
    @State private var showAbortConfirm = false
    
    var body: some View {
        ZStack {
            Color(uiColor: .label).ignoresSafeArea() // Inverse of background
            
            VStack(spacing: 30) {
                Spacer()
                
                Text(manager.timeString)
                    .font(.system(size: 80, weight: .thin, design: .monospaced))
                    .foregroundColor(Color(uiColor: .systemBackground))
                
                if manager.attemptCount > 0 {
                    HStack(spacing: 4) {
                        Text("\(manager.attemptCount)")
                            .font(.system(.title2, design: .monospaced))
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                        Text("cheating attempts logged")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .textCase(.uppercase)
                    }
                }
                
                VStack(spacing: 12) {
                    Text("STOP.")
                        .font(.system(size: 60, weight: .black))
                        .foregroundColor(Color(uiColor: .systemBackground))
                    
                    Text("GET BACK TO WORK")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                        .kerning(4)
                }
                
                Text("Instagram is blocked for the next \(Int(manager.timeRemaining / 60) + 1) minutes.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                Button("END SESSION EARLY") {
                    showAbortConfirm = true
                }
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.bottom, 20)
                .alert("Give up?", isPresented: $showAbortConfirm) {
                    Button("Keep Focusing", role: .cancel) { }
                    Button("I'm a Cheater", role: .destructive) {
                        manager.stopSession()
                    }
                } message: {
                    Text("Are you sure you want to stop? Your focus streak will reset.")
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
