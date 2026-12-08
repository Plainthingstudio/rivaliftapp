import SwiftUI

/// A routine before starting it (Figma "Custom / Routine detail", node 1408:12187): totals,
/// Start, add a ready-made one to your routines (or edit your own), and every exercise.
struct TemplateDetailView: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.dismiss) private var dismiss
    let template: WorkoutTemplate
    @State private var editing: WorkoutTemplate?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 24) {
                    Text(template.name).font(.largeTitle.weight(.medium))
                    HStack(alignment: .top, spacing: 16) {
                        stat("Icon_meta_exercises", "Exercises", value: Text("\(template.orderedExercises.count)"))
                        stat("Icon_meta_sets", "Sets", value: Text("\(template.totalSets)"))
                        stat("Icon_meta_duration", "Duration", value: Text("\(template.estimatedDurationMin)")
                            + Text(" min").font(.callout).foregroundStyle(.secondary))
                    }
                    Rectangle().fill(Theme.border).frame(height: 0.5)
                    VStack(spacing: 8) {
                        Button("Start Routine") { env.workout.requestStart(.template(template.id, swaps: env.todaySwaps())) }
                            .buttonStyle(.primary)
                            .accessibilityIdentifier("startTemplateButton")
                        // Your own routines edit in place; a ready-made one is copied first.
                        if template.isBuiltIn {
                            Button("Add to My Routines") { editing = env.templates.duplicate(template) }
                                .buttonStyle(.secondary)
                                .accessibilityIdentifier("saveTemplateCopy")
                        } else {
                            Button("Edit Routine") { editing = template }
                                .buttonStyle(.secondary)
                                .accessibilityIdentifier("editTemplateButton")
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 16) {
                    Text("Exercises").font(.headline.weight(.medium))
                    VStack(spacing: 8) {
                        ForEach(template.orderedExercises) { item in
                            // A plan workout shows what the user's equipment allows.
                            if let exercise = env.planExercise(for: item) {
                                NavigationLink { ExerciseDetailView(exercise: exercise) } label: { row(item, exercise: exercise) }
                                    .buttonStyle(.plain)
                                    .accessibilityHint("Shows how to do this exercise")
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .padding(.bottom)
        }
        .background(Color.black.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                CircleIconButton(icon: "IconBack", label: "Back") { dismiss() }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
            // Content scrolls under the bar, so it needs its own black.
            .background(Color.black.ignoresSafeArea(edges: .top))
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle(template.name)
        .navigationDestination(item: $editing) { template in
            TemplateEditorView(template: template)
        }
    }

    private func stat(_ icon: String, _ label: LocalizedStringKey, value: Text) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            MetaLabel(icon: icon, text: Text(label))
            value.font(.title.weight(.medium)).monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func row(_ item: TemplateExercise, exercise: Exercise) -> some View {
        HStack(spacing: 16) {
            ExercisePhoto(exercise: exercise, width: 72, height: 54)
                .frame(width: 72, height: 72)
                .background(.black, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(exercise.name).font(.callout.weight(.medium)).lineLimit(1)
                    Text([exercise.primaryMuscle.displayName, exercise.equipment.displayName].joined(separator: " · "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                HStack(spacing: 12) {
                    MetaLabel(icon: "Icon_meta_sets", text: Text(Self.setsText(item)))
                    if item.restSec > 0 {
                        MetaLabel(icon: "Icon_meta_rest", text: Text(Self.rest(item.restSec)))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image("IconChevron").accessibilityHidden(true)
        }
        .padding(16)
        .glassCard(cornerRadius: 28)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// "3 sets x 5 reps", or "3 sets" for timed exercises.
    static func setsText(_ item: TemplateExercise) -> String {
        if item.exercise?.type == .duration || item.targetReps == 0 {
            return String(AttributedString(localized: "^[\(item.setCount) set](inflect: true)").characters)
        }
        return String(AttributedString(localized: "^[\(item.setCount) set](inflect: true) x ^[\(item.targetReps) rep](inflect: true)").characters)
    }

    /// "3 min", "2:30".
    static func rest(_ seconds: Int) -> String {
        seconds % 60 == 0 ? String(localized: "\(seconds / 60) min") : DurationFormatter.clock(seconds)
    }
}
