import SwiftUI

/// Top of My Plan Home (Figma 1186:3828): date and mode menu, this week's days, the plan photo,
/// the plan's goal name and progress, and → to the Plan screen. Runs under the status bar.
struct PlanHero: View {
    let plan: AppEnvironment.PlanHome
    @Binding var homeMode: HomeMode
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(Date(), format: .dateTime.weekday(.wide).day().month())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HomeModeMenu(selection: $homeMode)
            }
            .padding(.horizontal)
            .padding(.top, 12)
            PlanWeekStrip(days: plan.week.days, today: plan.week.today.date) { PlanWeekStrip.shortLabel(plan.workout($0.workoutID)?.name) }
            Spacer(minLength: 150)
            info
        }
        .frame(maxWidth: .infinity, minHeight: 524, alignment: .top)
        .background(alignment: .bottom) { background }
    }

    private var info: some View {
        let progress = plan.progress
        return HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your Active Plan").font(.subheadline.weight(.medium)).foregroundStyle(Theme.accent)
                    Text(plan.title)
                        .font(.system(size: titleSize, weight: .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                HStack(alignment: .top, spacing: 16) {
                    stat("Workouts completed", progress.done, of: progress.total)
                    stat("Current week", progress.week, of: progress.weeks)
                }
            }
            Spacer(minLength: 12)
            NavigationLink { PlanView() } label: {
                Image(systemName: "arrow.right")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.black)
                    .frame(width: 56, height: 56)
                    .background(.white, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open your plan")
            .accessibilityIdentifier("planCard")
        }
        .padding(24)
    }

    private func stat(_ label: LocalizedStringKey, _ value: Int, of total: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.subheadline)
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text("\(value)").font(.title2.weight(.medium))
                Text("/\(total)").font(.callout)
            }
            .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    /// Black fading into blue, the photo, and a progressive blur under the text: none at the top
    /// of the band, 20 pt at the bottom (Figma "Info + button"), so there is no hard edge.
    private var background: some View {
        ZStack(alignment: .bottom) {
            gradient
            // The sharp photo fades out inside the band, so the blur layers' soft bottom edges
            // never show it.
            photo.mask {
                LinearGradient(
                    stops: [.init(color: .black, location: Self.bandTop), .init(color: .clear, location: Self.bandTop + 0.35)],
                    startPoint: .top, endPoint: .bottom
                )
            }
            // ponytail: stepped progressive blur (4 layers, each fading in a bit lower and stronger);
            // a variable-blur shader if the steps ever show
            ForEach(Self.blurRadii.indices, id: \.self) { step in
                ZStack(alignment: .bottom) { gradient; photo }
                    .blur(radius: Self.blurRadii[step])
                    .mask(alignment: .bottom) { blurMask(step: step).frame(height: Self.bandHeight) }
            }
        }
        .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 40, bottomTrailingRadius: 40, style: .continuous))
        // ponytail: reaches up under the status bar (and pull-down bounce); ignoresSafeArea has no effect inside a ScrollView
        .padding(.top, -200)
        .accessibilityHidden(true)
    }

    /// The blurred band under the plan name: a bit taller than Figma's 188 pt so the blur can ramp in.
    private static let bandHeight: CGFloat = 240
    private static let blurRadii: [CGFloat] = [4, 8, 14, 20]
    /// Where the band starts, as a fraction of the 423 pt photo.
    private static let bandTop = (423 - bandHeight) / 423

    /// Layer `step` fades in over its share of the band and stays on below it.
    private func blurMask(step: Int) -> some View {
        let share = 1 / Double(Self.blurRadii.count)
        return LinearGradient(
            stops: [.init(color: .clear, location: Double(step) * share), .init(color: .black, location: Double(step + 1) * share)],
            startPoint: .top, endPoint: .bottom
        )
    }

    private var gradient: some View {
        LinearGradient(colors: [.black, Theme.accent.opacity(0.6)], startPoint: .top, endPoint: .bottom)
    }

    private var photo: some View {
        Image("PlanHero").resizable().scaledToFit().frame(height: 423)
    }
}

