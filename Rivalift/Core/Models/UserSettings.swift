import Foundation
import SwiftData

/// What Home shows: today's workout from the plan, or the user's own workouts.
enum HomeMode: String, Sendable {
    case plan, custom
}

/// Single-row settings. Duplicate rows (e.g. from two devices syncing through iCloud)
/// are merged in `SettingsRepository`.
@Model
final class UserSettings {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var displayName: String = ""
    /// Profile photo as a downscaled JPEG (AUTH-04); nil shows the default avatar.
    @Attribute(.externalStorage) var avatarImageData: Data?
    var unitRaw: String = WeightUnit.kg.rawValue
    var weeklyTarget: Int = 3
    /// Target changes apply from the next week (section 6.1, T).
    var pendingWeeklyTarget: Int?
    var pendingTargetEffectiveFrom: Date?
    var compoundRestSec: Int = 150
    var isolationRestSec: Int = 90
    var restSoundEnabled: Bool = true
    var restHapticsEnabled: Bool = true
    var notifyRestTimer: Bool = true
    var notifyWorkoutReminder: Bool = true
    var notifyOvertaken: Bool = true
    var notifyAlmostRankUp: Bool = true
    var notifyLeagueResults: Bool = true
    var notifyNewMember: Bool = true
    var reminderHour: Int = 18
    /// ISO weekdays (1 = Monday) for workout reminders, comma separated.
    var reminderWeekdaysRaw: String = ""
    /// Onboarding answers used to recommend a built-in program (`PlanRecommender`).
    var goalRaw: String = TrainingGoal.fitness.rawValue
    var experienceRaw: String = ExperienceLevel.beginner.rawValue
    /// Program name from templates.json, e.g. "Full Body 3×"; empty until onboarding ends.
    var planProgram: String = ""
    /// `TrainingPlan.id` of the chosen plan ("build-muscle"); empty means the one for `goal`.
    var planID: String = ""
    /// When the current plan started ("Week 2 of 8"); nil until Home first shows the plan.
    var planStartedAt: Date?
    /// Home mode: `HomeMode` raw value.
    var homeModeRaw: String = HomeMode.plan.rawValue
    /// Training days for one week only, when a plan starts mid-week: "weekStartKey|2,4,5,7".
    var weekOverrideRaw: String = ""
    /// Equipment at home, `Equipment` raw values comma separated; empty means a gym (everything).
    var equipmentRaw: String = ""
    /// Plan exercises swapped "just today" (`ExerciseSwap.DaySwaps`).
    var daySwapsRaw: String = ""
    /// Weekly streak the user committed to during onboarding (0 = none).
    var streakGoalWeeks: Int = 0
    /// 0 = not started; then the step reached; persisted so closing the app keeps choices (AUTH-05).
    var onboardingStep: Int = 0
    var onboardingDone: Bool = false
    var hasAskedNotificationPermission: Bool = false
    /// The one-time "Custom is for your own routines" sheet has been shown.
    var hasSeenCustomIntro: Bool = false

    init() {}

    var unit: WeightUnit {
        get { WeightUnit(rawValue: unitRaw) ?? .kg }
        set { unitRaw = newValue.rawValue }
    }

    var goal: TrainingGoal {
        get { TrainingGoal(rawValue: goalRaw) ?? .fitness }
        set { goalRaw = newValue.rawValue }
    }

    var homeMode: HomeMode {
        get { HomeMode(rawValue: homeModeRaw) ?? .plan }
        set { homeModeRaw = newValue.rawValue }
    }

    var experience: ExperienceLevel {
        get { ExperienceLevel(rawValue: experienceRaw) ?? .beginner }
        set { experienceRaw = newValue.rawValue }
    }

    /// True at a gym; false at home, where only `availableEquipment` counts.
    var trainsAtGym: Bool { equipmentRaw.isEmpty }

    /// What the user picked at home: `Equipment` and `ExerciseSwap.Gear` raw values.
    var homeEquipment: Set<String> { Set(equipmentRaw.split(separator: ",").map(String.init)) }

    /// Everything at a gym; at home bodyweight plus what the user has.
    var availableEquipment: Set<Equipment> {
        guard !trainsAtGym else { return Set(Equipment.allCases) }
        return Set(homeEquipment.compactMap(Equipment.init(rawValue:))).union([.bodyweight])
    }

    /// Bars and benches: all of them at a gym, what the user picked at home.
    var availableGear: Set<ExerciseSwap.Gear> {
        trainsAtGym ? Set(ExerciseSwap.Gear.allCases) : Set(homeEquipment.compactMap(ExerciseSwap.Gear.init(rawValue:)))
    }

    /// Nil: a gym. A set: home with these (`Equipment` and `Gear` raw values); bodyweight is always in.
    func setHomeEquipment(_ items: Set<String>?) {
        equipmentRaw = items.map { $0.union([Equipment.bodyweight.rawValue]).sorted().joined(separator: ",") } ?? ""
    }

    /// ISO weekdays (1 = Monday) the user plans to train.
    var trainingWeekdays: Set<Int> {
        get { Set(reminderWeekdaysRaw.split(separator: ",").compactMap { Int($0) }) }
        set { reminderWeekdaysRaw = newValue.sorted().map(String.init).joined(separator: ",") }
    }

    /// Target changes apply from next week so the current league week stays fair (section 6.1).
    func requestWeeklyTarget(_ value: Int, now: Date = Date()) {
        if value == weeklyTarget {
            pendingWeeklyTarget = nil
            pendingTargetEffectiveFrom = nil
        } else {
            pendingWeeklyTarget = value
            pendingTargetEffectiveFrom = WeekCalendar().weekEnd(for: now)
        }
    }

    /// Promotes a pending target once its week has started.
    func applyPendingTargetIfDue(now: Date = Date()) {
        guard let pending = pendingWeeklyTarget, let from = pendingTargetEffectiveFrom, now >= from else { return }
        weeklyTarget = pending
        pendingWeeklyTarget = nil
        pendingTargetEffectiveFrom = nil
    }

    /// Weekly target in effect at `date`.
    func effectiveWeeklyTarget(at date: Date = Date()) -> Int {
        if let pending = pendingWeeklyTarget, let from = pendingTargetEffectiveFrom, date >= from {
            return pending
        }
        return weeklyTarget
    }
}
