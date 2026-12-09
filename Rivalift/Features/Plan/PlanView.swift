import SwiftUI

/// "Your Plan" (Figma node 1410:15347): totals, progress, Start, this week's workouts and the
/// plan's settings. Opens as a preview; Edit unlocks training days (which re-pick the program
/// for that many days) and length.
struct PlanView: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.dismiss) private var dismiss
    @State private var plan: AppEnvironment.PlanHome?
    @State private var isChoosingPlan = false
    @State private var isEditing = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                if let plan {
                    VStack(alignment: .leading, spacing: 24) {
                        overview(plan)
                        Rectangle().fill(Theme.border).frame(height: 0.5)
                        progress(plan)
                        PlanStartButton(plan: plan, pinned: false)
                    }
                    thisWeek(plan)
                }
                details
                Button("Change Plan") { isChoosingPlan = true }
                    .buttonStyle(.secondary)
                    .accessibilityIdentifier("changePlanButton")
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom)
        }
        .background(Color.black.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Your Plan")
        .sheet(isPresented: $isChoosingPlan) { ChoosePlanSheet() }
        .onAppear(perform: reload)
        .onChange(of: env.dataVersion) { _, _ in reload() }
    }

    /// ✕, "Your Plan", Edit / Done.
    private var header: some View {
        ZStack {
            Text("Your Plan").font(.callout.weight(.medium))
            HStack {
                CircleIconButton(icon: "IconClose", label: "Close") { dismiss() }
                Spacer()
                Button { withAnimation(.snappy) { isEditing.toggle() } } label: {
                    Text(isEditing ? "Done" : "Edit")
                        .font(.subheadline.weight(isEditing ? .semibold : .medium))
                        .glassPill()
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("editPlanButton")
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
        // Content scrolls under the bar, so it needs its own black.
        .background(Color.black.ignoresSafeArea(edges: .top))
    }

    private func overview(_ plan: AppEnvironment.PlanHome) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(plan.title).font(.largeTitle.weight(.medium))
            HStack(alignment: .top, spacing: 16) {
                stat("Icon_meta_exercises", "Focus", value: Text(env.currentPlan.focus))
                stat("Icon_meta_sets", "Frequency", value: Text("^[\(plan.daysPerWeek) day](inflect: true)")
                    + Text(" /week").font(.callout.weight(.regular)).foregroundStyle(.secondary))
                stat("Icon_meta_duration", "Plan duration", value: Text("\(plan.progress.weeks) weeks"))
            }
        }
    }

    private func stat(_ icon: String, _ label: LocalizedStringKey, value: Text) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            MetaLabel(icon: icon, text: Text(label))
            value.font(.headline.weight(.medium)).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func progress(_ plan: AppEnvironment.PlanHome) -> some View {
        let progress = plan.progress
        return VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Plan progress", trailing: "Week \(progress.week) of \(progress.weeks)")
            VStack(alignment: .leading, spacing: 9) {
                GeometryReader { proxy in
                    Capsule().fill(Color(white: 0x25 / 255))
                        .overlay(alignment: .leading) {
                            Capsule().fill(Theme.accent)
                                .frame(width: max(6, proxy.size.width * Double(progress.done) / Double(max(progress.total, 1))))
                        }
                }
                .frame(height: 6)
                Text("\(progress.done) of ^[\(progress.total) workout](inflect: true) completed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func sectionTitle(_ title: LocalizedStringKey, trailing: LocalizedStringKey) -> some View {
        HStack(alignment: .lastTextBaseline) {
            Text(title).font(.headline.weight(.medium))
            Spacer()
            Text(trailing).font(.subheadline).foregroundStyle(.secondary)
        }
    }

    // MARK: This week

    private func thisWeek(_ plan: AppEnvironment.PlanHome) -> some View {
        let days = plan.week.days.filter { $0.state != .rest }
        return VStack(alignment: .leading, spacing: 16) {
            sectionTitle("This week", trailing: "\(plan.doneThisWeek) of \(days.count) completed")
            VStack(spacing: 8) {
                ForEach(days, id: \.date) { day in
                    if let workout = plan.workout(day.workoutID) {
                        dayCard(day, workout: workout)
                    } else {
                        missedCard(day)
                    }
                }
            }
        }
    }

    /// A training day: the workout, a badge (Completed, Today, or the weekday), and for today a
    /// row that opens it.
    private func dayCard(_ day: PlanWeek.Day, workout: WorkoutTemplate) -> some View {
        let isToday = day.state == .today
        return NavigationLink { TemplateDetailView(template: workout) } label: {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top, spacing: 12) {
                            Text(workout.name).font(.callout.weight(.medium)).lineLimit(1)
                            Spacer(minLength: 0)
                            badge(day)
                        }
                        Text(workout.orderedExercises.compactMap { env.planExercise(for: $0)?.name }.prefix(3).joined(separator: " · "))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    RoutineMeta(template: workout)
                }
                if isToday {
                    Rectangle().fill(Theme.border).frame(height: 0.5)
                    HStack {
                        Text("Ready for your next session").font(.subheadline).foregroundStyle(.secondary)
                        Spacer()
                        Image("IconChevron").accessibilityHidden(true)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 28)
            .overlay {
                if isToday { RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(Theme.accent) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func badge(_ day: PlanWeek.Day) -> some View {
        switch day.state {
        case .done: Badge(text: "Completed", foreground: Theme.success, fill: Theme.success.opacity(0.2))
        case .today: Badge(text: "Today", foreground: .white, fill: Theme.accent)
        case .missed: Badge(text: "Missed", foreground: Theme.error, fill: Theme.error.opacity(0.2))
        default: Badge(text: LocalizedStringKey(day.date.formatted(.dateTime.weekday(.abbreviated))), foreground: .secondary, fill: .white.opacity(0.08))
        }
    }

    /// A missed day has no workout of its own: the plan never skips one, the next simply moves on.
    private func missedCard(_ day: PlanWeek.Day) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    Text(day.date.formatted(.dateTime.weekday(.wide))).font(.callout.weight(.medium))
                    Spacer(minLength: 0)
                    badge(day)
                }
                Text("Your next workout moves to the next training day.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Rectangle().fill(Theme.border).frame(height: 0.5)
            HStack {
                Text("Missed your session?").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                // Training days live in Plan details; Edit makes them changeable.
                Button { withAnimation(.snappy) { isEditing = true } } label: {
                    Text("Reschedule").font(.callout).glassPill()
                }
                .buttonStyle(.plain)
                .accessibilityHint("Lets you change your training days")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 28)
    }

    // MARK: Plan details

    private var details: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Plan details").font(.headline.weight(.medium))
            VStack(spacing: 0) {
                if isEditing {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Training days").font(.callout.weight(.medium))
                        WeekdayPicker(selection: Binding(
                            get: { env.planWeekdays() },
                            set: { env.setTrainingDays($0) }
                        ))
                    }
                    .padding(.vertical, 12)
                    Rectangle().fill(Theme.border).frame(height: 0.5)
                    Stepper(value: Binding(
                        get: { planWeeks },
                        set: { env.settings.streakGoalWeeks = $0; env.saveSettings() }
                    ), in: 4...16, step: 2) {
                        detailRow("Plan length", String(localized: "\(planWeeks) weeks"))
                    }
                } else {
                    let symbols = Calendar(identifier: .iso8601).shortWeekdaySymbols
                    detailRow("Training days", env.planWeekdays().sorted().map { symbols[$0 % 7] }.joined(separator: ", "))
                    Rectangle().fill(Theme.border).frame(height: 0.5)
                    detailRow("Plan length", String(localized: "\(planWeeks) weeks"))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .glassCard(cornerRadius: 28)
        }
    }

    private func detailRow(_ title: LocalizedStringKey, _ value: String) -> some View {
        HStack {
            Text(title).font(.callout.weight(.medium))
            Spacer()
            Text(value).font(.callout).foregroundStyle(.secondary)
        }
        .frame(minHeight: 52)
        .accessibilityElement(children: .combine)
    }

    private var planWeeks: Int { env.settings.streakGoalWeeks > 0 ? env.settings.streakGoalWeeks : 8 }

    private func reload() {
        plan = env.planHome()
    }
}

/// Small rounded label on a card: "Completed", "Missed", "Today".
private struct Badge: View {
    let text: LocalizedStringKey
    let foreground: Color
    let fill: Color

    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(foreground)
            .padding(.horizontal, 8)
            .frame(height: 20)
            .background(fill, in: Capsule())
    }
}

/// Plans to switch to; the new plan starts this week.
private struct ChoosePlanSheet: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let current = env.currentPlan.id
        NavigationStack {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(PlanCatalog.all) { plan in
                        NavigationLink { PlanDetailView(plan: plan) { dismiss() } } label: {
                            PlanCatalogCard(plan: plan, isCurrent: plan.id == current)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .screenBackground()
            .navigationTitle("Change plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }
}
