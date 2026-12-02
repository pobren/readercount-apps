// Earnings (1.2, Paul 2 Dec 2026): affiliate earnings laid over the stats, as on the website. From /app/v1/earnings.
// Pro accounts only: on other plans the page isn't in the menu, and the app never shows prices or upgrade links.

import SwiftUI
import Charts

struct EarningsReport: Decodable {
    struct Post: Decodable { let page: String; let earnings_gbp: Double; let readers: Int?; let per_1000_readers_gbp: Double? }
    struct Source: Decodable { let source: String; let earnings_gbp: Double; let readers: Int?; let per_1000_readers_gbp: Double? }
    struct Search: Decodable { let search: String; let page: String; let earnings_gbp: Double; let clicks_from_google: Int? }
    struct Shop: Decodable { let shop: String; let clicks: Int?; let earnings_gbp: Double }
    struct Device: Decodable { let device: String; let clicks: Int?; let earnings_gbp: Double }
    struct Update: Decodable { let page: String; let earns_a_month_gbp: Double; let why: String }
    struct Stopped: Decodable { let shop: String; let clicks_last_14_days: Int; let earned_before_gbp: Double }
    struct Day: Decodable { let day: String; let earnings_gbp: Double }

    let site: String
    let pro: Bool
    var from: String? = nil
    var to: String? = nil
    var note: String? = nil
    var total_gbp: Double? = nil
    var posts: [Post]? = nil
    var sources: [Source]? = nil
    var google_searches: [Search]? = nil
    var shops: [Shop]? = nil
    var devices: [Device]? = nil
    var worth_updating: [Update]? = nil
    var shops_stopped_paying: [Stopped]? = nil
    var per_day: [Day]? = nil
}

/// Pounds, as the website shows them: £1,234.56.
func pounds(_ gbp: Double) -> String {
    gbp.formatted(.currency(code: "GBP").locale(Locale(identifier: "en_GB")))
}

struct EarningsContent: View {
    @Environment(Model.self) private var model
    @State private var data: EarningsReport?
    @State private var problem: String?

