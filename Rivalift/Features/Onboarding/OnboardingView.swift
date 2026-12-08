import SwiftUI

/// AUTH-04 / AUTH-05 / appendix A.1, Figma "Onboarding" (node 1348:4439): welcome, introduction,
/// then questions (name, goal, level, equipment, unit, weekly target and days, streak goal), then
/// the plan is built and recommended. Each answer is saved at once, so closing the app
/// mid-onboarding keeps it. No height, weight or birth date (A.1).
struct OnboardingView: View {
    @Environment(AppEnvironment.self) private var env
    /// Question steps that have an answer this time through: their Continue is enabled.
    @State private var answered: Set<Int> = []

    private enum Step: Int {
        case welcome, intro, name, goal, level, equipment, unit, schedule, streak, plan
    }

    private var step: Step { Step(rawValue: env.settings.onboardingStep) ?? .plan }

    var body: some View {
        Group {
            switch step {
            case .welcome: WelcomeStep { go(.intro) }
            case .intro: IntroStep { go(.name) }
            case .name: NameStep(progress: progress, back: back) { go(.goal) }
            case .goal: goalStep
            case .level: levelStep
            case .equipment: equipmentStep
            case .unit: unitStep
            case .schedule: ScheduleStep(progress: progress, back: back) { go(.streak) }
            case .streak: StreakStep(progress: progress, back: back) { go(.plan) }
            case .plan: PlanStep { finish(startWorkout: $0) }
            }
        }
        .animation(.snappy, value: step)
    }

    /// Questions from name to streak fill the bar.
    private var progress: Double {
        Double(step.rawValue - Step.name.rawValue + 1) / Double(Step.streak.rawValue - Step.name.rawValue + 1)
    }

    private var goalStep: some View {
        QuestionPage(title: "What's your main goal?", subtitle: "We'll use it to suggest a program for you.",
                     progress: progress, back: back, canContinue: answered.contains(step.rawValue), next: { go(.level) }) {
            VStack(spacing: 10) {
                ForEach(TrainingGoal.allCases) { goal in
                    GoalCard(goal: goal, isSelected: answered.contains(step.rawValue) && env.settings.goal == goal) {
                        env.settings.goal = goal
                        env.saveSettings()
                        answered.insert(step.rawValue)
                    }
                    .accessibilityIdentifier("goal-\(goal.rawValue)")
                }
            }
        }
    }

    private var levelStep: some View {
        QuestionPage(title: "How experienced are you with lifting?", subtitle: "Get workouts that match your experience.",
                     progress: progress, back: back, next: { go(.equipment) }) {
            VStack(spacing: 8) {
                ForEach(ExperienceLevel.allCases) { level in
                    BigChoice(title: level.title, subtitle: level.detail, isSelected: env.settings.experience == level) {
                        env.settings.experience = level
                        env.saveSettings()
                    }
                    .accessibilityIdentifier("level-\(level.rawValue)")
                }
            }
        }
    }

    private var equipmentStep: some View {
        QuestionPage(title: "Where do you train?", subtitle: "We'll build your plan around the equipment you have.",
                     progress: progress, back: back, canContinue: answered.contains(step.rawValue), next: { go(.unit) }) {
            EquipmentChoices(preselect: answered.contains(step.rawValue)) { answered.insert(Step.equipment.rawValue) }
        }
    }

    private var unitStep: some View {
        QuestionPage(title: "Which unit do you lift in?", subtitle: "You can change this anytime in Settings.",
                     progress: progress, back: back, secondary: ("Skip", { go(.schedule) }), next: { go(.schedule) }) {
            VStack(spacing: 8) {
                ForEach(WeightUnit.allCases) { unit in
                    BigChoice(title: unit == .kg ? String(localized: "Kilograms (kg)") : String(localized: "Pounds (lb)"),
                              large: false, isSelected: env.settings.unit == unit) {
                        env.settings.unit = unit
                        env.saveSettings()
                    }
                    .accessibilityIdentifier("unit-\(unit.rawValue)")
                }
            }
        }
    }

    private func go(_ next: Step) {
        env.settings.onboardingStep = next.rawValue
        env.saveSettings()
    }

    private func back() {
        go(Step(rawValue: step.rawValue - 1) ?? .welcome)
    }

