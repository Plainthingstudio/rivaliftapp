import SwiftUI

/// Custom mode on Home (PLAN-05), Figma "Custom / Home" (node 1408:11603): a blue header with
/// the week by routine, the user's routines with ▶, and "Something different today".
struct CustomHome: View {
    @Environment(AppEnvironment.self) private var env
    /// Nil without a plan: the title is then plain "Home" instead of the mode menu.
    var homeMode: Binding<HomeMode>?
    var streak: Int?
    @State private var routines: [WorkoutTemplate] = []
    @State private var week: [RoutineWeek.Day] = []
    @State private var editing: WorkoutTemplate?
    @State private var toDelete: WorkoutTemplate?
    @State private var isBrowsing = false
    @State private var isIntroPresented = false
    @State private var buildAfterIntro = false

    private static let today = (Calendar.current.component(.weekday, from: Date()) + 5) % 7 + 1 // ISO: Monday = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            hero
            VStack(alignment: .leading, spacing: 16) {
                header
                if routines.isEmpty {
                    emptyCard
                } else {
                    ForEach(routines) { row($0) }
                }
                SomethingDifferentRow()
            }
            .padding(.horizontal)
        }
        .navigationDestination(item: $editing) { TemplateEditorView(template: $0) }
        .navigationDestination(isPresented: $isBrowsing) { TemplatesView(opensPrograms: true) }
        .confirmationDialog("Delete \(toDelete?.name ?? "")?", isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }), titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let toDelete { env.templates.delete(toDelete) }
                reload()
            }
        } message: {
            Text("Your past workouts stay in History.")
        }
        .sheet(isPresented: $isIntroPresented, onDismiss: introDismissed) {
            CustomIntroSheet {
                buildAfterIntro = true
                isIntroPresented = false
            }
        }
        .onAppear {
            reload()
            if !env.settings.hasSeenCustomIntro { isIntroPresented = true }
        }
        .onChange(of: env.dataVersion) { _, _ in reload() }
    }

    // MARK: Header

    /// Date, "Custom ▾", the streak and this week's days on a blue fade with rounded bottom corners.
    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(Date(), format: .dateTime.weekday(.wide).day().month())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let homeMode {
                        HomeModeMenu(selection: homeMode)
                    } else {
                        Text("Home").font(.largeTitle.weight(.medium)).frame(minHeight: Theme.minTap)
                    }
                }
                Spacer()
                // ponytail: Figma has a bell here; there are no in-app notifications yet, so the streak stays
                if let streak { streakButton(streak) }
            }
            .padding(.horizontal)
            .padding(.top, 12)
            PlanWeekStrip(days: stripDays, today: Date()) { day in
                routines.first { $0.id == day.workoutID }?.name ?? ""
            }
        }
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            VStack(spacing: 0) {
                Color.black.frame(height: 200)
                LinearGradient(colors: [.black, Theme.accent.opacity(0.6)], startPoint: .top, endPoint: .bottom)
            }
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 40, bottomTrailingRadius: 40, style: .continuous))
                // ponytail: reaches up under the status bar, like PlanHero
                .padding(.top, -200)
                .accessibilityHidden(true)
        }
    }

    private func streakButton(_ streak: Int) -> some View {
        NavigationLink { StreakView() } label: {
            HStack(spacing: 4) {
                Image(systemName: "flame.fill").foregroundStyle(Theme.heat)
                Text("\(streak)").font(.callout.weight(.medium)).monospacedDigit()
            }
            .glassPill()
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(streak) week streak")
        .accessibilityHint("Shows your streak and rest weeks")
        .accessibilityIdentifier("streakButton")
    }

    /// The routine week as strip days: dates of this week, the routine as the day's workout.
    private var stripDays: [PlanWeek.Day] {
        let start = WeekCalendar().weekStart(for: Date())
        return week.map { day in
            let date = Calendar.current.date(byAdding: .day, value: day.weekday - 1, to: start) ?? start
            let state: PlanWeek.State = switch day.state {
            case .done: .done
            case .today: .today
            case .upcoming: .upcoming
            case .missed: .missed
            case .rest: .rest
            }
            return PlanWeek.Day(date: date, state: state, workoutID: day.routineID)
        }
    }

    // MARK: Routines

    private var header: some View {
        HStack(alignment: .bottom, spacing: 16) {
            SectionHeader(eyebrow: "Train Your Way", title: Text("Your Routines"))
            Spacer(minLength: 0)
            if !routines.isEmpty {
                Menu {
                    Button { newRoutine() } label: { Label("Build my own", systemImage: "square.and.pencil") }
                    Button { isBrowsing = true } label: { Label("Start from a ready-made one", systemImage: "square.grid.2x2") }
                } label: {
                    HStack(spacing: 4) {
                        Image("IconPlus").accessibilityHidden(true)
                        Text("Add").font(.callout.weight(.semibold))
                    }
                    .foregroundStyle(.white)
                    .glassPill()
                }
                .accessibilityLabel("New routine")
                .accessibilityIdentifier("newRoutineMenu")
            }
        }
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Add your first routine").font(.headline.weight(.medium))
                Text("Save the workout you already do. Next time it starts in one tap.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            VStack(spacing: 8) {
                Button { newRoutine() } label: { Label("Build My Own", systemImage: "square.and.pencil") }
                    .buttonStyle(.primary)
                    .accessibilityIdentifier("buildRoutine")
                Button("Start From a Ready-made One") { isBrowsing = true }
                    .buttonStyle(.secondary)
                    .accessibilityIdentifier("browseReadyMade")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 28)
    }

    /// Tap the card for details, ▶ to start, long-press to edit, duplicate or delete.
    private func row(_ routine: WorkoutTemplate) -> some View {
        HStack(spacing: 16) {
            NavigationLink { TemplateDetailView(template: routine) } label: {
                VStack(alignment: .leading, spacing: 8) {
                    Text(routine.name).font(.callout.weight(.medium)).lineLimit(1)
                    RoutineMeta(template: routine)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { env.workout.requestStart(.template(routine.id)) } label: {
                Image("IconPlayDark")
                    .frame(width: 48, height: 48)
                    .background(.white, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Start \(routine.name)")
        }
        .padding(16)
        .padding(.vertical, 4)
        .glassCard(cornerRadius: 28)
        .contextMenu {
            Button("Edit", systemImage: "pencil") { editing = routine }
            Button("Duplicate", systemImage: "plus.square.on.square") {
                env.templates.duplicate(routine)
                reload()
            }
            Button("Delete", systemImage: "trash", role: .destructive) { toDelete = routine }
        }
        .accessibilityIdentifier(routine.weekdays.contains(Self.today) ? "todayRoutine" : "routine")
    }

    // MARK: Actions

    private func newRoutine() {
        editing = env.templates.create(name: "")
    }

    private func introDismissed() {
        env.settings.hasSeenCustomIntro = true
        env.saveSettings()
        if buildAfterIntro {
            buildAfterIntro = false
            newRoutine()
        }
    }

    private func reload() {
        // A routine without exercises has nothing to start (a new one left before adding any).
        let all = env.templates.userTemplates().filter { !$0.orderedExercises.isEmpty }
        // Today's routine first.
        routines = all.filter { $0.weekdays.contains(Self.today) } + all.filter { !$0.weekdays.contains(Self.today) }
        let current = env.weekProgress()
        let calendar = WeekCalendar()
        var trained = Set<Int>()
        for (index, day) in current.days.enumerated() where current.trainedDays.contains(calendar.localDateString(for: day)) {
            trained.insert(index + 1)
        }
        var assignments: [Int: UUID] = [:]
        for routine in all {
            for weekday in routine.weekdays { assignments[weekday] = routine.id }
        }
        week = RoutineWeek.make(assignments: assignments, trainedWeekdays: trained, today: Self.today)
    }
}

/// One row for days off the routine or the plan: pick exercises, repeat the last workout, or a
/// suggested one (Quick Workout). Opens a short sheet.
struct SomethingDifferentRow: View {
    @Environment(AppEnvironment.self) private var env
    @State private var isSheetPresented = false
    @State private var isPickerPresented = false
    @State private var isQuickPresented = false
    @State private var choice: Choice?
    /// Picked exercises start once the picker has closed, so the workout cover is not
    /// presented on top of a closing sheet.
    @State private var pickedStart: WorkoutStore.StartRequest?
    @State private var lastSessionName: String?

    private enum Choice { case pick, repeatLast, suggest }

    var body: some View {
        Button { isSheetPresented = true } label: {
            HStack(spacing: 16) {
                Image("IconShuffle")
                    .frame(width: 48, height: 48)
                    .background(.white.opacity(0.04), in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Something different today").font(.callout.weight(.medium))
                    Text("Pick exercises, repeat your last one, or get a suggestion")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image("IconChevron").accessibilityHidden(true)
            }
            .padding(16)
            .glassCard(cornerRadius: 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("somethingDifferent")
        .sheet(isPresented: $isSheetPresented, onDismiss: chosen) { sheet }
        .sheet(isPresented: $isPickerPresented, onDismiss: startPicked) {
            ExercisePickerView(title: "Pick exercises") { selected in
                pickedStart = .exercises(selected.map(\.id))
            }
            .environment(env)
        }
        .navigationDestination(isPresented: $isQuickPresented) { QuickWorkoutView() }
        .onAppear { lastSessionName = env.sessions.completedSessions().first?.name }
    }

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Something different today").font(.title2.weight(.medium)).padding(.bottom, 6)
            option("Pick exercises myself", "Choose exercises and start now", icon: "list.bullet", id: "startPickExercises", .pick)
            if let lastSessionName {
                option("Repeat last workout", lastSessionName, icon: "arrow.counterclockwise", id: "repeatLastWorkout", .repeatLast)
            }
            option("Quick Workout", "From your equipment, time and focus", icon: "sparkles", id: "suggestWorkout", .suggest)
            Text("These don't change your routines. You can save any of them as a routine after.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
            Spacer(minLength: 0)
        }
        .padding(20)
        .padding(.top, 12)
        .presentationDetents([.medium])
        .presentationBackground(Color(white: 0.08))
    }

    private func option(_ title: LocalizedStringKey, _ subtitle: String, icon: String, id: String, _ value: Choice) -> some View {
        Button {
            choice = value
            isSheetPresented = false
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Theme.primaryGradient, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.callout)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 0)
                Image("IconChevronCircle").accessibilityHidden(true)
            }
            .padding(14)
            .glassCard(cornerRadius: 24)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    /// Runs the choice once the sheet has closed, so nothing opens on top of a closing sheet.
    private func chosen() {
        switch choice {
        case .pick: isPickerPresented = true
        case .repeatLast: env.workout.requestStart(.repeatLast)
        case .suggest: isQuickPresented = true
        case nil: break
        }
        choice = nil
    }

    private func startPicked() {
        guard let pickedStart else { return }
        self.pickedStart = nil
        env.workout.requestStart(pickedStart)
    }
}

/// Shown once, the first time Custom opens: what Custom is for (Figma "Custom / Intro").
struct CustomIntroSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onBuild: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Custom is for your own routines").font(.largeTitle)
                Text("You decide what to train. Rivalift keeps it ready and logs it.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .padding(.top, 36)
            Spacer(minLength: 24)
            VStack(alignment: .leading, spacing: 28) {
                point("IconIntroRoutines", "Save your routines", "Build the workouts you already do or start from a ready-made one. Give each its days.")
                point("IconIntroPlay", "Start in one tap", "Home shows today's routine. Tap play and log as you go.")
                point("IconIntroShuffle", "Something different today?", "Pick exercises or get a suggestion. Save it as a routine after.")
            }
            .padding(.horizontal, 19)
            Spacer(minLength: 24)
            VStack(spacing: 8) {
                Button("Add My First Routine", action: onBuild)
                    .buttonStyle(.primary)
                    .accessibilityIdentifier("customIntroBuild")
                Button { dismiss() } label: {
                    Text("Got It").font(.callout.weight(.semibold)).frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("customIntroDone")
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .presentationDetents([.large])
        .presentationCornerRadius(40)
        .presentationBackground {
            LinearGradient(colors: [Theme.accent.opacity(0.18), .black], startPoint: .top, endPoint: .center)
                .background(.black)
        }
    }

    private func point(_ icon: String, _ title: LocalizedStringKey, _ text: LocalizedStringKey) -> some View {
        HStack(spacing: 16) {
            Image(icon).frame(width: 38, height: 38).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline.weight(.medium))
                Text(text).font(.callout).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}
