import SwiftUI

/// LIB-04 … LIB-06 / appendix A.8. With programs it is the ready-made browser from Home
/// (Figma "Custom / Ready-made routines", node 1408:12024); without, the user's own list in Library.
struct TemplatesView: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.dismiss) private var dismiss
    /// False in Library, where plans have their own tab.
    var showsPrograms = true
    /// Opens on Templates, e.g. from Home's "Start from a ready-made one".
    var opensPrograms = false
    @State private var segment: Segment = .mine
    @State private var mine: [WorkoutTemplate] = []
    @State private var programs: [TemplateRepository.Program] = []
    @State private var editing: WorkoutTemplate?
    @State private var toDelete: WorkoutTemplate?
    @State private var didPickSegment = false

    enum Segment: Hashable { case mine, programs }

    var body: some View {
        Group {
            if showsPrograms { browser } else { list }
        }
        .navigationDestination(item: $editing) { template in
            TemplateEditorView(template: template)
        }
        .confirmationDialog("Delete template?", isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }), titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let toDelete { env.templates.delete(toDelete) }
                reload()
            }
        }
        .onAppear {
            reload()
            // Only on first appear, so coming back from the editor keeps the chosen tab.
            if !didPickSegment, showsPrograms, opensPrograms || mine.isEmpty { segment = .programs }
            didPickSegment = true
        }
    }

    /// Library: the user's routines.
    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if mine.isEmpty { emptyMine }
                cards(mine, editable: true)
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle("Library")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New routine", systemImage: "plus") {
                    editing = env.templates.create(name: "")
                }
                .tint(.white)
            }
        }
    }

    /// Home: "Find your next routine" with Templates / My routines.
    private var browser: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Find your next routine").font(.largeTitle.weight(.medium))
                    Text("Explore ready-to-use workouts and make them your own.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                SegmentTabs(selection: $segment, options: [(.programs, "Templates"), (.mine, "My routines")])
                switch segment {
                case .mine:
                    VStack(alignment: .leading, spacing: 8) {
                        if mine.isEmpty { emptyMine }
                        cards(mine, editable: true)
                    }
                case .programs:
                    ForEach(programs) { program in
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(AppEnvironment.splitName(for: program.name)).font(.headline.weight(.medium))
                                Text(Self.summary(program.name)).font(.subheadline).foregroundStyle(.secondary)
                            }
                            VStack(spacing: 8) { cards(program.templates, editable: false) }
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom)
        }
        .background(Color.black.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                CircleIconButton(icon: "IconClose", label: "Close") { dismiss() }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
            // Content scrolls under the bar, so it needs its own black.
            .background(Color.black.ignoresSafeArea(edges: .top))
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Routines")
    }

    private var emptyMine: some View {
        Text("Build a routine, add a ready-made one, or save a finished workout as a routine.")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
    }

    private func cards(_ templates: [WorkoutTemplate], editable: Bool) -> some View {
        ForEach(templates) { template in
            TemplateCard(template: template, onEdit: editable ? { editing = template } : nil, onDuplicate: {
                env.templates.duplicate(template)
                if !editable { segment = .mine }
                reload()
            }, onDelete: editable ? { toDelete = template } : nil)
        }
    }

    /// One line under a program's name.
    // ponytail: keyed by seed program name; move into templates.json if programs get added often
    static func summary(_ program: String) -> LocalizedStringKey {
        switch program {
        case "Full Body 3×": "Train your major muscle groups, 3 days a week."
        case "Upper/Lower 4×": "Upper body and lower body on alternate days, 4 days a week."
        case "Push/Pull/Legs 6×": "Pushing, pulling and legs, up to 6 days a week."
        case "5×5": "Build strength with compound lifts."
        case "Get Lean 3×": "Full-body circuits that keep you moving, 3 days a week."
        default: ""
        }
    }

    private func reload() {
        mine = env.templates.userTemplates()
        // The user's plan first, then the other programs in seed order.
        let all = env.templates.programs()
        programs = all.filter { $0.name == env.settings.planProgram } + all.filter { $0.name != env.settings.planProgram }
    }
}

