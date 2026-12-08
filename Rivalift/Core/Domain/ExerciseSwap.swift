import Foundation

/// The ⇄ sheet on a plan workout: alternatives for an exercise, and swaps that last one day.
enum ExerciseSwap {
    struct Option: Equatable, Sendable {
        var id: UUID
        var primary: MuscleGroup
        var secondary: [MuscleGroup] = []
        var isCompound: Bool = false
        var equipment: Equipment = .bodyweight
        /// Too hard to hand someone unasked (pistol squat); never picked by `fit`.
        var isAdvanced: Bool = false
        /// Home gear it can't be done without (`gear(forKey:)`), which many homes don't have.
        var needs: Set<Gear> = []
        /// Used to prefer the same movement: "Barbell Bench Press" → "Dumbbell Bench Press".
        var name: String = ""

        /// Name words that say what the movement is, without the equipment ("bench", "press").
        var movementWords: Set<String> {
            Set(name.lowercased().split(separator: " ").map(String.init)).subtracting(Self.equipmentWords)
        }

        private static let equipmentWords: Set<String> = ["barbell", "dumbbell", "kettlebell", "cable", "machine", "band", "smith", "ez", "bar"]
    }

    /// Same main muscle and not already in the workout. Ranked by shared movement words in the
    /// name and shared helper muscles, then the same kind of lift (compound or isolation) and
    /// keeping a load on a loaded lift; ties keep the input order.
    static func candidates(for target: Option, from all: [Option], excluding: Set<UUID>, limit: Int = 4) -> [UUID] {
        let pool = all.enumerated().filter { $0.element.primary == target.primary && $0.element.id != target.id && !excluding.contains($0.element.id) }
        let words = target.movementWords
        func score(_ option: Option) -> Int {
            2 * Set(option.secondary).intersection(target.secondary).count
                + 3 * option.movementWords.intersection(words).count
                + (option.isCompound == target.isCompound ? 1 : 0)
                + (target.equipment != .bodyweight && option.equipment != .bodyweight ? 1 : 0)
        }
        // On a tie the plainer variant wins: "Goblet Squat" over "Bulgarian Split Squat".
        func extraWords(_ option: Option) -> Int { option.movementWords.subtracting(words).count }
        return pool
            .sorted { (score($0.element), -extraWords($0.element), -$0.offset) > (score($1.element), -extraWords($1.element), -$1.offset) }
            .prefix(limit)
            .map(\.element.id)
    }

    /// Training at home: each exercise that needs equipment the user lacks gets the closest one
    /// they can do (`candidates` order), no two the same in one workout. When no exercise for
    /// that main muscle fits, one that works it as a helper muscle does; failing that it stays.
    /// - Parameters:
    ///   - workout: (template item ID, its exercise), in workout order.
    ///   - all: every exercise, in preference order (seed order works).
    /// - Returns: template item ID → replacement exercise ID.
    ///   - gear: the home gear the user has; exercises that need gear they lack are swapped too.
    static func fit(_ workout: [(item: UUID, exercise: Option)], allowed: Set<Equipment>, gear: Set<Gear> = Set(Gear.allCases), from all: [Option]) -> [UUID: UUID] {
        func doable(_ option: Option) -> Bool { allowed.contains(option.equipment) && option.needs.isSubset(of: gear) }
        let pool = all.filter { doable($0) && !$0.isAdvanced }
        var used = Set(workout.map(\.exercise.id))
        var result: [UUID: UUID] = [:]
        for (item, exercise) in workout where !doable(exercise) {
            let helpers = pool.filter { $0.secondary.contains(exercise.primary) && !used.contains($0.id) }
            guard let pick = candidates(for: exercise, from: pool, excluding: used, limit: 1).first ?? helpers.first?.id else { continue }
            used.insert(pick)
            result[item] = pick
        }
        return result
    }

    /// Gear on top of the equipment type that some exercises can't do without. Every gym has it.
    enum Gear: String, CaseIterable, Sendable {
        case pullUpBar = "pull_up_bar"
        case bench
    }

    /// Exercises that need a pull-up bar or dip station.
    // ponytail: hand-picked keys; add a gear field to exercises.json if these lists grow
    static let barKeys: Set<String> = ["pull_up", "chin_up", "chest_dip", "triceps_dip", "hanging_leg_raise", "hanging_knee_raise", "dead_hang", "inverted_row"]

    /// Exercises done lying or leaning on a bench (a chair won't do).
    static let benchKeys: Set<String> = [
        "barbell_bench_press", "incline_barbell_bench_press", "decline_barbell_bench_press", "close_grip_bench_press",
        "dumbbell_bench_press", "incline_dumbbell_press", "decline_dumbbell_press", "dumbbell_fly", "incline_dumbbell_fly",
        "chest_supported_dumbbell_row", "incline_dumbbell_curl", "skull_crusher", "barbell_hip_thrust",
    ]

    static func gear(forKey key: String) -> Set<Gear> {
        var needs: Set<Gear> = []
        if barKeys.contains(key) { needs.insert(.pullUpBar) }
        if benchKeys.contains(key) { needs.insert(.bench) }
        return needs
    }

    /// "Just today" swaps: template exercise ID → exercise ID, valid on one local day.
    /// Stored as "2026-11-23|teID:exID,teID:exID".
    struct DaySwaps: Equatable, Sendable {
        var day: String
        var map: [UUID: UUID]

        init(day: String, map: [UUID: UUID] = [:]) {
            self.day = day
            self.map = map
        }

        init(raw: String) {
            let parts = raw.split(separator: "|", maxSplits: 1)
            day = parts.first.map(String.init) ?? ""
            var map: [UUID: UUID] = [:]
            for pair in parts.dropFirst().first?.split(separator: ",") ?? [] {
                let ids = pair.split(separator: ":").compactMap { UUID(uuidString: String($0)) }
                if ids.count == 2 { map[ids[0]] = ids[1] }
            }
            self.map = map
        }

        var raw: String {
            map.isEmpty ? "" : day + "|" + map.map { "\($0.key.uuidString):\($0.value.uuidString)" }.sorted().joined(separator: ",")
        }

        /// Swaps for `today`; yesterday's are gone.
        func active(on today: String) -> [UUID: UUID] {
            day == today ? map : [:]
        }
    }
}
