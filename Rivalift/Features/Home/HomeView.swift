import Charts
import SwiftUI

/// PROG-06 / LOG-01 / appendix A.2. My Plan follows Figma "Home - Active workout" (node 1147:1959).
struct HomeView: View {
    @Environment(AppEnvironment.self) private var env
    /// Personal streak with rest weeks (the league streak has none).
    @State private var streak: PersonalStreak?
    /// Weight and e1RM records set this week, newest first, and how many last week.
    @State private var weekRecords: [PersonalRecord] = []
    @State private var lastWeekRecordCount = 0
    @State private var overview: AppEnvironment.TrainingOverview?
    @State private var plan: AppEnvironment.PlanHome?

    /// My Plan needs a plan; without one (onboarding skipped) Home is always Custom.
    private var showsPlan: Bool { plan != nil && env.settings.homeMode == .plan }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                if showsPlan, let plan {
                    PlanHero(plan: plan, homeMode: homeMode)
                } else {
                    CustomHome(homeMode: plan == nil ? nil : homeMode, streak: streak?.current)
                }
                VStack(alignment: .leading, spacing: 32) {
                    if showsPlan, let plan {
                        if let overview, let streak {
                            WeeklySnapshot(overview: overview, streak: streak.current, unit: env.unit)
                        }
                        VStack(alignment: .leading, spacing: 14) {
                            PlanToday(plan: plan)
                            // Figma "Home - Rest" leaves it out on rest days.
                            if plan.week.today.state != .rest { SomethingDifferentRow() }
                        }
                    }
                    // My Plan always shows training and records (empty states included); Custom once there is data.
                    if let overview, showsPlan || overview.totalWorkouts > 0 { TrainingSection(overview: overview, unit: env.unit) }
                    LeagueTeaserCard()
                    if showsPlan || !weekRecords.isEmpty { records }
                }
                .padding(.horizontal)
            }
            .padding(.bottom)
        }
        .safeAreaInset(edge: .bottom) {
            if showsPlan, let plan { PlanStartButton(plan: plan) }
        }
        .screenBackground()
        .navigationTitle("Home")
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: reload)
        .onChange(of: env.dataVersion) { _, _ in reload() }
    }

    private var homeMode: Binding<HomeMode> {
        Binding(
            get: { env.settings.homeMode },
            set: { env.settings.homeMode = $0; env.saveSettings() }
        )
    }

    /// Figma "Your Records": this week's new records vs last week, the latest three, and View All.
    private var records: some View {
        let week = WeekCalendar()
        let range = week.weekStart(for: Date())..<week.weekEnd(for: Date())
        let change = weekRecords.count - lastWeekRecordCount
        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .bottom) {
                SectionHeader(eyebrow: "Personal Achievements", title: Text("Your Records")) {
                    Label(range.formatted(.interval.month(.abbreviated).day().year()), systemImage: "calendar")
                }
                Spacer(minLength: 8)
                NavigationLink { RecordsListView() } label: {
                    HStack(spacing: 2) {
                        Text("View All")
                        Image(systemName: "chevron.right").imageScale(.small)
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(minHeight: Theme.minTap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("viewAllRecords")
            }
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text("\(weekRecords.count)").font(.title.weight(.medium)).monospacedDigit()
                        Text("New PRs").font(.callout).foregroundStyle(.secondary)
                    }
                    if change != 0 {
                        Text("\(change, format: .number.sign(strategy: .always())) vs last week")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(change > 0 ? Theme.success : Theme.error)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background((change > 0 ? Theme.success : Theme.error).opacity(0.1), in: Capsule())
                    }
                }
                .accessibilityElement(children: .combine)
                if weekRecords.isEmpty {
                    Text("No new records this week yet. Beat last time's weight or reps to set one.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 16) {
                        ForEach(Array(weekRecords.prefix(3).enumerated()), id: \.element.id) { index, record in
                            if index > 0 { Rectangle().fill(Theme.border).frame(height: 0.5) }
                            if let exercise = record.exercise {
                                NavigationLink { ExerciseDetailView(exercise: exercise) } label: {
                                    HomeRecordRow(record: record, exercise: exercise, unit: env.unit)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 28)
        }
    }

    private func reload() {
        streak = env.streakOverview().streak
        let calendar = WeekCalendar()
        let start = calendar.weekStart(for: Date())
        let previous = calendar.calendar.date(byAdding: .weekOfYear, value: -1, to: start) ?? start
        func records(from: Date, to: Date) -> [PersonalRecord] {
            env.sessions.completedSessions(from: from, to: to)
                .flatMap { $0.personalRecords ?? [] }
                .filter(HomeRecordRow.shows)
        }
        weekRecords = records(from: start, to: calendar.weekEnd(for: Date())).sorted { $0.achievedAt > $1.achievedAt }
        lastWeekRecordCount = records(from: previous, to: start).count
        overview = env.trainingOverview()
        plan = env.planHome()
    }
}

/// "My Plan ▾" / "Custom ▾": switches what Home shows.
struct HomeModeMenu: View {
    @Binding var selection: HomeMode

    var body: some View {
        Menu {
            // Quick Workout lives in "Something different today" on both modes.
            Picker("Home mode", selection: $selection) {
                Label("My Plan", systemImage: "sparkles").tag(HomeMode.plan)
                Label("Custom", systemImage: "square.and.pencil").tag(HomeMode.custom)
            }
        } label: {
            HStack(spacing: 4) {
                Text(selection == .plan ? "My Plan" : "Custom").font(.largeTitle.weight(.medium))
                Image(systemName: "chevron.down").font(.headline)
            }
            .foregroundStyle(.white)
            .frame(minHeight: Theme.minTap)
        }
        .accessibilityIdentifier("homeModeMenu")
    }
}

/// Home section title: blue eyebrow, title and a row of small facts ("6 exercises", "50 min").
struct SectionHeader<Meta: View>: View {
    var eyebrow: LocalizedStringKey
    var title: Text
    @ViewBuilder var meta: Meta

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(eyebrow).font(.subheadline.weight(.medium)).foregroundStyle(Theme.accent)
            title.font(.title2.weight(.medium)).foregroundStyle(.white)
            HStack(spacing: 12) { meta }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .labelStyle(SmallIconLabelStyle())
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

extension SectionHeader where Meta == EmptyView {
    init(eyebrow: LocalizedStringKey, title: Text) {
        self.init(eyebrow: eyebrow, title: title) { EmptyView() }
    }
}

private struct SmallIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon.imageScale(.small)
            configuration.title
        }
    }
}

