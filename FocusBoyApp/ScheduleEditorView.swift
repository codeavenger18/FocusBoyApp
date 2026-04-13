import SwiftUI

struct ScheduleEditorView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var manager = FocusManager.shared
    @State var schedule: FocusSchedule
    
    let isNew: Bool
    
    let dayInitials = ["S", "M", "T", "W", "T", "F", "S"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Details")) {
                    TextField("Schedule Name", text: $schedule.name)
                }
                
                Section(header: Text("Time Window")) {
                    DatePicker("Start Time", selection: $schedule.startTime, displayedComponents: .hourAndMinute)
                    DatePicker("End Time", selection: $schedule.endTime, displayedComponents: .hourAndMinute)
                }
                
                Section(header: Text("Active Days")) {
                    HStack {
                        ForEach(1...7, id: \.self) { day in
                            VStack {
                                Text(dayInitials[day-1])
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(schedule.weekdays.contains(day) ? .white : .primary)
                                    .frame(width: 34, height: 34)
                                    .background(schedule.weekdays.contains(day) ? Color.primary : Color(uiColor: .systemGray6))
                                    .clipShape(Circle())
                                    .onTapGesture {
                                        if schedule.weekdays.contains(day) {
                                            schedule.weekdays.remove(day)
                                        } else {
                                            schedule.weekdays.insert(day)
                                        }
                                    }
                            }
                        }
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                }
                
                Section {
                    Toggle("Enabled", isOn: $schedule.isEnabled)
                }
                
                if !isNew {
                    Section {
                        Button(role: .destructive) {
                            manager.schedules.removeAll(where: { $0.id == schedule.id })
                            dismiss()
                        } label: {
                            Text("Delete Schedule")
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .navigationTitle(isNew ? "New Schedule" : "Edit Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if isNew {
                            manager.schedules.append(schedule)
                        } else if let index = manager.schedules.firstIndex(where: { $0.id == schedule.id }) {
                            manager.schedules[index] = schedule
                        }
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}
