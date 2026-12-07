import SwiftUI

/// Template preview before starting: every exercise with sets × reps and rest.
struct TemplateDetailView: View {
    @Environment(AppEnvironment.self) private var env
    let template: WorkoutTemplate
    @State private var editing: WorkoutTemplate?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 12) {
                    if !template.programName.isEmpty {
                        Text(template.programName).padding(.horizontal, 4)
                    }
                    HStack(spacing: 8) {
                        stat("\(template.orderedExercises.count)", "Exercises")
                        stat("\(template.totalSets)", "Sets")
                        stat("\(template.estimatedDurationMin)", "Minute")
                    }
                }
                Button {
                    env.workout.requestStart(.template(template.id))
                } label: {
                    HStack(spacing: 6) {
                        Image("IconPlay").accessibilityHidden(true)
                        Text("Start \(template.name)")
                    }
                }
                .buttonStyle(.primary)
                .accessibilityIdentifier("startTemplateButton")
                Text("Exercises").padding(.horizontal, 4)
                ForEach(Array(template.orderedExercises.enumerated()), id: \.element.id) { index, item in
                    if index > 0 { Rectangle().fill(.white.opacity(0.1)).frame(height: 0.5) }
                    if let exercise = item.exercise {
                        NavigationLink { ExerciseDetailView(exercise: exercise) } label: { row(item) }
                            .buttonStyle(.plain)
                            .accessibilityHint("Shows how to do this exercise")
                    }
                }
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle(template.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // Your own workouts edit in place; a ready-made one is copied first.
                if template.isBuiltIn {
                    Button("Add to my routines") { editing = env.templates.duplicate(template) }
                        .accessibilityIdentifier("saveTemplateCopy")
                } else {
                    Button("Edit") { editing = template }
                        .accessibilityIdentifier("editTemplateButton")
                }
            }
        }
        .navigationDestination(item: $editing) { template in
            TemplateEditorView(template: template)
        }
    }

    /// Figma "Stat": red rounded square with a number and a label.
    private func stat(_ value: String, _ label: LocalizedStringKey) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title2).monospacedDigit()
            Text(label).font(.caption.weight(.light)).foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .glassCard(cornerRadius: 36)
        .accessibilityElement(children: .combine)
    }

    private func row(_ item: TemplateExercise) -> some View {
        HStack(spacing: 8) {
            ExercisePhoto(exercise: item.exercise)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .glassCard(cornerRadius: 24)
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.exercise?.name ?? "").font(.callout).lineLimit(2)
                    if let exercise = item.exercise {
                        DividedText(parts: [exercise.primaryMuscle.displayName, exercise.equipment.displayName])
                    }
                }
                HStack(spacing: 4) {
                    InfoChip(icon: "Icon_chip_repeat", text: setsText(item))
                    InfoChip(icon: "Icon_chip_timer", text: String(localized: "Rest \(DurationFormatter.clock(item.restSec))"))
                }
            }
            Spacer(minLength: 0)
            Image("IconChevronCircle").accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func setsText(_ item: TemplateExercise) -> String {
        if item.exercise?.type == .duration || item.targetReps == 0 {
            return String(AttributedString(localized: "^[\(item.setCount) set](inflect: true)").characters)
        }
        return String(AttributedString(localized: "^[\(item.setCount) set](inflect: true) x ^[\(item.targetReps) rep](inflect: true)").characters)
    }

}