/// Streak, and this week's workouts, time and volume with the change from last week.
struct WeeklySnapshot: View {
    let overview: AppEnvironment.TrainingOverview
    let streak: Int
    let unit: WeightUnit

    var body: some View {
        let now = overview.thisWeek, last = overview.lastWeek
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(eyebrow: "Activity Summary", title: Text("Weekly Snapshot"))
            HStack(alignment: .top, spacing: 16) {
                NavigationLink { StreakView() } label: { flame }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(streak) week streak")
                    .accessibilityHint("Shows your streak and rest weeks")
                    .accessibilityIdentifier("streakButton")
                stat(
                    "\(now.sessions)", "Workouts",
                    change: Double(now.sessions - last.sessions), changeText: "\(abs(now.sessions - last.sessions))"
                )
                stat(
                    DurationFormatter.short(now.durationSec), "Duration",
                    change: Double(now.durationSec / 60 - last.durationSec / 60),
                    changeText: DurationFormatter.short(abs(now.durationSec - last.durationSec))
                )
                stat(
                    WeightFormatter.volume(kg: now.volumeKg, unit: unit), "Volume",
                    change: now.volumeKg - last.volumeKg,
                    changeText: WeightFormatter.volume(kg: abs(now.volumeKg - last.volumeKg), unit: unit)
                )
            }
        }
    }

    private var flame: some View {
        VStack(spacing: 0) {
            Image(systemName: "flame.fill")
                .font(.system(size: 42))
                .foregroundStyle(Theme.streakGradient)
                .overlay {
                    Text("\(streak)").font(.headline.weight(.medium)).foregroundStyle(.white).offset(y: 7)
                }
                .frame(width: 56, height: 56)
            Text(streak == 1 ? "Week" : "Weeks")
                .font(.callout.weight(.medium))
                .foregroundStyle(Theme.streakText)
        }
        .frame(minWidth: 64)
        .contentShape(Rectangle())
    }

    private func stat(_ value: String, _ label: LocalizedStringKey, change: Double, changeText: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.title2.weight(.medium)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
            ChangeChip(change: change, text: changeText)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Green ↗ or red ↘ pill with the change from last week.
private struct ChangeChip: View {
    let change: Double
    let text: String

    var body: some View {
        let color = change > 0 ? Theme.success : change < 0 ? Theme.error : Color.secondary
        HStack(spacing: 4) {
            if change != 0 {
                Image(systemName: change > 0 ? "arrow.up.right" : "arrow.down.right").font(.caption2.weight(.bold))
            }
            Text(text).font(.subheadline.weight(.medium)).monospacedDigit().lineLimit(1)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 6)
        .frame(height: 24)
        .background(color.opacity(0.16), in: Capsule())
        .accessibilityLabel(change > 0 ? "up \(text)" : change < 0 ? "down \(text)" : "same as last week")
    }
}

/// "Your Training": this week vs last week, and total lifted per week for 12 weeks.
struct TrainingSection: View {
    let overview: AppEnvironment.TrainingOverview
    let unit: WeightUnit

    var body: some View {
        let now = overview.thisWeek, last = overview.lastWeek
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(eyebrow: "Performance Overview", title: Text("Your Training")) {
                Label("Vs. last week", systemImage: "chart.line.uptrend.xyaxis")
            }
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 24) {
                    HStack(alignment: .top, spacing: 16) {
                        metric("Workouts", "\(now.sessions)", last: "\(last.sessions)")
                        metric("Duration", DurationFormatter.short(now.durationSec), last: DurationFormatter.short(last.durationSec))
                    }
                    metric("Total lifted this week", volume(now.volumeKg), last: volume(last.volumeKg))
                }
                VStack(alignment: .leading, spacing: 12) {
                    VolumeChart(weeks: overview.weeklyVolume, unit: unit)
                    Text("Total lifted over the last 12 weeks").font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 28)
        }
    }

    private func volume(_ kg: Double) -> String { WeightFormatter.volume(kg: kg, unit: unit) }

    private func metric(_ label: LocalizedStringKey, _ value: String, last: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.subheadline)
            Text(value).font(.title2.weight(.medium)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text("Last week: \(last)").font(.subheadline).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Weekly volume bars with the average as a line; this week is the brightest bar.
private struct VolumeChart: View {
    let weeks: [TrainingStats.WeekVolume]
    let unit: WeightUnit

    var body: some View {
        let values = weeks.map { UnitConverter.fromKg($0.volumeKg, to: unit) }
        let peak = max(values.max() ?? 0, 1)
        let average = values.reduce(0, +) / Double(max(values.count, 1))
        Chart {
            ForEach(Array(weeks.enumerated()), id: \.offset) { index, week in
                let value = values[index]
                // ponytail: empty weeks get a stub bar so the 12-week rhythm stays visible
                BarMark(
                    x: .value("Week", week.weekStart, unit: .weekOfYear),
                    y: .value("Total lifted", value > 0 ? value : peak * 0.02),
                    width: .fixed(12)
                )
                .foregroundStyle(
                    value <= 0 ? AnyShapeStyle(Color.white.opacity(0.16))
                        : index == weeks.count - 1 ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.accent.opacity(0.65))
                )
                .clipShape(RoundedRectangle(cornerRadius: 3))
            }
            if average > 0 {
                RuleMark(y: .value("Average", average))
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: 1))
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 5)) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 3])).foregroundStyle(Theme.border)
                AxisValueLabel {
                    if let amount = value.as(Double.self) {
                        Text("\(amount.formatted(.number.notation(.compactName))) \(unit.symbol)")
                    }
                }
                .font(.caption2)
                .foregroundStyle(Color.white.opacity(0.7))
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { _ in
                AxisValueLabel(format: .dateTime.month(.abbreviated)).font(.caption2).foregroundStyle(Color.white.opacity(0.7))
            }
        }
        // No lifting yet: a 0–1k scale instead of ticks at fractions of a kilogram.
        .chartYScale(domain: 0...(values.max() ?? 0 > 0 ? peak * 1.05 : 1000))
        .frame(height: 150)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Total lifted per week, last 12 weeks")
    }
}