/// Monday to Sunday: done days get a blue check, workout days a dot, today a frosted pill.
/// Custom mode passes its routine week; `label` names a day's workout for VoiceOver.
struct PlanWeekStrip: View {
    let days: [PlanWeek.Day]
    let today: Date
    var label: (PlanWeek.Day) -> String = { _ in "" }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                column(day).frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal)
    }

    private func column(_ day: PlanWeek.Day) -> some View {
        let isToday = Calendar.current.isDate(day.date, inSameDayAs: today)
        return VStack(spacing: 6) {
            Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                .font(.subheadline)
                .foregroundStyle(isToday ? .primary : .secondary)
            marker(day, isToday: isToday)
            Circle()
                .fill(Theme.accent)
                .frame(width: 4, height: 4)
                .opacity(day.state == .rest ? 0 : day.state == .missed ? 0.35 : 1)
        }
        .padding(.vertical, 8)
        .frame(width: 48)
        .background {
            if isToday {
                Capsule().fill(.white.opacity(0.08)).overlay(Capsule().strokeBorder(Theme.border))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText(day, label: label(day)))
    }

    @ViewBuilder
    private func marker(_ day: PlanWeek.Day, isToday: Bool) -> some View {
        if day.state == .done {
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Theme.primaryGradient, in: Circle())
                .overlay(Circle().strokeBorder(Theme.accent, style: StrokeStyle(lineWidth: 1, dash: [2, 2])))
        } else {
            Text(day.date.formatted(.dateTime.day()))
                .font(.subheadline.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(isToday ? .primary : .secondary)
                .frame(width: 28, height: 28)
                .background {
                    if !isToday {
                        Circle().fill(.white.opacity(0.08)).overlay(Circle().strokeBorder(Theme.border))
                    }
                }
        }
    }

    private func accessibilityText(_ day: PlanWeek.Day, label: String) -> String {
        let weekday = day.date.formatted(.dateTime.weekday(.wide))
        return switch day.state {
        case .done: String(localized: "\(weekday), \(label), done")
        case .today: String(localized: "Today, \(label)")
        case .upcoming: String(localized: "\(weekday), \(label)")
        case .missed: String(localized: "\(weekday), missed")
        case .rest: String(localized: "\(weekday), rest day")
        }
    }

    /// "Upper A" → "Upper", "Full Body A" → "A", "Push" → "Push": short name for a day.
    // ponytail: name-based; give templates a short label field if names stop following this
    static func shortLabel(_ name: String?) -> String {
        guard let name else { return "" }
        var words = name.split(separator: " ")
        guard words.count > 1, let last = words.last, last.count == 1 else { return name }
        words.removeLast()
        let rest = words.joined(separator: " ")
        return rest.count > 6 ? String(last) : rest
    }
}

