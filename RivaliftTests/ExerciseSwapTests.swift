import Foundation
import Testing
@testable import Rivalift

@Suite("ExerciseSwap")
struct ExerciseSwapTests {
    let pulldown = ExerciseSwap.Option(id: UUID(), primary: .back, secondary: [.biceps], isCompound: true)
    let row = ExerciseSwap.Option(id: UUID(), primary: .back, secondary: [.biceps], isCompound: true)
    let pullover = ExerciseSwap.Option(id: UUID(), primary: .back, secondary: [], isCompound: false)
    let shrug = ExerciseSwap.Option(id: UUID(), primary: .traps, secondary: [.back], isCompound: false)
    let pullUp = ExerciseSwap.Option(id: UUID(), primary: .back, secondary: [.biceps, .forearms], isCompound: true)

    @Test func sameMuscleBestMatchFirst() {
        let ids = ExerciseSwap.candidates(for: pulldown, from: [pullover, shrug, row, pulldown, pullUp], excluding: [])
        #expect(ids == [row.id, pullUp.id, pullover.id])
    }

    @Test func skipsExercisesAlreadyInTheWorkoutAndHonoursLimit() {
        let ids = ExerciseSwap.candidates(for: pulldown, from: [pullover, row, pullUp], excluding: [row.id], limit: 1)
        #expect(ids == [pullUp.id])
    }

    @Test func daySwapsRoundTripAndExpire() {
        let from = UUID(), to = UUID()
        let swaps = ExerciseSwap.DaySwaps(day: "2026-11-23", map: [from: to])
        let decoded = ExerciseSwap.DaySwaps(raw: swaps.raw)
        #expect(decoded == swaps)
        #expect(decoded.active(on: "2026-11-23") == [from: to])
        #expect(decoded.active(on: "2026-11-24").isEmpty)
        #expect(ExerciseSwap.DaySwaps(raw: "").map.isEmpty)
        #expect(ExerciseSwap.DaySwaps(day: "2026-11-23").raw == "")
    }

    // MARK: Home equipment