    private func finish(startWorkout: Bool) {
        env.settings.onboardingDone = true
        env.saveSettings()
        if startWorkout, let plan = env.planHome(), let next = plan.week.nextWorkoutID {
            env.workout.requestStart(.template(next, swaps: env.todaySwaps()))
        }
    }
}

// MARK: - Shared pieces

/// Black fading to blue at the bottom (Figma onboarding background).
private struct OnboardingBackground: View {
    /// The background's bottom colour: #00B8FF at 40% over black.
    static let bottom = Color(red: 0, green: 0.4 * 184 / 255, blue: 0.4)

    var body: some View {
        LinearGradient(colors: [.black, Self.bottom], startPoint: .top, endPoint: .bottom)
            .background(.black)
            .ignoresSafeArea()
    }
}

/// ‹ and a thin progress bar.
private struct OnboardingHeader: View {
    let progress: Double
    let back: () -> Void

    var body: some View {
        ZStack {
            Capsule().fill(.white.opacity(0.1))
                .frame(width: 233, height: 3)
                .overlay(alignment: .leading) {
                    Capsule().fill(.white).frame(width: 233 * min(max(progress, 0), 1), height: 3)
                }
                .accessibilityElement()
                .accessibilityLabel("Progress")
                .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
            HStack {
                Button(action: back) {
                    Image("IconOnbBack").frame(width: Theme.minTap, height: Theme.minTap).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
                Spacer()
            }
        }
        .padding(.leading, 6)
        .padding(.trailing, 16)
        .frame(height: Theme.minTap)
    }
}

/// Title, subtitle and content of a question, with Continue (and an optional text button) pinned.
private struct QuestionPage<Content: View>: View {
    let title: LocalizedStringKey
    var subtitle: LocalizedStringKey?
    let progress: Double
    let back: () -> Void
    var canContinue = true
    var continueTitle: LocalizedStringKey = "Continue"
    var secondary: (LocalizedStringKey, () -> Void)?
    let next: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(progress: progress, back: back)
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(title).font(.largeTitle)
                        if let subtitle { Text(subtitle).font(.callout).foregroundStyle(.secondary) }
                    }
                    content
                }
                .padding(.horizontal)
                .padding(.top, 24)
                .padding(.bottom)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom) {
            BottomButtons(title: continueTitle, isEnabled: canContinue, secondary: secondary, action: next)
        }
        .background { OnboardingBackground() }
    }
}