/// "Today's Workout": the plan workout with swap buttons, or a rest/done card with what comes next.
struct PlanToday: View {
    @Environment(AppEnvironment.self) private var env
    let plan: AppEnvironment.PlanHome
    @State private var swapping: TemplateExercise?
    @State private var showsAllExercises = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            switch plan.week.today.state {
            case .today:
                if let workout = plan.workout(plan.week.today.workoutID) { todayWorkout(workout) }
            case .done:
                SectionHeader(eyebrow: "Today's Workout", title: Text("Done for today"))
                status(icon: "checkmark.circle.fill", text: "Nice work. Rest up for the next one.")
                nextUp
            default:
                restCard
            }
        }
        .sheet(item: $swapping) { SwapSheet(item: $0) }
    }

    @ViewBuilder
    private func todayWorkout(_ workout: WorkoutTemplate) -> some View {
        let items = workout.orderedExercises
        SectionHeader(eyebrow: "Today's Workout", title: Text(workout.name)) {
            Label("\(items.count) exercises", systemImage: "list.bullet")
            Label("\(workout.estimatedDurationMin) min", systemImage: "timer")
        }
        VStack(spacing: 12) {
            ForEach(Array((showsAllExercises ? items : Array(items.prefix(3))).enumerated()), id: \.element.id) { index, item in
                if index > 0 { Rectangle().fill(Theme.border).frame(height: 0.5) }
                if let exercise = env.planExercise(for: item) {
                    exerciseRow(item, exercise: exercise)
                }
            }
            if items.count > 3 {
                Button {
                    withAnimation { showsAllExercises.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Text(showsAllExercises ? "Show Fewer" : "View All Exercises")
                        Image(systemName: showsAllExercises ? "chevron.up" : "chevron.down").imageScale(.small)
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: Theme.minTap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .glassCard(cornerRadius: 28)
    }

    private func exerciseRow(_ item: TemplateExercise, exercise: Exercise) -> some View {
        HStack(spacing: 8) {
            NavigationLink { ExerciseDetailView(exercise: exercise) } label: {
                HStack(spacing: 16) {
                    ExercisePhoto(exercise: exercise, width: 56, height: 42)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(exercise.name).font(.callout.weight(.medium)).lineLimit(1)
                        Text(env.prescription(for: item)).font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            Button { swapping = item } label: {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.subheadline)
                    .frame(width: 40, height: 40)
                    .background(Theme.glassFill, in: Circle())
                    .overlay(Circle().strokeBorder(Theme.border))
                    .frame(width: Theme.minTap, height: Theme.minTap)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Swap \(exercise.name)")
            .accessibilityIdentifier("swapExercise")
        }
    }

    private func status(icon: String, text: LocalizedStringKey) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Theme.accent)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Theme.accent.opacity(0.14)))
                .accessibilityHidden(true)
            Text(text).font(.subheadline).foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .padding(16)
        .glassCard(cornerRadius: 28)
        .accessibilityElement(children: .combine)
    }

    /// Figma "Home - Rest" (node 1485:27079): recovery, a light activity, and the next workout.
    private var restCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 16) {
                Image("IconRestMoon")
                    .frame(width: 48, height: 48)
                    .background(Theme.accent.opacity(0.1), in: Circle())
                    .overlay(Circle().strokeBorder(Theme.accent.opacity(0.3)))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recovery Time").font(.subheadline).foregroundStyle(Theme.accent)
                    Text("Rest day").font(.title2.weight(.medium))
                    Text("Take a break and let your body recover.").font(.callout).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
            }
            HStack(alignment: .top, spacing: 8) {
                restTile(icon: "IconRestWalk", label: "Active recovery", title: "Light walking", detail: Text("15–20 min"))
                if let next = nextWorkout {
                    NavigationLink { TemplateDetailView(template: next.workout) } label: {
                        restTile(icon: "IconRestDumbbell", label: next.label, title: LocalizedStringKey(next.workout.name),
                                 detail: Text("\(next.workout.estimatedDurationMin) min · ^[\(next.workout.orderedExercises.count) exercise](inflect: true)"),
                                 showsChevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("nextWorkoutTile")
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 28)
    }

    private func restTile(icon: String, label: LocalizedStringKey, title: LocalizedStringKey, detail: Text, showsChevron: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Image(icon).accessibilityHidden(true)
                Spacer(minLength: 0)
                if showsChevron { Image("IconRestChevron").accessibilityHidden(true) }
            }
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.subheadline).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
                Text(title).font(.callout.weight(.medium)).lineLimit(2)
                detail.font(.subheadline).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(white: 0x25 / 255), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// The next plan workout and how to name its day: "Tomorrow's workout", "Thursday's workout", "Next workout".
    private var nextWorkout: (workout: WorkoutTemplate, label: LocalizedStringKey)? {
        let day = plan.week.nextDay
        guard let workout = plan.workout(day?.workoutID ?? plan.week.nextWorkoutID) else { return nil }
        guard let day else { return (workout, "Next workout") }
        if Calendar.current.isDateInTomorrow(day.date) { return (workout, "Tomorrow's workout") }
        return (workout, "\(day.date.formatted(.dateTime.weekday(.wide)))'s workout")
    }

    @ViewBuilder
    private var nextUp: some View {
        let day = plan.week.nextDay
        if let workout = plan.workout(day?.workoutID ?? plan.week.nextWorkoutID) {
            VStack(alignment: .leading, spacing: 8) {
                Group {
                    if let day {
                        Text("NEXT UP · \(day.date.formatted(.dateTime.weekday(.wide)).uppercased())")
                    } else {
                        Text("NEXT UP")
                    }
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                NavigationLink { TemplateDetailView(template: workout) } label: {
                    HStack(spacing: 12) {
                        ExercisePhoto(exercise: workout.orderedExercises.first?.exercise, width: 56, height: 42)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(workout.name).font(.callout)
                            Text(workout.orderedExercises.prefix(3).compactMap(\.exercise?.name).joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image("IconChevronCircle").accessibilityHidden(true)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                    .glassCard(cornerRadius: 28)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Pinned at the bottom of Home: start today's plan workout, or train anyway on a rest day.
struct PlanStartButton: View {
    @Environment(AppEnvironment.self) private var env
    let plan: AppEnvironment.PlanHome
    /// Pinned at the bottom of Home with a fade; false inside a page (the Plan screen).
    var pinned = true
    /// The next plan workout, waiting for "Start anyway" on a rest or done day.
    @State private var confirming: WorkoutTemplate?

    var body: some View {
        Group {
            if env.workout.session != nil {
                // The mini workout bar (RootView) already resumes it; a second button stacked on it.
                EmptyView()
            } else if plan.week.today.state == .today, let workout = plan.workout(plan.week.today.workoutID) {
                Button { env.workout.requestStart(.template(workout.id, swaps: env.todaySwaps())) } label: {
                    HStack(spacing: 6) {
                        Image("IconPlay").accessibilityHidden(true)
                        Text("Start Today's Workout")
                    }
                }
                .buttonStyle(.primary)
                .accessibilityIdentifier("startPlanWorkout")
            } else if let workout = plan.workout(plan.week.nextWorkoutID) {
                // Rest or done day: still one tap away, with a check first (alert below).
                Button { confirming = workout } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus").font(.callout.weight(.semibold)).accessibilityHidden(true)
                        Text("Start a Workout")
                    }
                }
                .buttonStyle(.primary)
                .accessibilityIdentifier("startPlanWorkout")
            }
        }
        .alert(
            plan.week.today.state == .done ? "Train again today?" : "Train on a rest day?",
            isPresented: Binding(get: { confirming != nil }, set: { if !$0 { confirming = nil } }),
            presenting: confirming
        ) { workout in
            Button("Start anyway") { env.workout.requestStart(.template(workout.id, swaps: env.todaySwaps())) }
                .accessibilityIdentifier("confirmTrainAnyway")
            Button("Cancel", role: .cancel) {}
        } message: { workout in
            if plan.week.today.state == .done {
                Text("You already did today's workout. This starts \(workout.name), the next one in your plan.")
            } else {
                Text("Rest is when your muscles recover and grow. This starts \(workout.name), the next one in your plan.")
            }
        }
        .padding(.horizontal, pinned ? 16 : 0)
        .padding(.top, pinned ? 28 : 0)
        .padding(.bottom, pinned ? 8 : 0)
        .background(pinned ? Theme.bottomFade : nil)
    }
}