    let squat = ExerciseSwap.Option(id: UUID(), primary: .quads, secondary: [.glutes, .hamstrings], isCompound: true, equipment: .barbell)
    let goblet = ExerciseSwap.Option(id: UUID(), primary: .quads, secondary: [.glutes], isCompound: true, equipment: .dumbbell)
    let pistol = ExerciseSwap.Option(id: UUID(), primary: .quads, secondary: [.glutes], isCompound: true, equipment: .bodyweight, isAdvanced: true)
    let airSquat = ExerciseSwap.Option(id: UUID(), primary: .quads, secondary: [.glutes], isCompound: true, equipment: .bodyweight)
    let bench = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps], isCompound: true, equipment: .barbell)
    let dbBench = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps], isCompound: true, equipment: .dumbbell)
    let pushUp = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps], isCompound: true, equipment: .bodyweight)
    let rdl = ExerciseSwap.Option(id: UUID(), primary: .hamstrings, secondary: [.glutes], isCompound: true, equipment: .barbell)
    let bridge = ExerciseSwap.Option(id: UUID(), primary: .glutes, secondary: [.hamstrings], equipment: .bodyweight)

    @Test func dumbbellsReplaceBarbellLiftsAndKeepTheRest() {
        let items = [(UUID(), squat), (UUID(), bench), (UUID(), pushUp)]
        let all = [squat, goblet, airSquat, bench, dbBench, pushUp]
        let map = ExerciseSwap.fit(items.map { (item: $0.0, exercise: $0.1) }, allowed: [.dumbbell, .bodyweight], from: all)
        #expect(map == [items[0].0: goblet.id, items[1].0: dbBench.id])
    }

    @Test func bodyweightOnlySkipsAdvancedMovesAndRepeats() {
        let items = [(UUID(), squat), (UUID(), bench), (UUID(), pushUp)]
        let all = [squat, goblet, pistol, airSquat, bench, dbBench, pushUp]
        let map = ExerciseSwap.fit(items.map { (item: $0.0, exercise: $0.1) }, allowed: [.bodyweight], from: all)
        // Push-ups are already in the workout, so the bench press has nothing left for chest and stays.
        #expect(map == [items[0].0: airSquat.id])
    }

    @Test func fallsBackToAHelperMuscleThenLeavesItAlone() {
        let item = UUID()
        #expect(ExerciseSwap.fit([(item: item, exercise: rdl)], allowed: [.bodyweight], from: [rdl, bridge]) == [item: bridge.id])
        #expect(ExerciseSwap.fit([(item: item, exercise: rdl)], allowed: [.bodyweight], from: [rdl]).isEmpty)
    }

    @Test func aGymChangesNothing() {
        let item = UUID()
        #expect(ExerciseSwap.fit([(item: item, exercise: squat)], allowed: Set(Equipment.allCases), from: [squat, goblet]).isEmpty)
    }

    @Test func prefersTheSameMovementWithALoad() {
        let barbellBench = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .barbell, name: "Barbell Bench Press")
        let chestDip = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .bodyweight, name: "Chest Dip")
        let decline = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .dumbbell, name: "Decline Dumbbell Press")
        let flat = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .dumbbell, name: "Dumbbell Bench Press")
        let item = UUID()
        // Alphabetical input, as the app fetches it.
        let map = ExerciseSwap.fit([(item: item, exercise: barbellBench)], allowed: [.dumbbell, .bodyweight], from: [barbellBench, chestDip, decline, flat])
        #expect(map == [item: flat.id])
    }

    @Test func withoutTheGearDipsAndPullUpsAreSwappedAndNeverPicked() {
        let bench = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .barbell, name: "Barbell Bench Press")
        let dip = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .bodyweight, needs: [.pullUpBar], name: "Chest Dip")
        let pushUp = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .bodyweight, name: "Push-Up")
        let pullUp = ExerciseSwap.Option(id: UUID(), primary: .back, secondary: [.biceps], isCompound: true, equipment: .bodyweight, needs: [.pullUpBar], name: "Pull-Up")
        let row = ExerciseSwap.Option(id: UUID(), primary: .back, secondary: [.biceps], isCompound: true, equipment: .dumbbell, name: "Dumbbell Row")
        let a = UUID(), b = UUID()
        let all = [bench, dip, pullUp, pushUp, row]
        let workout = [(item: a, exercise: bench), (item: b, exercise: pullUp)]
        #expect(ExerciseSwap.fit(workout, allowed: [.dumbbell, .bodyweight], gear: [], from: all) == [a: pushUp.id, b: row.id])
        // With a bar the pull-up stays; the bench press still goes to the plainer push-up.
        #expect(ExerciseSwap.fit(workout, allowed: [.dumbbell, .bodyweight], gear: [.pullUpBar], from: all) == [a: pushUp.id])
    }

    @Test func plainerVariantWinsATie() {
        let squat = ExerciseSwap.Option(id: UUID(), primary: .quads, secondary: [.glutes], isCompound: true, equipment: .barbell, name: "Barbell Back Squat")
        let split = ExerciseSwap.Option(id: UUID(), primary: .quads, secondary: [.glutes], isCompound: true, equipment: .dumbbell, name: "Bulgarian Split Squat")
        let goblet = ExerciseSwap.Option(id: UUID(), primary: .quads, secondary: [.glutes], isCompound: true, equipment: .dumbbell, name: "Goblet Squat")
        let item = UUID()
        #expect(ExerciseSwap.fit([(item: item, exercise: squat)], allowed: [.dumbbell], from: [squat, split, goblet]) == [item: goblet.id])
    }

    @Test func withoutABenchPressesGoToTheFloor() {
        let dbBench = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .dumbbell, needs: [.bench], name: "Dumbbell Bench Press")
        let pushUp = ExerciseSwap.Option(id: UUID(), primary: .chest, secondary: [.triceps, .shoulders], isCompound: true, equipment: .bodyweight, name: "Push-Up")
        let item = UUID()
        let workout = [(item: item, exercise: dbBench)]
        #expect(ExerciseSwap.fit(workout, allowed: [.dumbbell, .bodyweight], gear: [], from: [dbBench, pushUp]) == [item: pushUp.id])
        #expect(ExerciseSwap.fit(workout, allowed: [.dumbbell, .bodyweight], gear: [.bench], from: [dbBench, pushUp]).isEmpty)
    }
}