/// Two tabs in a glass track; the selected one is a blue pill (Figma "Tab").
struct SegmentTabs<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [(value: Value, label: LocalizedStringKey)]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                let selected = option.value == selection
                Button {
                    withAnimation(.snappy) { selection = option.value }
                } label: {
                    Text(option.label)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(selected ? Color.white : Color.white.opacity(0.7))
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background {
                            if selected {
                                Capsule().fill(Theme.primaryGradient)
                                    .overlay(Capsule().strokeBorder(Theme.accent.opacity(0.5)))
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Theme.glassFill, in: Capsule())
        .overlay(Capsule().strokeBorder(Theme.border))
    }
}

/// A template in the list; long-press for edit, duplicate and delete.
struct TemplateCard: View {
    let template: WorkoutTemplate
    var onEdit: (() -> Void)?
    var onDuplicate: () -> Void
    var onDelete: (() -> Void)?

    var body: some View {
        NavigationLink {
            TemplateDetailView(template: template)
        } label: {
            TemplateRowCard(template: template)
        }
        .buttonStyle(.plain)
        .contextMenu {
            if let onEdit { Button("Edit", systemImage: "pencil", action: onEdit) }
            Button("Duplicate", systemImage: "plus.square.on.square", action: onDuplicate)
            if let onDelete { Button("Delete", systemImage: "trash", role: .destructive, action: onDelete) }
        }
    }
}

/// Name, first exercises, then exercises, sets and minutes (Figma ready-made routine card).
struct TemplateRowCard: View {
    @Environment(AppEnvironment.self) private var env
    let template: WorkoutTemplate

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(template.name).font(.callout.weight(.medium)).lineLimit(1)
                    Text(template.orderedExercises.compactMap { env.planExercise(for: $0)?.name }.prefix(3).joined(separator: " · "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                RoutineMeta(template: template)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image("IconChevron").accessibilityHidden(true)
        }
        .padding(16)
        .padding(.vertical, 4)
        .glassCard(cornerRadius: 28)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Create and edit a routine (LIB-06), Figma "Custom / New routine" (node 1408:11900): name,
/// training days, exercises with sets, reps and rest. Changes apply as you go; closing keeps them.
struct TemplateEditorView: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.dismiss) private var dismiss
    @Bindable var template: WorkoutTemplate
    @State private var isPickerPresented = false
    @State private var isReordering = false
    @State private var replacing: TemplateExercise?
    /// The exercise showing its sets, reps and rest; the first one to begin with.
    @State private var expanded: UUID?
    @FocusState private var isNameFocused: Bool
    /// A routine just created (no name, no exercises): "New Routine", name field focused, and
    /// thrown away if left without exercises.
    @State private var isNew: Bool

    init(template: WorkoutTemplate) {
        self.template = template
        _isNew = State(initialValue: template.name.isEmpty && template.orderedExercises.isEmpty)
        _expanded = State(initialValue: template.orderedExercises.first?.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Routine name").font(.headline.weight(.medium))
                    TextField("Name your routine", text: $template.name)
                        .focused($isNameFocused)
                        .submitLabel(.done)
                        .font(.callout)
                        .padding(.horizontal, 20)
                        .frame(minHeight: 52)
                        .background(Theme.glassFill, in: Capsule())
                        .overlay(Capsule().strokeBorder(Theme.border))
                        .accessibilityIdentifier("routineName")
                }
                VStack(alignment: .leading, spacing: 16) {
                    Text("Training days").font(.headline.weight(.medium))
                    RoutineDaysPicker(selection: Binding(get: { template.weekdays }, set: { env.templates.setDays($0, for: template) }))
                    Text(daysFooter).font(.subheadline).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 16) {
                    Text("Exercises").font(.headline.weight(.medium))
                    exercisesCard
                }
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.black.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .safeAreaInset(edge: .bottom) {
            Button("Save Routine") { dismiss() }
                .buttonStyle(.primary)
                .disabled(template.orderedExercises.isEmpty)
                .accessibilityIdentifier("saveRoutine")
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 8)
                .background(Theme.bottomFade)
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle(isNew ? "New Routine" : "Edit Routine")
        .onAppear { if isNew { isNameFocused = true } }
        .onDisappear(perform: finish)
        .sheet(item: $replacing) { item in
            ExercisePickerView(title: "Replace exercise", allowsMultipleSelection: false) { selected in
                if let exercise = selected.first { env.templates.replaceExercise(item, with: exercise) }
            }
            .environment(env)
        }
        .sheet(isPresented: $isPickerPresented) {
            ExercisePickerView(title: "Add exercises") { selected in
                for exercise in selected { env.templates.addExercise(exercise, to: template) }
                expanded = template.orderedExercises.last?.id
            }
            .environment(env)
        }
        .sheet(isPresented: $isReordering) { reorderSheet }
    }