/// White primary button and an optional plain text button under it.
private struct BottomButtons: View {
    let title: LocalizedStringKey
    var isEnabled = true
    var secondary: (LocalizedStringKey, () -> Void)?
    var identifier = "stepContinue"
    /// What the content scrolling under the buttons fades into: the page's bottom colour.
    var fadeTo: Color = OnboardingBackground.bottom
    let action: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Button(title, action: action)
                .buttonStyle(.primary)
                .disabled(!isEnabled)
                .accessibilityIdentifier(identifier)
            if let secondary {
                Button(action: secondary.1) {
                    Text(secondary.0).font(.callout.weight(.semibold)).frame(maxWidth: .infinity, minHeight: 52)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
        .padding(.top, 32)
        .padding(.bottom, 8)
        .background {
            LinearGradient(stops: [.init(color: fadeTo.opacity(0), location: 0), .init(color: fadeTo, location: 0.4)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

/// Blue check in a ringed circle, on a picked card.
private struct CheckBadge: View {
    var body: some View {
        Image("IconOnbCheck")
            .frame(width: 24, height: 24)
            .background(Circle().fill(Theme.primaryGradient))
            .padding(4)
            .background(Circle().fill(Color(red: 0, green: 184 / 255, blue: 1).opacity(0.34)))
            .accessibilityHidden(true)
    }
}

/// Option card: black with a blue outline and check when picked, glass when not.
struct BigChoice: View {
    var title: String
    var subtitle: String?
    /// Large title (goal, level); smaller for one-line options (unit, equipment).
    var large = true
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(large ? .title2.weight(.medium) : .headline.weight(.medium)).foregroundStyle(.white)
                    if let subtitle {
                        Text(subtitle).font(.callout).foregroundStyle(.secondary).lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
                if isSelected { CheckBadge() }
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .onboardingCard(isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private extension View {
    func onboardingCard(isSelected: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        return background(isSelected ? AnyShapeStyle(Color.black) : AnyShapeStyle(Color.white.opacity(0.1)), in: shape)
            .overlay(shape.strokeBorder(isSelected ? Theme.accent : Theme.border, lineWidth: isSelected ? 2 : 1))
            .clipShape(shape)
    }
}

// MARK: - Welcome and introduction

/// Figma "Onboarding 1 – Welcome": photo, "Rivalift.", the promise, Get Started.
private struct WelcomeStep: View {
    var next: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Rivalift.").font(.title.weight(.medium)).frame(maxWidth: .infinity).padding(.top, 26)
            Spacer()
            Text("Lift Together,\nGet Stronger").font(.largeTitle.weight(.medium))
            Text("Track your lifts, build strength, and compete with friends every week.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .safeAreaInset(edge: .bottom) {
            BottomButtons(title: "Get Started", identifier: "onboardingGetStarted", fadeTo: .black, action: next)
        }
        .background {
            GeometryReader { proxy in
                Image("OnboardingWelcome")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height * 0.85, alignment: .top)
                    .clipped()
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            .overlay {
                LinearGradient(stops: [.init(color: .clear, location: 0.2), .init(color: .black, location: 0.7)], startPoint: .top, endPoint: .bottom)
            }
            .background(.black)
            .ignoresSafeArea()
            .accessibilityHidden(true)
        }
    }
}

/// Figma "Onboarding 2 – Introduction": what Rivalift does, in three lines.
private struct IntroStep: View {
    var next: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Text("Welcome to Rivalift.").font(.largeTitle.weight(.medium)).multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 28) {
                point("IconOnbClock", "Log sets in seconds", "Previous weights and rest timer built in.")
                point("IconOnbMuscle", "See yourself get stronger", "Records and your estimated one-rep max (1RM) tracked automatically.")
                point("IconOnbTrophy", "Compete every week", "Leagues reward showing up, not just lifting heavy.")
            }
            Spacer()
        }
        .padding(.horizontal, 36)
        .safeAreaInset(edge: .bottom) {
            BottomButtons(title: "Continue", identifier: "introContinue", action: next)
        }
        .background { OnboardingBackground() }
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

// MARK: - Questions

private struct NameStep: View {
    @Environment(AppEnvironment.self) private var env
    let progress: Double
    let back: () -> Void
    var next: () -> Void

    @State private var name = ""
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        QuestionPage(title: "What should we call you?", subtitle: "Friends will see this name in your leagues.",
                     progress: progress, back: back, canContinue: !trimmed.isEmpty, next: save) {
            TextField("Enter your name", text: $name)
                .font(.callout)
                .textContentType(.givenName)
                .submitLabel(.continue)
                .focused($focused)
                .onSubmit(save)
                .padding(.horizontal, 20)
                .frame(height: 52)
                .background(.white.opacity(0.1), in: Capsule())
                .overlay(Capsule().strokeBorder(Theme.border))
                .accessibilityIdentifier("nameField")
        }
        .onAppear {
            name = env.settings.displayName
            focused = true
        }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        env.settings.displayName = String(trimmed.prefix(30))
        env.saveSettings()
        next()
    }
}

/// Figma "Goal" card: name and line on the left, a photo fading in on the right.
private struct GoalCard: View {
    let goal: TrainingGoal
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .leading) {
                // The photos are cropped to the card's 226 × 132 window, so nothing overflows the card.
                Image("OnboardingGoal_\(goal.rawValue)")
                    .resizable()
                    .frame(width: 226, height: 132)
                    .saturation(isSelected ? 1 : 0)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .mask {
                        LinearGradient(stops: [.init(color: .clear, location: 0.4), .init(color: .black, location: 0.8)], startPoint: .leading, endPoint: .trailing)
                    }
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(goal.title).font(.title2.weight(.medium)).foregroundStyle(.white)
                    Text(goal.detail).font(.callout).foregroundStyle(.secondary).lineLimit(3)
                }
                .frame(width: 178, alignment: .leading)
                .padding(.leading, 18)
            }
            .frame(height: 132)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .topTrailing) {
                if isSelected { CheckBadge().padding(14) }
            }
            .onboardingCard(isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(goal.title), \(goal.detail)"))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

private struct ScheduleStep: View {
    @Environment(AppEnvironment.self) private var env
    let progress: Double
    let back: () -> Void
    var next: () -> Void

    var body: some View {
        QuestionPage(title: "How often do you want to train?", subtitle: "Your weekly target is used for streaks and league bonus points.",
                     progress: progress, back: back, canContinue: daysFit, next: next) {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Sessions per week").font(.headline.weight(.medium))
                    HStack(spacing: 8) {
                        ForEach([2, 3, 4, 5], id: \.self) { target in
                            CircleChoice(label: target == 5 ? "5+" : "\(target)", isOn: env.settings.weeklyTarget == target) {
                                env.settings.weeklyTarget = target
                                env.saveSettings()
                            }
                            .accessibilityIdentifier("target-\(target)")
                            .accessibilityLabel(target == 5 ? "5 or more sessions per week" : "\(target) sessions per week")
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Which days work best?").font(.headline.weight(.medium))
                        Text("Optional. Pick your preferred workout days.").font(.callout).foregroundStyle(.secondary)
                    }
                    RoutineDaysPicker(selection: Binding(
                        get: { env.settings.trainingWeekdays },
                        set: { env.settings.trainingWeekdays = $0; env.saveSettings() }
                    ))
                    if !daysFit {
                        Text("Pick ^[\(env.settings.weeklyTarget) day](inflect: true), or none and we'll spread them out. You picked \(env.settings.trainingWeekdays.count).")
                            .font(.subheadline)
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
        }
    }

    /// The plan has one workout per training day, so picked days must match the sessions a week.
    private var daysFit: Bool {
        env.settings.trainingWeekdays.isEmpty || env.settings.trainingWeekdays.count == env.settings.weeklyTarget
    }
}

/// 44 pt circle: blue with a ring when on, glass when off.
private struct CircleChoice: View {
    let label: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.callout)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background {
                    if isOn {
                        Circle().fill(Theme.accent.opacity(0.28)).overlay(Circle().fill(Theme.primaryGradient).padding(4))
                    } else {
                        Circle().fill(Theme.glassFill).overlay(Circle().strokeBorder(Theme.border))
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Figma "Onboarding 8 – Streak Goal".
private struct StreakStep: View {
    @Environment(AppEnvironment.self) private var env
    let progress: Double
    let back: () -> Void
    var next: () -> Void

    @State private var weeks = 4
    private let options: [(weeks: Int, label: String)] = [
        (2, String(localized: "Good start")), (4, String(localized: "Strong")),
        (8, String(localized: "Committed")), (12, String(localized: "Unstoppable")),
    ]

    var body: some View {
        QuestionPage(title: "Set your streak goal",
                     subtitle: "Hit \(env.settings.weeklyTarget) sessions a week, week after week. Streaks make the habit stick.",
                     progress: progress, back: back, continueTitle: "Commit to My Goal",
                     secondary: ("Maybe Later", next), next: commit) {
            VStack(spacing: 32) {
                VStack(spacing: 8) {
                    Image("IconOnbFlame").resizable().frame(width: 80, height: 80).accessibilityHidden(true)
                    Text("^[\(weeks) week](inflect: true)").font(.title2.weight(.medium))
                    Text("Your streak target").font(.callout).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
                VStack(spacing: 8) {
                    ForEach(options, id: \.weeks) { option in
                        BigChoice(title: String(AttributedString(localized: "^[\(option.weeks) week](inflect: true)").characters),
                                  subtitle: option.label, large: false, isSelected: weeks == option.weeks) {
                            weeks = option.weeks
                        }
                    }
                }
            }
        }
        .onAppear {
            if env.settings.streakGoalWeeks > 0 { weeks = env.settings.streakGoalWeeks }
        }
    }

    private func commit() {
        env.settings.streakGoalWeeks = weeks
        env.saveSettings()
        next()
    }
}

// MARK: - Plan

/// "Creating your training plan…", then Figma "Onboarding 10 – Plan Ready".
private struct PlanStep: View {
    @Environment(AppEnvironment.self) private var env
    /// true: start the first workout now; false: just go Home.
    var done: (Bool) -> Void

    @State private var program: TemplateRepository.Program?
    @State private var isReady = false

    var body: some View {
        Group {
            if let program, isReady {
                ready(program)
            } else {
                generating
            }
        }
        .animation(.snappy, value: isReady)
        .task {
            let s = env.settings
            let name = PlanRecommender.program(goal: s.goal, level: s.experience, weeklyTarget: s.weeklyTarget)
            program = env.templates.programs().first { $0.name == name }
            s.planProgram = name
            s.planID = PlanCatalog.plan(for: s.goal).id
            s.planStartedAt = Date()
            env.saveSettings()
            try? await Task.sleep(for: .milliseconds(1800))
            isReady = true
        }
    }

    private var generating: some View {
        VStack(spacing: 32) {
            Spinner()
            VStack(spacing: 8) {
                Text("Creating your training plan…").font(.title2.weight(.medium))
                Text("Personalizing your program based on your preferences.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { OnboardingBackground() }
    }

    private func ready(_ program: TemplateRepository.Program) -> some View {
        let plan = PlanCatalog.plan(for: env.settings.goal)
        return ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                hero(plan)
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .lastTextBaseline) {
                        Text("Your Weekly Workouts").font(.headline.weight(.medium))
                        Spacer()
                        Text("^[\(env.settings.weeklyTarget) session](inflect: true)").font(.callout).foregroundStyle(.secondary)
                    }
                    VStack(spacing: 12) {
                        ForEach(Array(week(program).enumerated()), id: \.offset) { index, session in
                            if index > 0 { Rectangle().fill(Theme.border).frame(height: 0.5) }
                            workoutRow(day: session.weekday, session.workout)
                        }
                    }
                    .padding(16)
                    .glassCard(cornerRadius: 28)
                    HStack(alignment: .top, spacing: 4) {
                        Image("IconOnbInfo").accessibilityHidden(true)
                        Text("Your plan is saved. You can switch or customize your workouts anytime.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.bottom)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom) {
            BottomButtons(title: "Start Workout", identifier: "onboardingStartWorkout", fadeTo: .black) { done(true) }
        }
        .background(Color.black.ignoresSafeArea())
    }

    /// "Recommended for you", the photo, and the plan with → to Home. Figma's 588 pt card from the
    /// top of the screen: photo 452 × 677 at (−59, 112), rounded 40 pt at the bottom.
    private func hero(_ plan: TrainingPlan) -> some View {
        Color.clear
            .frame(height: 588)
            .frame(maxWidth: .infinity)
            .background { heroBackground }
            .overlay(alignment: .top) {
                VStack(spacing: 6) {
                    Text("Recommended for you").font(.title.weight(.medium))
                    Text("A personalized training plan built around your goals, experience, and schedule.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 56)
                .padding(.top, 80)
            }
            .overlay(alignment: .bottom) {
                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(plan.title).font(.title2.weight(.medium))
                            Text(plan.summary).font(.callout)
                        }
                        HStack(spacing: 12) {
                            Label { Text("\(env.settings.weeklyTarget) days/week") } icon: { Image("IconOnbCalendar") }
                            Label { Text(plan.focus) } icon: { Image("IconOnbTarget") }
                        }
                        .font(.subheadline)
                        .labelStyle(TightLabelStyle())
                    }
                    Spacer(minLength: 0)
                    Button { done(false) } label: {
                        Image("IconArrowDark")
                            .frame(width: 56, height: 56)
                            .background(.white, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Go to Home")
                    .accessibilityIdentifier("onboardingFinish")
                }
                .padding(24)
            }
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 40, bottomTrailingRadius: 40, style: .continuous))
    }

    /// Black fading to blue, the photo, and the 152 pt text band blurring the photo behind it.
    private var heroBackground: some View {
        ZStack {
            heroLayer
            heroLayer
                .blur(radius: 20)
                .mask(alignment: .bottom) {
                    LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.45)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 152)
                }
        }
        .accessibilityHidden(true)
    }

    /// Gradient and photo at Figma's place, scaled with the screen width. The photo sits in an
    /// overlay so its size never widens the card (which would push the rounded corners off screen).
    private var heroLayer: some View {
        LinearGradient(colors: [.black, Color(red: 0, green: 184 / 255, blue: 1).opacity(0.6)], startPoint: .top, endPoint: .bottom)
            .background(.black)
            .overlay(alignment: .topLeading) {
                GeometryReader { proxy in
                    let scale = proxy.size.width / 393
                    Image("OnboardingPlanReady")
                        .resizable()
                        .frame(width: 452 * scale, height: 677 * scale)
                        .offset(x: -59 * scale, y: 112)
                }
            }
            .clipped()
    }

    /// A week of the plan: each training day and the workout the rotation puts on it.
    private func week(_ program: TemplateRepository.Program) -> [(weekday: Int, workout: WorkoutTemplate)] {
        guard !program.templates.isEmpty else { return [] }
        return env.planWeekdays().sorted().enumerated().map { index, weekday in
            (weekday, program.templates[index % program.templates.count])
        }
    }

    /// The day, the workout, and its exercises as the user's equipment allows them.
    private func workoutRow(day weekday: Int, _ template: WorkoutTemplate) -> some View {
        HStack(spacing: 16) {
            Text(Calendar(identifier: .iso8601).shortWeekdaySymbols[weekday % 7])
                .font(.title3)
                .foregroundStyle(Theme.accent)
                .frame(width: 56, height: 56)
                .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.name).font(.callout.weight(.medium)).lineLimit(1)
                    Text(template.orderedExercises.compactMap { env.planExercise(for: $0)?.name }.joined(separator: " · "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 12) {
                    MetaLabel(icon: "Icon_meta_sets", text: Text("^[\(template.totalSets) Set](inflect: true)"))
                    MetaLabel(icon: "Icon_meta_duration", text: Text("\(template.estimatedDurationMin) min"))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

private struct TightLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) { configuration.icon; configuration.title }
    }
}

/// A blue arc that turns (Figma "Loading").
private struct Spinner: View {
    @State private var turning = false

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.3)
            .stroke(Theme.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .frame(width: 56, height: 56)
            .rotationEffect(.degrees(turning ? 360 : 0))
            .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: turning)
            .onAppear { turning = true }
            .accessibilityLabel("Loading")
    }
}

// MARK: - Equipment (also used in Settings)

/// Gym, or home with the equipment the user has (onboarding and Settings). Choices save at once;
/// plan exercises that need missing equipment are swapped for ones that fit (`equipmentSwaps`).
struct EquipmentChoices: View {
    @Environment(AppEnvironment.self) private var env
    /// Show the saved choice as picked (Settings, or an answered onboarding step).
    var preselect = true
    /// Called when the user picks gym or home.
    var onPick: (() -> Void)?

    @State private var atHome: Bool?

    /// Equipment someone may have at home, in the order shown: `UserSettings.homeEquipment` values.
    static let homeOptions = [Equipment.dumbbell.rawValue, ExerciseSwap.Gear.bench.rawValue, Equipment.barbell.rawValue,
                              Equipment.kettlebell.rawValue, Equipment.band.rawValue, ExerciseSwap.Gear.pullUpBar.rawValue]

    /// Laid out like Hevy's equipment filter: a place, then tiles for what's at home, with None
    /// for bodyweight only.
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 8) {
                EquipmentTile(icon: "IconGearGym", title: String(localized: "Gym"),
                              detail: String(localized: "Full equipment"), isSelected: atHome == false) {
                    atHome = false
                    env.settings.setHomeEquipment(nil)
                    env.saveSettings()
                    onPick?()
                }
                .accessibilityIdentifier("equipment-gym")
                EquipmentTile(icon: "IconGearHome", title: String(localized: "At home"),
                              detail: String(localized: "What you have"), isSelected: atHome == true) {
                    atHome = true
                    if env.settings.trainsAtGym {
                        env.settings.setHomeEquipment([])
                        env.saveSettings()
                    }
                    onPick?()
                }
                .accessibilityIdentifier("equipment-home")
            }
            if atHome == true {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("What do you have?").font(.headline.weight(.medium))
                        Text("Pick all that apply. Plan exercises you can't do are swapped for ones you can.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        EquipmentTile(icon: "IconGearNone", title: String(localized: "None"), isSelected: ownsNothing) {
                            env.settings.setHomeEquipment([])
                            env.saveSettings()
                        }
                        .accessibilityIdentifier("equipment-none")
                        ForEach(Self.homeOptions, id: \.self) { item in
                            let has = env.settings.homeEquipment.contains(item)
                            EquipmentTile(icon: Self.icon(item), title: Self.name(item), isSelected: has) {
                                var owned = env.settings.homeEquipment
                                if has { owned.remove(item) } else { owned.insert(item) }
                                env.settings.setHomeEquipment(owned)
                                env.saveSettings()
                            }
                            .accessibilityIdentifier("equipment-\(item)")
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.snappy, value: atHome)
        .onAppear { if preselect { atHome = !env.settings.trainsAtGym } }
    }

    /// At home with nothing but bodyweight.
    private var ownsNothing: Bool {
        Self.homeOptions.allSatisfy { !env.settings.homeEquipment.contains($0) }
    }

    static func icon(_ item: String) -> String {
        switch item {
        case Equipment.dumbbell.rawValue: "IconGearDumbbell"
        case Equipment.barbell.rawValue: "IconGearBarbell"
        case Equipment.kettlebell.rawValue: "IconGearKettlebell"
        case Equipment.band.rawValue: "IconGearBand"
        case ExerciseSwap.Gear.pullUpBar.rawValue: "IconGearPullUpBar"
        case ExerciseSwap.Gear.bench.rawValue: "IconGearBench"
        default: "IconGearNone"
        }
    }

    static func name(_ item: String) -> String {
        switch item {
        case Equipment.dumbbell.rawValue: String(localized: "Dumbbells")
        case Equipment.barbell.rawValue: String(localized: "Barbell")
        case Equipment.kettlebell.rawValue: String(localized: "Kettlebell")
        case Equipment.band.rawValue: String(localized: "Bands")
        case ExerciseSwap.Gear.pullUpBar.rawValue: String(localized: "Pull-up bar")
        case ExerciseSwap.Gear.bench.rawValue: String(localized: "Incline bench")
        default: item.capitalized
        }
    }

    /// "Gym", "Home: Dumbbells, Kettlebell", "Home: Bodyweight".
    static func summary(_ settings: UserSettings) -> String {
        guard !settings.trainsAtGym else { return String(localized: "Gym") }
        let owned = homeOptions.filter(settings.homeEquipment.contains).map(name)
        return String(localized: "Home: \(owned.isEmpty ? String(localized: "Bodyweight") : owned.joined(separator: ", "))")
    }
}

/// Square-ish tile with an icon and a name; black with a blue outline and check when picked.
private struct EquipmentTile: View {
    let icon: String
    let title: String
    var detail: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                // IconOven / Hugeicons line icons (MIT), template so they tint blue when picked.
                Image(icon)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .foregroundStyle(isSelected ? Theme.accent : .white)
                VStack(spacing: 2) {
                    Text(title).font(.subheadline.weight(.medium)).foregroundStyle(.white)
                    if let detail { Text(detail).font(.caption).foregroundStyle(.secondary) }
                }
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: detail == nil ? 96 : 112)
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image("IconOnbCheck")
                        .resizable()
                        .frame(width: 12, height: 12)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Theme.primaryGradient))
                        .padding(8)
                        .accessibilityHidden(true)
                }
            }
            .onboardingCard(isSelected: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(detail.map { "\(title), \($0)" } ?? title))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

extension TrainingGoal {
    var title: String {
        switch self {
        case .strength: String(localized: "Get Stronger")
        case .muscle: String(localized: "Build Muscle")
        case .consistency: String(localized: "Stay Consistent")
        case .fitness: String(localized: "General Fitness")
        }
    }

    var detail: String {
        switch self {
        case .strength: String(localized: "Lift heavier weights in key lifts to build strength.")
        case .muscle: String(localized: "Boost workout volume for bigger muscle.")
        case .consistency: String(localized: "Create a routine that encourages consistency.")
        case .fitness: String(localized: "Stay fit with regular exercise and balanced meals.")
        }
    }
}

extension ExperienceLevel {
    var title: String {
        switch self {
        case .beginner: String(localized: "Beginner")
        case .intermediate: String(localized: "Intermediate")
        case .advanced: String(localized: "Advanced")
        }
    }

    var detail: String {
        switch self {
        case .beginner: String(localized: "New to lifting or getting back into it")
        case .intermediate: String(localized: "Train regularly and know the main lifts")
        case .advanced: String(localized: "Years of structured training")
        }
    }
}
