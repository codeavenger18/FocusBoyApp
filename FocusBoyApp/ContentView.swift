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
    @State private var showingAddSchedule = false
    @State private var scheduleToEdit: FocusSchedule?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(uiColor: .systemGroupedBackground).ignoresSafeArea()
                
                List {
                    Section {
                        VStack(spacing: 8) {
                            Text("FocusBoy")
                                .font(.system(size: 40, weight: .black, design: .rounded))
                                .padding(.top, 10)
                            
                            Text("Advanced Focus Control")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .kerning(2)
                                .textCase(.uppercase)
                        }
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                    }
                    
                    Section(header: Text("Manual Session")) {
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                Text("\(Int(manager.sessionDurationMinutes)) min")
                                    .font(.system(.title2, design: .monospaced))
                                    .fontWeight(.bold)
                                Spacer()
                            }
                            
                            Slider(value: $manager.sessionDurationMinutes, in: 1...120, step: 5)
                                .tint(.primary)
                        }
                        .padding(.vertical, 8)
                        
                        Toggle(isOn: $manager.isStrictMode) {
                            VStack(alignment: .leading) {
                                Text("Strict Mode")
                                    .font(.headline)
                                Text("No quitting allowed once started")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Section(header: HStack {
                        Text("Schedules")
                        Spacer()
                        Button(action: { showingAddSchedule = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                        }
                    }) {
                        if manager.schedules.isEmpty {
                            Text("No schedules created")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(manager.schedules) { schedule in
                                Button(action: { scheduleToEdit = schedule }) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(schedule.name)
                                                .font(.headline)
                                                .foregroundColor(.primary)
                                            Text("\(formatTime(schedule.startTime)) - \(formatTime(schedule.endTime))")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        if schedule.isEnabled {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    if manager.attemptCount > 0 {
                        Section(header: Text("Daily Stats")) {
                            HStack {
                                Text("Attempts Blocked Today")
                                Spacer()
                                Text("\(manager.attemptCount)")
                                    .fontWeight(.bold)
                                    .foregroundColor(.red)
                            }
                        }
                    }
                    
                    Section {
                        Button(action: {
                            manager.startSession()
                        }) {
                            Text("START FOCUS")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(Color(uiColor: .systemBackground)) // Adaptive text color
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .listRowBackground(Color.primary) // Adaptive background color (Black in light, White in dark)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddSchedule) {
                ScheduleEditorView(schedule: FocusSchedule.defaultSchedule, isNew: true)
            }
            .sheet(item: $scheduleToEdit) { schedule in
                ScheduleEditorView(schedule: schedule, isNew: false)
            }
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct KickbackView: View {
    @ObservedObject var manager = FocusManager.shared
    @State private var showAbortConfirm = false
    
    var body: some View {
        ZStack {
            Color(uiColor: .label).ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Progress Ring
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 10)
                        .frame(width: 260, height: 260)
                    
                    Circle()
                        .trim(from: 0.0, to: CGFloat(manager.progress))
                        .stroke(Color.red, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .frame(width: 260, height: 260)
                        .rotationEffect(Angle(degrees: -90))
                        .animation(.linear(duration: 1.0), value: manager.progress)
                    
                    VStack(spacing: 8) {
                        Text(manager.timeString)
                            .font(.system(size: 60, weight: .light, design: .monospaced))
                            .foregroundColor(Color(uiColor: .systemBackground))
                        
                        Text("REMAINING")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                            .kerning(2)
                    }
                }
                
                VStack(spacing: 16) {
                    Text("KEEP OUT.")
                        .font(.system(size: 50, weight: .black))
                        .foregroundColor(Color(uiColor: .systemBackground))
                    
                    if manager.attemptCount > 0 {
                        Text("\(manager.attemptCount) attempts logged")
                            .font(.headline)
                            .foregroundColor(.red)
                            .textCase(.uppercase)
                    }
                    
                    Text("Stay focused. Finish what you started.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if !manager.isStrictMode {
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
                        Text("Strict Mode is off, but your focus streak will reset.")
                    }
                } else {
                    Text("🔒 STRICT MODE ACTIVE")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .padding(.bottom, 40)
                }
            }
        }
    }
}