    private func load() async {
        if Demo.on { data = Demo.earnings; return }
        guard !model.current.isEmpty else { return }
        do {
            data = try await API.shared.get(EarningsReport.self, "app/v1/earnings", ["site": model.current].merging(model.dates) { _, new in new })
            problem = nil
        } catch {
            // A server without the Earnings figures yet (a test build ahead of the website): say so plainly.
            problem = (error as? APIError)?.status == 404 ? "Earnings aren't ready on ReaderCount yet. They'll show here after the next update to the website, with nothing to do on your side." : error.localizedDescription
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            PeriodPicker()
            if let problem {
                Label(problem, systemImage: "info.circle").font(.rcCallout).foregroundStyle(.secondary).card()
            } else if let data {
                if !data.pro {
                    Label("Earnings aren't on this account.", systemImage: "info.circle").foregroundStyle(.secondary)
                } else if let total = data.total_gbp {
                    report(data, total: total)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("No earnings for these dates", systemImage: "sterlingsign.circle").font(.rcHeadline)
                        Text("Connect an affiliate network or upload a report on the website, and your earnings show here against the posts, sources and searches that made them.")
                            .font(.rcCallout).foregroundStyle(.secondary)
                        Link(destination: Shared.app) { Label("Open the website", systemImage: "safari") }.buttonStyle(.bordered)
                    }
                    .card()
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 200)
            }
        }
        .task(id: model.current + model.datesKey) { await load() }
    }

    @ViewBuilder private func report(_ d: EarningsReport, total: Double) -> some View {
        let days = (d.per_day ?? []).compactMap { p in EarningsDay.date(p.day).map { EarningsDay(date: $0, gbp: p.earnings_gbp) } }
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Label("Earnings", systemImage: "sterlingsign.circle.fill").font(.rcHeadline).foregroundStyle(.green)
                Spacer()
                Text(pounds(total)).font(.system(.title, design: .rounded).bold()).monospacedDigit()
            }
            if days.count > 1 {
                Chart(days) { p in
                    BarMark(x: .value("Day", p.date, unit: .day), y: .value("Earnings", p.gbp))
                        .foregroundStyle(Color.green.gradient)
                        .cornerRadius(3)
                }
                .chartYAxis { AxisMarks { v in AxisGridLine(); AxisValueLabel { if let n = v.as(Double.self) { Text(pounds(n)) } } } }
                .frame(height: 180)
            }
        }
        .card()

        let stopped = d.shops_stopped_paying ?? []
        ForEach(stopped, id: \.shop) { s in
            VStack(alignment: .leading, spacing: 6) {
                Label("\(s.shop) has stopped paying", systemImage: "exclamationmark.triangle.fill").font(.rcHeadline).foregroundStyle(.orange)
                Text("Readers clicked through \(s.clicks_last_14_days.formatted()) times in the last 14 days with no sales, after \(pounds(s.earned_before_gbp)) before. Check the links and that the programme is still running.")
                    .font(.rcCallout)
            }
            .issueBox(.orange)
        }

        RankList(title: "Posts", icon: "doc.text", rows: (d.posts ?? []).map { p in
            .init(name: p.page, value: pence(p.earnings_gbp), detail: [p.per_1000_readers_gbp.map { "\(pounds($0)) per 1,000 readers" }, p.readers.map { "\($0.formatted()) readers" }].compactMap { $0 }.joined(separator: " · "), shown: pounds(p.earnings_gbp))
        }, limit: 15, empty: "No posts have earned in these dates.")

        RankList(title: "Shops", icon: "bag", rows: (d.shops ?? []).map { s in
            .init(name: s.shop, value: pence(s.earnings_gbp), detail: s.clicks.map { "\($0.formatted()) clicks" }, shown: pounds(s.earnings_gbp))
        }, limit: 12)

        RankList(title: "Where readers came from", icon: "arrow.down.right.circle", rows: (d.sources ?? []).map { s in
            .init(name: s.source, value: pence(s.earnings_gbp), detail: s.per_1000_readers_gbp.map { "\(pounds($0)) per 1,000 readers" }, shown: pounds(s.earnings_gbp))
        }, limit: 10)

        if let searches = d.google_searches, !searches.isEmpty {
            RankList(title: "Google searches", icon: "magnifyingglass", rows: searches.map { s in
                .init(name: s.search, value: pence(s.earnings_gbp), detail: s.page, shown: pounds(s.earnings_gbp))
            }, limit: 10)
        }

        RankList(title: "Devices", icon: "ipad.and.iphone", rows: (d.devices ?? []).map { s in
            .init(name: s.device.capitalized, value: pence(s.earnings_gbp), detail: s.clicks.map { "\($0.formatted()) clicks" }, shown: pounds(s.earnings_gbp))
        }, limit: 5)

        if let update = d.worth_updating, !update.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Label("Worth updating", systemImage: "arrow.triangle.2.circlepath").font(.rcTitle3.bold())
                Text("Posts that earn well but are slipping. A refresh could keep them earning.").font(.rcCaption).foregroundStyle(.secondary)
            }
            .padding(.top, 6)
            ForEach(update, id: \.page) { u in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(u.page == "/" ? "Home page" : u.page).font(.rcHeadline).lineLimit(1).truncationMode(.middle)
                        Spacer()
                        Text("\(pounds(u.earns_a_month_gbp)) a month").font(.rcCallout.bold()).monospacedDigit().foregroundStyle(.green)
                    }
                    Text(u.why).font(.rcCallout)
                }
                .issueBox(.blue)
            }
        }

        Text("Sales a network ties to a post count for that post. Others are shared out by clicks, so treat per post figures as estimates.")
            .font(.rcCaption).foregroundStyle(.secondary)
    }

    private func pence(_ gbp: Double) -> Int { Int((gbp * 100).rounded()) }
}

struct EarningsDay: Identifiable {
    let date: Date
    let gbp: Double
    var id: Date { date }

    static func date(_ day: String) -> Date? {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_GB_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: day)
    }
}
