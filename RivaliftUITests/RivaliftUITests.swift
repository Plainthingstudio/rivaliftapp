import XCTest

/// Main flows in the simulator: onboarding → plan → start sheet → log a set → finish.
final class RivaliftUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    /// Group cards and other combined rows: the first element whose label mentions the text.
    private func labelled(_ app: XCUIApplication, _ text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    /// Exercise pickers show a card whose label starts with the exercise name.
    private func exerciseCard(_ app: XCUIApplication, _ name: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
    }

    /// Switches Home to Custom and closes its one-time intro.
    private func openCustom(_ app: XCUIApplication) {
        let menu = app.buttons["homeModeMenu"]
        XCTAssertTrue(menu.waitForExistence(timeout: 5))
        menu.tap()
        app.buttons["Custom"].tap()
        let done = app.buttons["customIntroDone"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        done.tap()
    }

    /// "Something different today" → the choices (pick exercises, repeat, suggest). Works on either mode.
    private func openSomethingDifferent(_ app: XCUIApplication) {
        let row = app.buttons["somethingDifferent"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        if !row.isHittable { app.swipeUp() }
        row.tap()
        XCTAssertTrue(app.buttons["startPickExercises"].waitForExistence(timeout: 5))
    }

    /// Pick exercises lives behind "Something different today".
    private func openStartScreen(_ app: XCUIApplication) {
        openCustom(app)
        openSomethingDifferent(app)
    }

    /// - Parameter trainToday: picks today as the only training day, so the plan has a workout
    ///   today whatever day the tests run (Home shows a rest day otherwise).
    /// - Parameter homeEquipment: nil trains at a gym; otherwise at home with these (`Equipment` raw values).
    private func launchAndOnboard(trainToday: Bool = false, homeEquipment: [String]? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.buttons["onboardingGetStarted"].tap()
        tapWhenReady(app.buttons["introContinue"])
        let name = app.textFields["nameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        // Return submits the name; the AutoFill bar can shift the Continue button mid-tap.
        name.typeText("Sam\n")
        // Each question: pick, then Continue (every page's Continue shares the identifier,
        // so wait for the page's first option before tapping it).
        tapWhenReady(app.buttons["goal-strength"])
        app.buttons["stepContinue"].tap()
        tapWhenReady(app.buttons["level-beginner"])
        app.buttons["stepContinue"].tap()
        if let homeEquipment {
            tapWhenReady(app.buttons["equipment-home"])
            for equipment in homeEquipment { tapWhenReady(app.buttons["equipment-\(equipment)"]) }
        } else {
            tapWhenReady(app.buttons["equipment-gym"])
        }
        app.buttons["stepContinue"].tap()
        tapWhenReady(app.buttons["unit-kg"])
        app.buttons["stepContinue"].tap()
        tapWhenReady(app.buttons["target-3"])
        if trainToday {
            // Three days to match the target, today first.
            let calendar = Calendar.current
            let today = calendar.component(.weekday, from: Date()) - 1
            for offset in [0, 2, 4] { app.buttons[calendar.weekdaySymbols[(today + offset) % 7]].tap() }
        }
        app.buttons["stepContinue"].tap()
        XCTAssertTrue(app.staticTexts["Set your streak goal"].waitForExistence(timeout: 5))
        app.buttons["stepContinue"].tap()
        // Start Workout opens the first workout; discard it so each test starts on Home.
        tapWhenReady(app.buttons["onboardingFinish"], timeout: 8)
        tapWhenReady(app.buttons["finishWorkoutButton"])
        tapWhenReady(app.alerts.buttons["Discard workout"])
        return app
    }

    private func tapWhenReady(_ element: XCUIElement, timeout: TimeInterval = 5) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout))
        element.tap()
    }

    @MainActor
    func testHomeDumbbellsSwapBarbellLiftsInThePlan() throws {
        let app = launchAndOnboard(trainToday: true, homeEquipment: ["dumbbell", "bench"])

        // 5×5 Workout A is barbell lifts; at home with dumbbells and a bench it shows dumbbell versions.
        XCTAssertTrue(labelled(app, "Dumbbell Bench Press").waitForExistence(timeout: 5))
        XCTAssertFalse(labelled(app, "Barbell Bench Press").exists)
    }

    @MainActor
    func testOnboardingPlanIsRecommendedOnStart() throws {
        let app = launchAndOnboard()

        // My Plan Home shows the plan's first workout: today's, or "Train anyway" on a rest day.
        let start = app.buttons["startPlanWorkout"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertTrue(labelled(app, "5×5 Workout A").exists)
        start.tap()
        // "Train anyway" on a rest day asks first.
        let confirm = app.alerts.buttons["Start anyway"].firstMatch
        if confirm.waitForExistence(timeout: 2) { confirm.tap() }

        XCTAssertTrue(app.buttons["finishWorkoutButton"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSwapPlanExerciseAndOpenPlan() throws {
        let app = launchAndOnboard(trainToday: true)

        let swap = app.buttons["swapExercise"].firstMatch
        XCTAssertTrue(swap.waitForExistence(timeout: 5))
        swap.tap()
        let confirm = app.buttons["confirmSwap"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()
        XCTAssertFalse(confirm.waitForExistence(timeout: 2))

        // The plan card opens the plan as a preview; Edit unlocks changes.
        app.buttons["planCard"].tap()
        let edit = app.buttons["editPlanButton"]
        XCTAssertTrue(edit.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["changePlanButton"].exists)
        XCTAssertFalse(app.buttons["Monday"].exists)
        edit.tap()
        // Editing shows the training-day toggles.
        XCTAssertTrue(app.buttons["Monday"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLibraryStartsAnotherPlanAndProfileShowsHistory() throws {
        let app = launchAndOnboard()

        app.tabBars.buttons["Library"].tap()
        let program = app.buttons["plan-overall-fitness"]
        XCTAssertTrue(program.waitForExistence(timeout: 5))
        program.tap()
        app.buttons["startThisPlan"].tap()
        // Onboarding already gave a plan, so switching asks first.
        let confirm = app.alerts.buttons["Switch plan"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()
        XCTAssertTrue(app.buttons["startPlanWorkout"].waitForExistence(timeout: 5))
        XCTAssertTrue(labelled(app, "Full Body A").exists)

        app.tabBars.buttons["Profile"].tap()
        XCTAssertTrue(app.buttons["profileHistory"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testStreakScreenOpensFromHome() throws {
        let app = launchAndOnboard()

        let streak = app.buttons["streakButton"]
        XCTAssertTrue(streak.waitForExistence(timeout: 5))
        // The streak sits in Weekly Snapshot, just above the pinned start button.
        app.swipeUp()
        streak.tap()
        XCTAssertTrue(labelled(app, "Rest weeks").waitForExistence(timeout: 5))
    }

    @MainActor
    func testSuggestedWorkoutFromMyPlan() throws {
        let app = launchAndOnboard()

        openSomethingDifferent(app)
        app.buttons["suggestWorkout"].tap()
        let start = app.buttons["startQuickWorkout"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        app.buttons["shuffleQuickWorkout"].tap()
        start.tap()
        XCTAssertTrue(app.buttons["finishWorkoutButton"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testBrowseTemplateDetailThenStart() throws {
        let app = launchAndOnboard()

        openCustom(app)
        app.buttons["browseReadyMade"].tap()
        let template = app.staticTexts["5×5 Workout B"].firstMatch
        XCTAssertTrue(template.waitForExistence(timeout: 5))
        template.tap()
        let start = app.buttons["startTemplateButton"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        // A ready-made workout is copied before editing.
        XCTAssertTrue(app.buttons["saveTemplateCopy"].exists)

        // Each exercise opens its detail with how-to steps.
        let exercise = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Overhead Press'")).firstMatch
        XCTAssertTrue(exercise.waitForExistence(timeout: 5))
        exercise.tap()
        XCTAssertTrue(app.staticTexts["How to do it"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()

        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()

        XCTAssertTrue(app.buttons["finishWorkoutButton"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testCreateAndJoinLeagueGroups() throws {
        let app = launchAndOnboard()

        app.tabBars.buttons["Leagues"].tap()
        app.buttons["createGroupButton"].tap()
        let name = app.textFields["groupNameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.typeText("Gym Buddies\n") // close the keyboard so the bottom Create button takes the tap
        app.buttons["createGroupConfirm"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["inviteCode"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        XCTAssertTrue(labelled(app, "Gym Buddies").waitForExistence(timeout: 5))

        app.buttons["joinGroupButton"].tap()
        let code = app.textFields["joinCodeField"]
        XCTAssertTrue(code.waitForExistence(timeout: 5))
        code.typeText("ab3k7q")
        let join = app.buttons["joinGroupConfirm"]
        XCTAssertTrue(join.waitForExistence(timeout: 5))
        join.tap()
        XCTAssertTrue(labelled(app, "Iron Squad").waitForExistence(timeout: 5))
    }

    @MainActor
    func testCreateCustomLeagueShowsCategoryTabs() throws {
        let app = launchAndOnboard()

        app.tabBars.buttons["Leagues"].tap()
        app.buttons["createGroupButton"].tap()
        let name = app.textFields["groupNameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.typeText("Rep Kings\n") // close the keyboard so the bottom Create button takes the tap
        app.buttons["Custom"].firstMatch.tap()
        app.buttons["createGroupConfirm"].tap()
        app.buttons["Done"].tap()

        let group = labelled(app, "Rep Kings")
        XCTAssertTrue(group.waitForExistence(timeout: 5))
        group.tap()
        XCTAssertTrue(app.buttons["Overall"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Pull-Up · Max reps"].exists)
    }

    @MainActor
    func testAddCustomCategoryWhileCreatingGroup() throws {
        let app = launchAndOnboard()

        app.tabBars.buttons["Leagues"].tap()
        app.buttons["createGroupButton"].tap()
        let name = app.textFields["groupNameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.typeText("Core Crew\n") // close the keyboard so the bottom Create button takes the tap
        app.buttons["Custom"].firstMatch.tap()

        let newCategory = app.buttons["newCategoryButton"]
        for _ in 0..<5 where !newCategory.isHittable { app.swipeUp() }
        newCategory.tap()
        app.buttons["categoryExerciseRow"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Side Plank")
        exerciseCard(app, "Side Plank").tap()
        app.buttons["saveCategoryButton"].tap()

        XCTAssertTrue(app.staticTexts["Side Plank"].waitForExistence(timeout: 5), "Category added and still in the New group form")
        app.buttons["createGroupConfirm"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["inviteCode"].waitForExistence(timeout: 5))
        app.buttons["Done"].tap()
        let group = labelled(app, "Core Crew")
        XCTAssertTrue(group.waitForExistence(timeout: 5))
        group.tap()
        XCTAssertTrue(app.buttons["Side Plank · Longest hold"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testAddLiftThenMixIntoCustom() throws {
        let app = launchAndOnboard()

        app.tabBars.buttons["Leagues"].tap()
        app.buttons["createGroupButton"].tap()
        XCTAssertTrue(app.textFields["groupNameField"].waitForExistence(timeout: 5))
        app.textFields["groupNameField"].typeText("\n") // keyboard would cover the taller lift rows
        app.buttons["Strength"].firstMatch.tap()

        let addLift = app.buttons["addLiftButton"]
        for _ in 0..<5 where !addLift.isHittable { app.swipeUp() }
        addLift.tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Overhead Press")
        exerciseCard(app, "Overhead Press").tap()
        XCTAssertTrue(app.staticTexts["Overhead Press"].waitForExistence(timeout: 5), "Fourth lift added")

        let mix = app.buttons["mixIntoCustomButton"]
        for _ in 0..<5 where !mix.isHittable { app.swipeUp() }
        mix.tap()
        XCTAssertTrue(app.staticTexts["Estimated 1RM · Improvement"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Overhead Press"].exists)
    }

    @MainActor
    func testCompetedExerciseShowsLeagueHint() throws {
        let app = launchAndOnboard()

        openStartScreen(app)
        app.buttons["startPickExercises"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Pull-Up")
        exerciseCard(app, "Pull-Up").tap()
        app.buttons["addSelectedExercisesButton"].tap()

        let hint = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", "Pull-up Club")).firstMatch
        XCTAssertTrue(hint.waitForExistence(timeout: 5))
    }

    @MainActor
    func testLogAndFinishWorkout() throws {
        let app = launchAndOnboard()

        openStartScreen(app)
        app.buttons["startPickExercises"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Bench Press")
        exerciseCard(app, "Barbell Bench Press").tap()
        app.buttons["addSelectedExercisesButton"].tap()

        let weight = app.textFields.element(boundBy: 0)
        XCTAssertTrue(weight.waitForExistence(timeout: 5))
        weight.tap()
        weight.typeText("60")
        let reps = app.textFields.element(boundBy: 1)
        reps.tap()
        reps.typeText("8")
        app.buttons["completeSetButton"].firstMatch.tap()

        app.buttons["finishWorkoutButton"].tap()
        XCTAssertTrue(app.buttons["summaryDoneButton"].waitForExistence(timeout: 5))
        app.buttons["summaryDoneButton"].tap()
    }

    @MainActor
    func testBuildRoutineWithDaysAndStartFromHome() throws {
        let app = launchAndOnboard()

        openCustom(app)
        app.buttons["buildRoutine"].tap()
        let name = app.textFields["routineName"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.typeText("Push Day\n")
        // Today, so the week strip names the routine whatever day the test runs.
        let calendar = Calendar.current
        app.buttons[calendar.weekdaySymbols[calendar.component(.weekday, from: Date()) - 1]].tap()
        app.buttons["addRoutineExercises"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("Bench Press")
        exerciseCard(app, "Barbell Bench Press").tap()
        app.buttons["addSelectedExercisesButton"].tap()
        XCTAssertTrue(labelled(app, "Barbell Bench Press").waitForExistence(timeout: 5))
        app.buttons["saveRoutine"].tap()

        let start = app.buttons["Start Push Day"].firstMatch
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        // Today in the week strip carries the routine.
        XCTAssertTrue(labelled(app, ", Push Day").exists)
        start.tap()
        XCTAssertTrue(app.buttons["finishWorkoutButton"].waitForExistence(timeout: 5))
    }
}