/// "Weekly League": the first group's board (rank, top rows, gap to the next place), or an invite.
struct LeagueTeaserCard: View {
    @Environment(AppEnvironment.self) private var env

    var body: some View {
        if let group = env.leagues.groups.first {
            standings(group)
        } else {
            invite
        }
    }

    /// Appendix A.2: group, rank, countdown, the top rows and the gap to the next rank.
    private func standings(_ group: LeagueGroup) -> some View {
        let board = env.leagueBoards(for: group).first
        let rows = board?.rows ?? []
        return VStack(alignment: .leading, spacing: 16) {
            SectionHeader(eyebrow: "Weekly Competition", title: Text("Weekly League")) {
                Label(group.name, systemImage: "person.2.fill")
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    Label(CountdownText.ends(from: context.date, to: env.leagues.closesAt(group)), systemImage: "clock")
                }
            }
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    if let rank = board?.me?.rank {
                        HStack(alignment: .lastTextBaseline, spacing: 4) {
                            Text("#\(rank)").font(.title.weight(.medium))
                            Text("of \(rows.count)").font(.callout).foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    VStack(spacing: 4) {
                        ForEach(Self.topRows(rows)) { row(_: $0) }
                    }
                    if let gap = board?.me?.gapText {
                        Text(gap).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                Button("View League") { env.selectedTab = .leagues }
                    .buttonStyle(.secondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 28)
        }
    }

    private func row(_ row: BoardRow) -> some View {
        HStack(spacing: 12) {
            Text(row.rank.map { NumberFormatter.localizedString(from: NSNumber(value: $0), number: .ordinal) } ?? "–")
                .font(.callout)
                .monospacedDigit()
                .frame(width: 32, alignment: .leading)
            AvatarView(name: row.name, size: 40)
                .overlay(alignment: .bottomTrailing) {
                    if row.rank == 1 {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 8))
                            .foregroundStyle(.black)
                            .frame(width: 16, height: 16)
                            .background(Theme.prBadge, in: Circle())
                            .offset(x: 3, y: 2)
                    }
                }
            Text(row.isMe ? String(localized: "You") : row.name).font(.callout.weight(.medium)).lineLimit(1)
            Spacer(minLength: 8)
            Text(row.valueText).font(.callout).monospacedDigit()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background {
            if row.isMe {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.accent.opacity(0.1))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.accent))
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Top three; if you are lower, the top two and you.
    static func topRows(_ rows: [BoardRow]) -> [BoardRow] {
        let top = Array(rows.prefix(3))
        guard let me = rows.first(where: \.isMe), !top.contains(me) else { return top }
        return Array(rows.prefix(2)) + [me]
    }

    private var invite: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(eyebrow: "Weekly Competition", title: Text("Weekly League"))
            Button { env.selectedTab = .leagues } label: {
                HStack(spacing: 14) {
                    HStack(spacing: -14) {
                        ForEach(1...3, id: \.self) { Image("Avatar\($0)").resizable().frame(width: 38, height: 38) }
                    }
                    .accessibilityHidden(true)
                    Text("Compete with friends on consistency, not just strength.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").foregroundStyle(.secondary).accessibilityHidden(true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(cornerRadius: 28)
            }
            .buttonStyle(.plain)
        }
    }
}

/// "Resume or discard" when starting while a workout is already active (section 14.1).
private struct StartConflictAlert: ViewModifier {
    @Environment(AppEnvironment.self) private var env