    /// ✕, the title, and Reorder.
    private var header: some View {
        ZStack {
            Text(isNew ? "New Routine" : "Edit Routine").font(.callout.weight(.medium))
            HStack {
                CircleIconButton(icon: "IconClose", label: "Close") { dismiss() }
                Spacer()
                if template.orderedExercises.count > 1 {
                    Button { isReordering = true } label: {
                        Text("Reorder").font(.subheadline.weight(.medium)).glassPill()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
        // Content scrolls under the bar, so it needs its own black.
        .background(Color.black.ignoresSafeArea(edges: .top))
    }

    @ViewBuilder
    private var exercisesCard: some View {
        let items = template.orderedExercises
        VStack(spacing: 32) {
            if items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "dumbbell.fill")
                        .font(.callout)
                        .foregroundStyle(Theme.accent)
                        .frame(width: 48, height: 48)
                        .background(Theme.accent.opacity(0.1), in: Circle())
                        .overlay(Circle().strokeBorder(Theme.accent.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [2, 2])))
                        .padding(.bottom, 8)
                        .accessibilityHidden(true)
                    Text("No exercise yet").font(.title3.weight(.medium))
                    Text("Add exercises to start building your workout.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 16)
            } else {
                VStack(spacing: 16) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        if index > 0 { Rectangle().fill(Theme.border).frame(height: 0.5) }
                        TemplateExerciseRow(
                            item: item,
                            isExpanded: expanded == item.id,
                            onToggle: { withAnimation(.snappy) { expanded = expanded == item.id ? nil : item.id } },
                            onReplace: { replacing = item },
                            onRemove: { env.templates.removeExercise(item) }
                        )
                    }
                }
            }
            Button { isPickerPresented = true } label: {
                HStack(spacing: 6) {
                    Image("IconPlusDark").accessibilityHidden(true)
                    Text("Add Exercises")
                }
            }
            .buttonStyle(.primary)
            .accessibilityIdentifier("addRoutineExercises")
        }
        .padding(16)
        .glassCard(cornerRadius: 28)
    }

