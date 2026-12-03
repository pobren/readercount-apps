// AI readiness in Site Health (1.2, Paul 2 Dec 2026), as on the website: how easily ChatGPT, Perplexity, Claude, Gemini
// and Copilot can read and quote the website, as a score out of 100, what to do, and an llms.txt ready to copy.
// Also the Google searches that read like questions people now ask AI (Pro, with Search Console connected).

import SwiftUI

struct AIReadinessCard: View {
    @Environment(Model.self) private var model
    let ai: AIReadiness
    @State private var checking = false
    @State private var showLlms = false
    @State private var problem: String?

    private var tint: Color {
        let s = ai.score ?? 0
        return s >= 80 ? .green : s >= 60 ? .orange : .red
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Label("AI readiness", systemImage: "sparkles").font(.rcTitle3.bold())
                Text("How easily ChatGPT, Perplexity, Claude, Gemini and Copilot can read and quote your site." + (checkedOn.map { " Checked \($0); we look again every week." } ?? ""))
                    .font(.rcCaption).foregroundStyle(.secondary)
            }
            if !ai.checked {
                Text("Your first check runs within a few hours. We read your robots.txt, sitemap and most read pages, and show what would help AI answers find you.")
                    .font(.rcCallout)
                againButton("Check now")
            } else {
                let steps = ai.steps ?? []
                let todo = steps.filter { !$0.ok }.count
                HStack(alignment: .center, spacing: 16) {
                    ZStack {
                        Circle().stroke(tint.opacity(0.15), lineWidth: 8)
                        Circle().trim(from: 0, to: CGFloat(ai.score ?? 0) / 100).stroke(tint, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90))
                        VStack(spacing: 0) {
                            Text("\(ai.score ?? 0)").font(.system(.title2, design: .rounded).bold()).monospacedDigit()
                            Text("of 100").font(.rcCaption2).foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 76, height: 76)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("AI readiness \(ai.score ?? 0) out of 100")
                    Text(todo == 0 ? "Everything we check looks good. Keep new posts answering their question in the first few lines." : "\(todo) \(todo == 1 ? "thing" : "things") would help AI answers find and quote you. The biggest first.")
                        .font(.rcCallout)
                    Spacer(minLength: 0)
                }
                if ai.can_check { againButton("Check again") }
                ForEach(steps, id: \.title) { s in
                    VStack(alignment: .leading, spacing: 6) {
                        Label(s.title, systemImage: s.ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .font(.rcHeadline).foregroundStyle(s.ok ? .green : .orange)
                        Text(s.detail).font(.rcCallout)
                        if let t = s.todo {
                            Label(t, systemImage: "lightbulb").font(.rcCallout).foregroundStyle(.secondary)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.orange.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .issueBox(s.ok ? .green : .orange)
                }
                if let llms = ai.llms_txt, !llms.isEmpty {
                    DisclosureGroup(isExpanded: $showLlms) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Made from your home page and most read pages. Check it reads well, then save it as llms.txt at the top of your site, so it opens at https://\(model.current)/llms.txt.")
                                .font(.rcCaption).foregroundStyle(.secondary)
                            ScrollView([.vertical, .horizontal]) {
                                Text(llms)
                                    .font(.system(.footnote, design: .monospaced))
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                            }
                            .frame(maxHeight: 260)
                            .background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 8))
                            CopyIssueButton(text: llms)
                        }
                        .padding(.top, 6)
                    } label: {
                        Label(ai.has_llms == true ? "An llms.txt made from your most read pages" : "Your llms.txt, ready to copy", systemImage: "doc.text").font(.rcCallout.bold())
                    }
                    .card()
                }
            }
            if let problem { Label(problem, systemImage: "exclamationmark.triangle").font(.rcCaption).foregroundStyle(.orange) }
        }
        .onAppear { showLlms = ai.has_llms != true }
    }

    private var checkedOn: String? {
        guard let s = ai.checked_at, let d = ISO8601DateFormatter().date(from: s) else { return nil }
        return d.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year())
    }

    private func againButton(_ title: String) -> some View {
        Button {
            Task { await checkAgain() }
        } label: {
            if checking { ProgressView().controlSize(.small) } else { Label(title, systemImage: "arrow.clockwise") }
        }
        .buttonStyle(.bordered)
        .disabled(checking || Demo.on)
    }

    private struct Answer: Decodable { let ai_readiness: AIReadiness }

    private func checkAgain() async {
        checking = true
        defer { checking = false }
        do {
            let data = try await API.shared.data("app/v1/ai/check", method: "POST", body: ["site": model.current])
            let a = try JSONDecoder().decode(Answer.self, from: data)
            model.health?.ai_readiness = a.ai_readiness
            problem = nil
        } catch {
            problem = (error as? APIError)?.status == 404 ? "Check again isn't ready on ReaderCount yet. It will work after the next update to the website." : error.localizedDescription
        }
    }
}

/// Google searches that read like questions people now also ask AI, each with how to answer it.
struct AIQuestionsCard: View {
    let questions: [AIQuestion]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Label("Questions people ask", systemImage: "questionmark.bubble").font(.rcTitle3.bold())
                Text("Google searches that read like questions put to ChatGPT or Gemini. Pages that answer them plainly are the ones AI answers quote.")
                    .font(.rcCaption).foregroundStyle(.secondary)
            }
            ForEach(questions) { q in
                VStack(alignment: .leading, spacing: 6) {
                    Text(q.query).font(.rcHeadline)
                    Text("Seen \(q.impressions.formatted()) times · place \(String(format: "%.1f", q.position)) · \(q.clicks.formatted()) \(q.clicks == 1 ? "click" : "clicks") · \(q.page == "/" ? "Home page" : q.page)")
                        .font(.rcCaption).foregroundStyle(.secondary).lineLimit(2)
                    Label(q.tip, systemImage: "lightbulb").font(.rcCallout).foregroundStyle(.secondary)
                }
                .issueBox(.purple)
            }
            Text("From Google Search Console, the last 4 weeks.").font(.rcCaption).foregroundStyle(.secondary)
        }
    }
}