    func body(content: Content) -> some View {
        content.alert(
            "A workout is already running",
            isPresented: Binding(get: { env.workout.pendingStart != nil }, set: { if !$0 { env.workout.pendingStart = nil } })
        ) {
            Button("Resume current workout") { env.workout.resumeInsteadOfStarting() }
            Button("Discard and start new", role: .destructive) { env.workout.discardAndStartPending() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Only one workout can be active at a time.")
        }
    }
}

extension View {
    func startConflictAlert() -> some View { modifier(StartConflictAlert()) }
}

/// One record: yellow PR badge, exercise and record type, value and gain over the last best.
struct HomeRecordRow: View {
    let record: PersonalRecord
    let exercise: Exercise
    let unit: WeightUnit

    /// Records Home lists: heaviest weight, estimated 1RM and most reps.
    static func shows(_ record: PersonalRecord) -> Bool {
        record.prType == .weight || record.prType == .e1rm || record.prType == .repsAtWeight
    }

    var body: some View {
        HStack(spacing: 20) {
            Image("IconPRBadge")
                .frame(width: 40, height: 40)
                .background(Theme.prBadge, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name).font(.callout.weight(.medium)).lineLimit(1)
                Text(record.prType.displayName).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(value).font(.subheadline.weight(.medium))
                if let gain { Text(gain).font(.subheadline).foregroundStyle(Theme.success) }
            }
            .monospacedDigit()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var value: String {
        record.prType == .repsAtWeight
            ? String(AttributedString(localized: "^[\(record.reps) rep](inflect: true)").characters)
            : WeightFormatter.string(kg: record.valueKg, unit: unit, includeUnit: true)
    }

    /// "+5 kg", "+3 reps"; nil for a first record.
    private var gain: String? {
        guard let previous = record.previousValue else { return nil }
        if record.prType == .repsAtWeight {
            let delta = record.reps - Int(previous)
            return delta > 0 ? "+" + String(AttributedString(localized: "^[\(delta) rep](inflect: true)").characters) : nil
        }
        guard record.valueKg > previous else { return nil }
        return "+\(WeightFormatter.string(kg: record.valueKg - previous, unit: unit, includeUnit: true))"
    }
}

/// Home's "View All": every record, newest first, by month.
struct RecordsListView: View {
    @Environment(AppEnvironment.self) private var env

    var body: some View {
        let records = env.sessions.completedSessions()
            .flatMap { $0.personalRecords ?? [] }
            .filter(HomeRecordRow.shows)
            .sorted { $0.achievedAt > $1.achievedAt }
        let months = Dictionary(grouping: records) { Calendar.current.dateInterval(of: .month, for: $0.achievedAt)?.start ?? $0.achievedAt }
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if records.isEmpty {
                    Text("No records yet. Beat your best weight or reps on an exercise and it shows up here.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                ForEach(months.keys.sorted(by: >), id: \.self) { month in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(month, format: .dateTime.month(.wide).year()).font(.headline.weight(.medium))
                        VStack(spacing: 16) {
                            ForEach(Array((months[month] ?? []).enumerated()), id: \.element.id) { index, record in
                                if index > 0 { Rectangle().fill(Theme.border).frame(height: 0.5) }
                                if let exercise = record.exercise {
                                    NavigationLink { ExerciseDetailView(exercise: exercise) } label: {
                                        HomeRecordRow(record: record, exercise: exercise, unit: env.unit)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(16)
                        .glassCard(cornerRadius: 28)
                    }
                }
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle("Your Records")
        .navigationBarTitleDisplayMode(.inline)
    }
}