    private var reorderSheet: some View {
        NavigationStack {
            List {
                ForEach(template.orderedExercises) { item in
                    Text(item.exercise?.name ?? "").listRowBackground(Theme.listRow)
                }
                .onMove { env.templates.move(in: template, from: $0, to: $1) }
            }
            .environment(\.editMode, .constant(.active))
            .screenBackground()
            .navigationTitle("Reorder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { isReordering = false } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// Days are optional; one routine per day, so picking a taken day moves it here.
    private var daysFooter: String {
        let symbols = Calendar(identifier: .iso8601).shortWeekdaySymbols
        let taken = env.templates.userTemplates()
            .filter { $0.id != template.id && !$0.name.isEmpty }
            .flatMap { other in other.weekdays.map { ($0, other.name) } }
            .sorted { $0.0 < $1.0 }
            .map { String(localized: "\(symbols[$0.0 % 7]) is \($0.1)") }
        let base = String(localized: "Selected days will appear in This Week.")
        return taken.isEmpty ? base : base + " " + taken.joined(separator: ", ") + ". " + String(localized: "Picking one of those moves it here.")
    }

    /// Leaving: a new routine without exercises is thrown away; an unnamed one is named after its muscles.
    private func finish() {
        if template.orderedExercises.isEmpty {
            if isNew { env.templates.delete(template) }
        } else if template.name.trimmingCharacters(in: .whitespaces).isEmpty {
            let muscles = template.orderedExercises.compactMap(\.exercise?.primaryMuscle)
            template.name = env.templates.uniqueName(RoutineNaming.name(primaryMuscles: muscles))
        }
        env.templates.save()
        env.dataDidChange()
    }
}

/// Mon … Sun circles for a routine's days (ISO weekdays, 1 = Monday).
struct RoutineDaysPicker: View {
    @Binding var selection: Set<Int>

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1...7, id: \.self) { iso in
                let isOn = selection.contains(iso)
                Button {
                    if isOn { selection.remove(iso) } else { selection.insert(iso) }
                } label: {
                    Text(Calendar(identifier: .iso8601).shortWeekdaySymbols[iso % 7])
                        .font(.callout)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background {
                            if isOn {
                                Circle().fill(Theme.accent.opacity(0.28))
                                    .overlay(Circle().fill(Theme.primaryGradient).padding(4))
                            } else {
                                Circle().fill(Theme.glassFill).overlay(Circle().strokeBorder(Theme.border))
                            }
                        }
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel(Calendar(identifier: .iso8601).weekdaySymbols[iso % 7])
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }
}

/// One exercise in the routine editor: photo, name, "3 Sets • 10 reps", ⋯ to replace or remove.
/// Tapping it shows sets, reps and rest.
struct TemplateExerciseRow: View {
    @Bindable var item: TemplateExercise
    let isExpanded: Bool
    let onToggle: () -> Void
    let onReplace: () -> Void
    let onRemove: () -> Void

    private static let restOptions = [0, 30, 45, 60, 75, 90, 120, 150, 180, 240, 300]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) {
                Button(action: onToggle) {
                    HStack(spacing: 16) {
                        ExercisePhoto(exercise: item.exercise, width: 66, height: 48)
                            .frame(width: 60, height: 60)
                            .background(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.exercise?.name ?? "").font(.callout.weight(.medium)).lineLimit(1)
                            Text(summary).font(.subheadline).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(isExpanded ? "Hides sets, reps and rest" : "Shows sets, reps and rest")
                optionsMenu
            }
            if isExpanded { values }
        }
    }

    /// "3 Sets • 10 reps", "3 Sets" for timed exercises.
    private var summary: String {
        let sets = String(AttributedString(localized: "^[\(item.setCount) Set](inflect: true)").characters)
        guard item.exercise?.type != .duration, item.targetReps > 0 else { return sets }
        return sets + " • " + String(AttributedString(localized: "^[\(item.targetReps) rep](inflect: true)").characters)
    }

    private var optionsMenu: some View {
        Menu {
            Button("Replace exercise", systemImage: "arrow.left.arrow.right", action: onReplace)
            Button("Remove", systemImage: "trash", role: .destructive, action: onRemove)
        } label: {
            Image("IconEllipsis")
                .frame(width: Theme.minTap, height: Theme.minTap)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Options for \(item.exercise?.name ?? "")")
    }

    private var values: some View {
        HStack(spacing: 8) {
            valueMenu("Sets", value: "\(item.setCount)", selection: $item.setCount, options: Array(1...10)) { "\($0)" }
            if item.exercise?.type != .duration {
                valueMenu("Reps", value: "\(item.targetReps)", selection: $item.targetReps,
                          options: Array(Set(Array(1...30) + [item.targetReps])).sorted()) { "\($0)" }
            }
            valueMenu("Rest", value: Self.rest(item.restSec), selection: $item.restSec,
                      options: Array(Set(Self.restOptions + [item.restSec])).sorted(), label: Self.rest)
        }
    }

    private static func rest(_ seconds: Int) -> String {
        seconds == 0 ? String(localized: "Off") : DurationFormatter.clock(seconds)
    }

    /// Label over a capsule; tapping it opens a menu of values.
    private func valueMenu(_ title: LocalizedStringKey, value: String, selection: Binding<Int>, options: [Int], label: @escaping (Int) -> String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.callout.weight(.medium))
            Menu {
                Picker(title, selection: selection) {
                    ForEach(options, id: \.self) { Text(label($0)).tag($0) }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(value).font(.callout).monospacedDigit().foregroundStyle(.white)
                    Spacer(minLength: 0)
                    Image("IconUpDown").accessibilityHidden(true)
                }
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Theme.glassFill, in: Capsule())
                .overlay(Capsule().strokeBorder(Theme.border))
                .contentShape(Capsule())
            }
            .accessibilityLabel(Text(title) + Text(" \(value)"))
        }
        .frame(maxWidth: .infinity)
    }
}
