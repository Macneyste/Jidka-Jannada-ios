import SwiftUI

/// "Safarka Maalinlaha ah": daily check-in streak, today's tasks and rewards (Android: JourneyScreen).
struct JourneyView: View {
    /// Where a task is done (Android: JourneyLinks). Tasbeeh opens on the Home stack.
    let openQuran: () -> Void
    let openDua: () -> Void

    @Environment(JourneyStore.self) private var journey
    @Environment(DrawerState.self) private var drawer
    @State private var tab = 0

    var body: some View {
        // The clock refreshes the countdown and starts a new day at midnight (Android: 15 s clock).
        TimelineView(.periodic(from: .now, by: 15)) { context in
            content(now: context.date)
        }
        .background(Palette.creamPanel)
        .navigationTitle(tr("Safarka Maalinlaha ah"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { journey.refresh() }
    }

    private func content(now: Date) -> some View {
        let _ = journey.revision
        let streak = journey.streak()
        return ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Picker(tr("Safarka Maalinlaha ah"), selection: $tab) {
                    Text(tr("journey.tab")).tag(0)
                    Text(tr("Abaalmarino")).tag(1)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("journey.tab")

                if tab == 0 {
                    checkInCard(streak: streak.streak, best: streak.bestStreak)
                    let left = JourneyCalc.minutesUntilMidnight(now)
                    HStack {
                        Text(tr("Safarka Maanta")).font(.headline).foregroundStyle(Palette.brownInk)
                        Spacer()
                        Text(tr("ku dhamaanaya \(twoDigits(left / 60)) saac, \(twoDigits(left % 60)) daq"))
                            .font(.caption)
                            .foregroundStyle(Palette.brownMid)
                    }
                    ForEach(journey.tasks(), id: \TaskProgress.task) { item in
                        taskRow(item.task, progress: item.progress)
                    }
                } else {
                    rewards(best: streak.bestStreak)
                }
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
    }

    private func twoDigits(_ number: Int) -> String { String(format: "%02d", number) }

    private func checkInCard(streak: Int, best: Int) -> some View {
        CreamCard {
            VStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(streak > 0 ? Palette.sun : Palette.line)
                    .accessibilityHidden(true)
                Text(tr("\(streak) maalmood"))
                    .font(.title2.bold())
                    .foregroundStyle(Palette.brownInk)
                    .accessibilityIdentifier("journey.streak")
            }
            .frame(maxWidth: .infinity)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(JourneyCalc.stripWindow(streak: streak)), id: \.self) { day in
                        let filled = day <= streak
                        let label = String(format: "%02d", day)
                        ZStack {
                            RoundedRectangle(cornerRadius: 10).fill(filled ? Palette.cardCream : Palette.sand)
                            RoundedRectangle(cornerRadius: 10).stroke(filled ? Palette.sun : Palette.line, lineWidth: filled ? 2 : 1)
                            if filled {
                                Image(systemName: "flame.fill").foregroundStyle(Palette.sun)
                            } else {
                                Text(label).font(.caption.weight(.semibold)).foregroundStyle(Palette.brownMid)
                            }
                        }
                        .frame(width: 40, height: 40)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(filled ? "\(label) ✓" : label)
                    }
                }
                .padding(.vertical, 2)
            }

            Button {
                journey.checkIn()
            } label: {
                Text(journey.checkedInToday ? tr("Maanta waa la calaamadeeyay") : tr("Calaamadee Maanta"))
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .tint(Palette.green)
            .disabled(journey.checkedInToday)
            .accessibilityIdentifier("journey.checkIn")

            Text(tr("Silsiladda ugu dheer: \(best) maalmood"))
                .font(.subheadline)
                .foregroundStyle(Palette.brownMid)
                .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private func taskRow(_ task: DailyTask, progress: Int) -> some View {
        let row = TaskRow(task: task, progress: progress, opens: task != .checkIn && task != .tenMinutes)
        switch task {
        case .theme:
            // The dark mode switch is in the menu (Android: JourneyLinks.theme).
            Button { withAnimation(.easeOut(duration: 0.25)) { drawer.open() } } label: { row }
                .buttonStyle(.plain).accessibilityIdentifier("journey.task.\(task.key)")
        case .shareAyah, .memorize, .bookmark:
            // The reader holds share, memorise and bookmark.
            Button(action: openQuran) { row }.buttonStyle(.plain).accessibilityIdentifier("journey.task.\(task.key)")
        case .tasbeeh:
            NavigationLink(value: HomeView.Route.tasbeeh) { row }.buttonStyle(.plain).accessibilityIdentifier("journey.task.\(task.key)")
        case .duas:
            Button(action: openDua) { row }.buttonStyle(.plain).accessibilityIdentifier("journey.task.\(task.key)")
        case .shareAchievement:
            Button { tab = 1 } label: { row }.buttonStyle(.plain).accessibilityIdentifier("journey.task.\(task.key)")
        case .checkIn, .tenMinutes:
            row.accessibilityIdentifier("journey.task.\(task.key)")
        }
    }

    private func rewards(best: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tr("Silsiladda ugu dheer: \(best) maalmood")).font(.headline).foregroundStyle(Palette.brownInk)
            ForEach(JourneyCalc.milestones, id: \.self) { days in
                let unlocked = best >= days
                CreamCard {
                    HStack(spacing: 12) {
                        Image(systemName: "flame.fill")
                            .font(.title)
                            .foregroundStyle(unlocked ? Palette.sun : Palette.line)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tr("Silsilad \(days) maalmood")).foregroundStyle(Palette.brownInk)
                            Text(unlocked ? tr("Waad gaartay") : tr("Weli ma gaarin"))
                                .font(.caption)
                                .foregroundStyle(unlocked ? Palette.green : Palette.brownMid)
                        }
                        Spacer()
                        if unlocked {
                            ShareLink(item: JourneyCalc.shareText(days: days)) {
                                Text(tr("Wadaag")).font(.subheadline.weight(.semibold))
                            }
                            .tint(Palette.green)
                            .simultaneousGesture(TapGesture().onEnded { journey.mark(JourneyKeys.shareAchievement) })
                            .accessibilityIdentifier("journey.share.\(days)")
                        }
                    }
                }
            }
        }
    }
}

private struct TaskRow: View {
    let task: DailyTask
    let progress: Int
    let opens: Bool

    private var done: Bool { progress >= task.target }

    var body: some View {
        CreamCard {
            HStack(spacing: 12) {
                Image(systemName: task.systemImage)
                    .font(.title3)
                    .foregroundStyle(task == .checkIn ? Palette.sun : Palette.green)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 8) {
                    Text(task.title).foregroundStyle(Palette.brownInk)
                    if done {
                        Text(tr("La dhammaystiray"))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Palette.green))
                    } else {
                        HStack(spacing: 8) {
                            ProgressView(value: Double(progress), total: Double(task.target))
                                .tint(Palette.greenLight)
                            Text("\(progress)/\(task.target)")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(Palette.brownMid)
                        }
                    }
                }
                if opens {
                    Image(systemName: "chevron.forward").foregroundStyle(Palette.brownMid).accessibilityHidden(true)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
