import XCTest

/// Walks every flow and saves a PNG per screen, for the Figma "App screens" page.
/// Skipped unless CAPTURE_DIR is set: `TEST_RUNNER_CAPTURE_DIR=/path xcodebuild … test
/// -only-testing:RivaliftUITests/ScreenCaptureTests`. Files are named `<flow>-<nn>-<screen>.png`.
final class ScreenCaptureTests: XCTestCase {
    @MainActor private var app: XCUIApplication!
    private var dir = ""
    private var flow = ""
    private var step = 0

    override func setUpWithError() throws {
        guard let dir = ProcessInfo.processInfo.environment["CAPTURE_DIR"] else { throw XCTSkip("CAPTURE_DIR not set") }
        self.dir = dir
        // ponytail: a missed tap skips that screen instead of ending the whole flow.
        continueAfterFailure = true
    }

    // MARK: Helpers

    @MainActor private func begin(_ name: String) {
        flow = name
        step = 0
    }

    @MainActor private func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 0.9) // let transitions settle
        step += 1
        let file = "\(dir)/\(flow)-\(String(format: "%02d", step))-\(name).png"
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: file))
    }

    @MainActor @discardableResult
    private func tap(_ element: XCUIElement, timeout: Double = 4) -> Bool {
        guard element.waitForExistence(timeout: timeout) else { return false }
        for _ in 0..<4 where !element.isHittable { app.swipeUp() }
        element.tap()
        return true
    }

    @MainActor private func button(_ id: String) -> XCUIElement { app.buttons[id].firstMatch }
    @MainActor private func labelled(_ text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }
    /// The system back button, or the round Back / Close button on pages that hide the bar.
    @MainActor private func back() {
        let bar = app.navigationBars.buttons.element(boundBy: 0)
        if bar.exists { bar.tap(); return }
        for label in ["Back", "Close"] where app.buttons[label].firstMatch.exists {
            app.buttons[label].firstMatch.tap()
            return
        }
    }
    @MainActor private func scrollTop() { for _ in 0..<3 { app.swipeDown() } }

    /// Onboarding with 3 days a week (today, +2, +4) so the plan has a workout today.
    /// - Parameter restToday: training days tomorrow, +3 and +5, so today is a rest day.
    @MainActor private func launch(capture: Bool = false, restToday: Bool = false) {
        app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()
        if capture { shot("welcome") }
        tap(button("onboardingGetStarted"))
        _ = button("introContinue").waitForExistence(timeout: 5)
        if capture { shot("intro") }
        tap(button("introContinue"))
        let name = app.textFields["nameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("Sam")
        if capture { shot("name") }
        name.typeText("\n")
        tap(button("goal-strength"))
        if capture { shot("goal") }
        tap(button("stepContinue"))
        tap(button("level-beginner"))
        if capture { shot("level") }
        tap(button("stepContinue"))
        _ = button("equipment-gym").waitForExistence(timeout: 5)
        if capture {
            // The capture walk trains at home with dumbbells, so Plan Ready shows fitted exercises.
            shot("equipment")
            tap(button("equipment-home"))
            tap(button("equipment-dumbbell"))
            shot("equipment-home")
        } else {
            tap(button("equipment-gym"))
        }
        tap(button("stepContinue"))
        tap(button("unit-kg"))
        if capture { shot("units") }
        tap(button("stepContinue"))
        tap(button("target-3"))
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date()) - 1
        for offset in restToday ? [1, 3, 5] : [0, 2, 4] { tap(button(calendar.weekdaySymbols[(today + offset) % 7])) }
        if capture { shot("schedule") }
        tap(button("stepContinue"))
        _ = app.staticTexts["Set your streak goal"].waitForExistence(timeout: 5)
        if capture { shot("streak") }
        tap(button("stepContinue"))
        if capture { Thread.sleep(forTimeInterval: 0.3); shot("generating") }
        _ = button("onboardingFinish").waitForExistence(timeout: 8)
        if capture {
            shot("ready")
            app.swipeUp(); shot("ready-bottom")
        }
        tap(button("onboardingFinish"))
        // Start Workout opens the first workout; discard it to reach Home.
        if capture { _ = button("finishWorkoutButton").waitForExistence(timeout: 5); shot("first-workout") }
        tap(button("finishWorkoutButton"))
        tap(app.alerts.buttons["Discard workout"].firstMatch)
        _ = button("startPlanWorkout").waitForExistence(timeout: 5)
    }

    // MARK: Flows

    @MainActor
    func test1Onboarding() {
        begin("01-onboarding")
        launch(capture: true)
        shot("home")
    }

    @MainActor
    func test2bRestDay() {
        launch(restToday: true)
        begin("02b-rest-day")
        shot("home-top")
        app.swipeUp(); shot("home-middle")
        app.swipeUp(); shot("home-lower")
        app.swipeUp(); shot("home-bottom")
        if tap(button("viewAllRecords")) { shot("records"); back() }
    }

    @MainActor
    func test2MyPlan() {
        launch()
        begin("02-my-plan")
        shot("home-top")
        app.swipeUp(); shot("home-middle")
        app.swipeUp(); shot("home-bottom")
        scrollTop()
        app.swipeUp() // the streak sits just above the pinned start button
        if tap(button("streakButton")) { shot("streak"); back() }
        scrollTop()
        if tap(button("swapExercise")) { shot("swap-exercise"); tap(button("confirmSwap")) }
        if tap(button("planCard")) {
            shot("plan")
            app.swipeUp(); shot("plan-bottom")
            if tap(button("editPlanButton")) {
                shot("plan-edit")
                if tap(button("changePlanButton")) {
                    shot("change-plan")
                    if tap(labelled("Overall")) { shot("change-plan-detail"); back() }
                    tap(app.buttons["Cancel"].firstMatch)
                }
                tap(button("editPlanButton"))
            }
            back()
        }
    }

    @MainActor
    func test3SomethingDifferent() {
        launch()
        begin("03-something-different")
        if tap(button("somethingDifferent")) {
            shot("options")
            if tap(button("suggestWorkout")) {
                shot("quick-workout")
                app.swipeUp(); shot("quick-workout-bottom")
                back()
            }
        }
        if tap(button("somethingDifferent")), tap(button("startPickExercises")) {
            shot("pick-exercises")
            let search = app.searchFields.firstMatch
            if search.waitForExistence(timeout: 4) {
                search.tap()
                search.typeText("Bench")
                tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Barbell Bench Press")).firstMatch)
                shot("pick-exercises-selected")
            }
        }
    }

    @MainActor
    func test4WorkoutAndProgress() {
        launch()
        begin("04-workout")
        tap(button("startPlanWorkout"))
        tap(app.alerts.buttons["Start anyway"].firstMatch, timeout: 2)
        _ = button("finishWorkoutButton").waitForExistence(timeout: 5)
        shot("active-workout")
        let weight = app.textFields.element(boundBy: 0)
        if weight.waitForExistence(timeout: 4) {
            weight.tap(); weight.typeText("60")
            let reps = app.textFields.element(boundBy: 1)
            reps.tap(); reps.typeText("5")
            shot("entering-set")
            tap(button("completeSetButton"))
            shot("rest-timer")
        }
        app.swipeUp(); shot("active-workout-bottom")
        if tap(button("finishWorkoutButton")) {
            if app.alerts.firstMatch.waitForExistence(timeout: 2) {
                shot("finish-check")
                tap(app.alerts.buttons["Mark all as done"].firstMatch)
            }
            _ = button("summaryDoneButton").waitForExistence(timeout: 5)
            shot("summary")
            app.swipeUp(); shot("summary-bottom")
            tap(button("summaryDoneButton"))
        }
        scrollTop()
        shot("home-after-workout")
        app.swipeUp(); shot("home-after-workout-middle")
        app.swipeUp(); shot("home-after-workout-bottom")

        begin("05-profile")
        tap(app.tabBars.buttons["Profile"])
        shot("profile")
        app.swipeUp(); shot("profile-bottom")
        scrollTop()
        if tap(app.buttons["Edit Profile"].firstMatch) { shot("edit-profile"); tap(app.buttons["Cancel"].firstMatch) }
        if tap(button("profileHistory")) {
            shot("history")
            app.swipeUp(); shot("history-bottom")
            scrollTop()
            if tap(labelled("Workout A")) {
                shot("workout-detail")
                if tap(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Squat")).firstMatch) {
                    shot("exercise-progress")
                    app.swipeUp(); shot("exercise-progress-bottom")
                    back()
                }
                back()
            }
            back()
        }
        tap(app.tabBars.buttons["Profile"]) // back to the Profile root
        if tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Settings")).firstMatch) {
            shot("settings")
            app.swipeUp(); shot("settings-bottom")
        }
    }

    @MainActor
    func test5Custom() {
        launch()
        begin("06-custom")
        tap(button("homeModeMenu"))
        shot("mode-menu")
        tap(app.buttons["Custom"].firstMatch)
        _ = button("customIntroDone").waitForExistence(timeout: 4)
        shot("intro")
        tap(button("customIntroDone"))
        shot("custom-home")
        if tap(button("browseReadyMade")) {
            shot("ready-made")
            if tap(app.staticTexts["5×5 Workout B"].firstMatch) {
                shot("routine-detail")
                if tap(app.buttons.matching(NSPredicate(format: "label CONTAINS 'Overhead Press'")).firstMatch) {
                    shot("exercise-how-to")
                    app.swipeUp(); shot("exercise-how-to-bottom")
                    back()
                }
                back()
            }
            back()
        }

        if tap(button("buildRoutine")) {
            let name = app.textFields["routineName"]
            if name.waitForExistence(timeout: 4) { name.typeText("Push Day\n") }
            tap(app.buttons["Monday"].firstMatch)
            shot("build-routine")
            if tap(button("addRoutineExercises")) {
                let search = app.searchFields.firstMatch
                if search.waitForExistence(timeout: 4) {
                    search.tap(); search.typeText("Bench")
                    tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Barbell Bench Press")).firstMatch)
                    tap(button("addSelectedExercisesButton"))
                }
                shot("build-routine-with-exercise")
            }
            back()
            scrollTop()
            shot("custom-home-with-routine")
        }
    }

    @MainActor
    func test6Library() {
        launch()
        begin("07-library")
        tap(app.tabBars.buttons["Library"])
        shot("plans")
        app.swipeUp(); shot("plans-bottom")
        scrollTop()
        if tap(button("plan-overall-fitness")) {
            shot("plan-detail")
            app.swipeUp(); shot("plan-detail-bottom")
            back()
        }
        if tap(app.buttons["Exercises"].firstMatch) {
            shot("exercises")
            if tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Barbell Bench Press")).firstMatch) {
                shot("exercise-detail")
                back()
            }
        }
        if tap(app.buttons["My routines"].firstMatch) { shot("my-routines") }
    }

    @MainActor
    func test7Leagues() {
        launch()
        begin("08-leagues")
        tap(app.tabBars.buttons["Leagues"])
        shot("leagues-empty")
        if tap(app.buttons["How scoring works"].firstMatch) { shot("how-scoring-works"); app.swipeDown(velocity: .fast) }
        if tap(button("createGroupButton")) {
            let name = app.textFields["groupNameField"]
            if name.waitForExistence(timeout: 4) { name.typeText("Gym Buddies\n") }
            shot("new-group")
            if tap(app.buttons["Strength"].firstMatch) { shot("new-group-strength") }
            if tap(app.buttons["Custom"].firstMatch) { shot("new-group-custom") }
            scrollTop()
            tap(app.buttons["Overall"].firstMatch)
            if tap(button("createGroupConfirm")) {
                _ = app.descendants(matching: .any)["inviteCode"].waitForExistence(timeout: 4)
                shot("invite-code")
                tap(app.buttons["Done"].firstMatch)
            }
        }
        shot("leagues-with-group")
        if tap(labelled("Gym Buddies")) {
            shot("leaderboard")
            app.swipeUp(); shot("leaderboard-bottom")
            scrollTop()
            if tap(button("inviteFriendsButton")) { shot("invite-friends"); app.swipeDown(velocity: .fast) }
            if tap(button("groupSettingsButton")) { shot("group-settings"); app.swipeDown(velocity: .fast) }
            back()
        }
        if tap(button("joinGroupButton")) {
            let code = app.textFields["joinCodeField"]
            if code.waitForExistence(timeout: 4) { code.typeText("ab3k7q") }
            shot("join-group")
            if tap(button("joinGroupConfirm")) { shot("leagues-joined") }
        }
    }
}
