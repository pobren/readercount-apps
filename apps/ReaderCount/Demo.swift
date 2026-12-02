// Sample stats for screenshots and App Store review: start the app with -demo (and -tab live, -tab health, -tab more
// or -tab account) and it shows these instead of signing in. Nothing is sent anywhere in demo mode.

import Foundation

enum Demo {
    static var on: Bool { ProcessInfo.processInfo.arguments.contains("-demo") }

    static var tab: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-tab"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }

    private static func decode<T: Decodable>(_ type: T.Type, _ json: String) -> T? {
        try? JSONDecoder().decode(T.self, from: Data(json.utf8))
    }

    static var me: Me? { decode(Me.self, meJSON) }
    static var overview: Overview? { decode(Overview.self, overviewJSON) }
    static var live: Live? { decode(Live.self, liveJSON) }
    static var health: Health? { decode(Health.self, healthJSON) }
    static var posts: PostsReport? { decode(PostsReport.self, postsJSON) }
    static var earnings: EarningsReport? { decode(EarningsReport.self, earningsJSON) }

    static let earningsJSON = #"""
{
 "site": "myblog.com", "pro": true, "from": "2026-11-07", "to": "2026-11-13", "total_gbp": 186.4,
 "posts": [
  {"page": "/best-email-hosting-uk/", "earnings_gbp": 72.1, "readers": 2140, "per_1000_readers_gbp": 33.69},
  {"page": "/fastmail-review/", "earnings_gbp": 48.5, "readers": 1620, "per_1000_readers_gbp": 29.94},
  {"page": "/proton-mail-review/", "earnings_gbp": 31.2, "readers": 1310, "per_1000_readers_gbp": 23.82},
  {"page": "/fastmail-vs-gmail/", "earnings_gbp": 21.6, "readers": 980, "per_1000_readers_gbp": 22.04},
  {"page": "/how-to-set-up-dmarc/", "earnings_gbp": 13, "readers": 1720, "per_1000_readers_gbp": 7.56}
 ],
 "sources": [
  {"source": "Google", "earnings_gbp": 121.3, "readers": 5200, "per_1000_readers_gbp": 23.33},
  {"source": "Direct", "earnings_gbp": 38.1, "readers": 2100, "per_1000_readers_gbp": 18.14},
  {"source": "Bing", "earnings_gbp": 17.4, "readers": 610, "per_1000_readers_gbp": 28.52},
  {"source": "Reddit", "earnings_gbp": 9.6, "readers": 840, "per_1000_readers_gbp": 11.43}
 ],
 "google_searches": [
  {"search": "best email hosting uk", "page": "/best-email-hosting-uk/", "earnings_gbp": 41.2, "clicks_from_google": 310},
  {"search": "fastmail review", "page": "/fastmail-review/", "earnings_gbp": 22.8, "clicks_from_google": 190}
 ],
 "shops": [
  {"shop": "Fastmail", "clicks": 214, "earnings_gbp": 96.4},
  {"shop": "Proton", "clicks": 140, "earnings_gbp": 52},
  {"shop": "IONOS", "clicks": 88, "earnings_gbp": 38}
 ],
 "devices": [
  {"device": "desktop", "clicks": 290, "earnings_gbp": 131.2},
  {"device": "mobile", "clicks": 140, "earnings_gbp": 49.9},
  {"device": "tablet", "clicks": 12, "earnings_gbp": 5.3}
 ],
 "worth_updating": [
  {"page": "/fastmail-vs-gmail/", "earns_a_month_gbp": 92.4, "why": "Readers from Google are down 18% on last month."}
 ],
 "shops_stopped_paying": [],
 "per_day": [
  {"day": "2026-11-07", "earnings_gbp": 21.5}, {"day": "2026-11-08", "earnings_gbp": 18.2}, {"day": "2026-11-09", "earnings_gbp": 32.9},
  {"day": "2026-11-10", "earnings_gbp": 27.4}, {"day": "2026-11-11", "earnings_gbp": 24.1}, {"day": "2026-11-12", "earnings_gbp": 35.6},
  {"day": "2026-11-13", "earnings_gbp": 26.7}
 ]
}
"""#

    static let postsJSON = #"""
{
 "site": "myblog.com", "ready": true, "started": "2026-05-02", "today": "2026-11-13", "launch_days": 30, "median": 620,
 "launches": [
  {"page": "/fastmail-vs-gmail/", "title": "Fastmail vs Gmail", "first": "2026-11-02", "views": 540, "inside": true},
  {"page": "/how-to-set-up-dmarc/", "title": "How to set up DMARC", "first": "2026-10-12", "views": 1210, "inside": false},
  {"page": "/proton-mail-review/", "title": "Proton Mail review", "first": "2026-09-20", "views": 880, "inside": false},
  {"page": "/newsletter/", "title": "Newsletter", "first": "2026-08-30", "views": 310, "inside": false},
  {"page": "/best-email-hosting-uk/", "title": "Best email hosting in the UK", "first": "2026-07-14", "views": 620, "inside": false}
 ],
 "movers": {"days": 28, "from": "2026-10-16", "to": "2026-11-12",
  "up": [{"page": "/how-to-set-up-dmarc/", "title": "How to set up DMARC", "now": 1420, "before": 610}, {"page": "/fastmail-vs-gmail/", "title": "Fastmail vs Gmail", "now": 540, "before": 0}],
  "down": [{"page": "/newsletter/", "title": "Newsletter", "now": 120, "before": 260}]},
 "ridges": {"bucket": "week", "starts": ["2026-10-05", "2026-10-12", "2026-10-19", "2026-10-26", "2026-11-02", "2026-11-09"],
  "rows": [
   {"page": "/best-email-hosting-uk/", "title": "Best email hosting in the UK", "total": 4210, "values": [610, 650, 700, 720, 760, 770]},
   {"page": "/proton-mail-review/", "title": "Proton Mail review", "total": 2890, "values": [420, 470, 480, 500, 510, 510]},
   {"page": "/how-to-set-up-dmarc/", "title": "How to set up DMARC", "total": 2160, "values": [0, 180, 360, 470, 560, 590]},
   {"page": "/fastmail-vs-gmail/", "title": "Fastmail vs Gmail", "total": 540, "values": [0, 0, 0, 0, 230, 310]}
  ]},
 "months": [
  {"month": "2026-11", "views": 7420, "visitors": 5190, "pages": 41},
  {"month": "2026-10", "views": 16880, "visitors": 11720, "pages": 52},
  {"month": "2026-09", "views": 14100, "visitors": 9860, "pages": 47},
  {"month": "2026-08", "views": 11930, "visitors": 8410, "pages": 39}
 ]
}
"""#

    static let meJSON = #"""
{
 "email": "you@example.com",
 "plan": {
  "name": "Pro",
  "pro": true,
  "agency": false,
  "sites": 10,
  "views": 100000
 },
 "sites": [
  "myblog.com",
  "recipes.example"
 ],
 "devices": 1
}
"""#

    static let overviewJSON = #"""
{
 "site": "myblog.com",
 "period": "7d",
 "from": "2026-11-07",
 "to": "2026-11-13",
 "totals": {
  "visitors": 2819,
  "views": 4084,
  "avg_seconds": 148,
  "bounce_percent": 41,
  "on_site_now": 7
 },
 "previous_period": {
  "visitors": 2604,
  "views": 3810,
  "avg_seconds": 139,
  "bounce_percent": 44
 },
 "per_day": [
  {
   "day": "2026-11-07",
   "views": 572,
   "visitors": 395,
   "secs": 132,
   "bounce": 44
  },
  {
   "day": "2026-11-08",
   "views": 638,
   "visitors": 440,
   "secs": 151,
   "bounce": 40
  },
  {
   "day": "2026-11-09",
   "views": 645,
   "visitors": 445,
   "secs": 158,
   "bounce": 39
  },
  {
   "day": "2026-11-10",
   "views": 651,
   "visitors": 449,
   "secs": 149,
   "bounce": 41
  },
  {
   "day": "2026-11-11",
   "views": 598,
   "visitors": 413,
   "secs": 144,
   "bounce": 42
  },
  {
   "day": "2026-11-12",
   "views": 508,
   "visitors": 351,
   "secs": 139,
   "bounce": 43
  },
  {
   "day": "2026-11-13",
   "views": 472,
   "visitors": 326,
   "secs": 153,
   "bounce": 38
  }
 ],
 "top_pages": [
  {
   "page": "/best-email-hosting-uk/",
   "visitors": 812,
   "views": 1190,
   "avg_seconds": 184
  },
  {
   "page": "/proton-mail-review/",
   "visitors": 544,
   "views": 702,
   "avg_seconds": 241
  },
  {
   "page": "/how-to-set-up-dmarc/",
   "visitors": 391,
   "views": 512,
   "avg_seconds": 312
  },
  {
   "page": "/fastmail-vs-gmail/",
   "visitors": 288,
   "views": 350,
   "avg_seconds": 167
  },
  {
   "page": "/",
   "visitors": 260,
   "views": 401,
   "avg_seconds": 52
  },
  {
   "page": "/newsletter/",
   "visitors": 141,
   "views": 160,
   "avg_seconds": 95
  },
  {
   "page": "/about/",
   "visitors": 88,
   "views": 97,
   "avg_seconds": 61
  }
 ],
 "sources": [
  {
   "source": "Google",
   "visitors": 1630
  },
  {
   "source": "Direct",
   "visitors": 512
  },
  {
   "source": "Reddit",
   "visitors": 286
  },
  {
   "source": "Bing",
   "visitors": 141
  },
  {
   "source": "Bluesky",
   "visitors": 96
  },
  {
   "source": "DuckDuckGo",
   "visitors": 77
  },
  {
   "source": "Newsletter",
   "visitors": 64
  }
 ],
 "campaigns": [
  {
   "campaign": "november-news",
   "visitors": 64
  }
 ],
 "countries": [
  {
   "country": "GB",
   "visitors": 1402
  },
  {
   "country": "US",
   "visitors": 611
  },
  {
   "country": "IE",
   "visitors": 204
  },
  {
   "country": "DE",
   "visitors": 141
  },
  {
   "country": "CA",
   "visitors": 120
  },
  {
   "country": "AU",
   "visitors": 98
  }
 ],
 "devices": [
  {
   "device": "mobile",
   "visitors": 1490
  },
  {
   "device": "desktop",
   "visitors": 1201
  },
  {
   "device": "tablet",
   "visitors": 91
  }
 ],
 "browsers": [
  {
   "browser": "Chrome",
   "visitors": 1210
  },
  {
   "browser": "Safari",
   "visitors": 1088
  },
  {
   "browser": "Firefox",
   "visitors": 201
  }
 ],
 "clicks": [
  {
   "link": "https://proton.me/mail",
   "type": "link",
   "page": "/proton-mail-review/",
   "clicks": 96
  }
 ],
 "before": {
  "pages": {"/best-email-hosting-uk/": 702, "/proton-mail-review/": 455, "/how-to-set-up-dmarc/": 360, "/fastmail-vs-gmail/": 166, "/": 150, "/newsletter/": 70, "/about/": 48},
  "sources": {"Google": 1402, "Direct": 540, "Reddit": 160, "Bing": 101, "Bluesky": 31, "DuckDuckGo": 40, "Newsletter": 22},
  "countries": {"GB": 1180, "US": 610, "IE": 190, "DE": 120, "CA": 80, "AU": 70},
  "devices": {"mobile": 1380, "desktop": 1150, "tablet": 74},
  "browsers": {"Chrome": 1150, "Safari": 1010, "Firefox": 214}
 },
 "click_rates": [
  {"page": "/proton-mail-review/", "clicks": 96, "views": 812},
  {"page": "/best-email-hosting-uk/", "clicks": 74, "views": 1104},
  {"page": "/fastmail-vs-gmail/", "clicks": 21, "views": 260},
  {"page": "/how-to-set-up-dmarc/", "clicks": 9, "views": 498}
 ]
}
"""#

    static let liveJSON = #"""
{
 "site": "myblog.com",
 "now": 1794580000000,
 "total": 7,
 "pages": [
  {
   "path": "/best-email-hosting-uk/",
   "n": 3
  },
  {
   "path": "/proton-mail-review/",
   "n": 2
  },
  {
   "path": "/how-to-set-up-dmarc/",
   "n": 1
  },
  {
   "path": "/",
   "n": 1
  }
 ],
 "sources": [
  {
   "name": "Google",
   "n": 4
  },
  {
   "name": "Reddit",
   "n": 2
  },
  {
   "name": "Direct",
   "n": 1
  }
 ],
 "visitors": [
  {
   "country": "GB",
   "town": "Leeds",
   "region": "England",
   "device": "mobile",
   "browser": "Safari",
   "os": "iOS",
   "source": "Google",
   "first": 1794579400000,
   "last": 1794579970000,
   "views": 1,
   "page": "/best-email-hosting-uk/",
   "away": 0,
   "steps": [
    {
     "ts": 1794579940000,
     "kind": "view",
     "path": "/best-email-hosting-uk/",
     "target": null,
     "seconds": 95
    }
   ]
  },
  {
   "country": "US",
   "town": "Austin",
   "region": "Texas",
   "device": "desktop",
   "browser": "Chrome",
   "os": "macOS",
   "source": "Reddit",
   "first": 1794579400000,
   "last": 1794579970000,
   "views": 3,
   "page": "/proton-mail-review/",
   "away": 0,
   "steps": [
    {
     "ts": 1794579820000,
     "kind": "view",
     "path": "/fastmail-vs-gmail/",
     "target": null,
     "seconds": 140
    },
    {
     "ts": 1794579880000,
     "kind": "view",
     "path": "/proton-mail-review/",
     "target": null,
     "seconds": 60
    },
    {
     "ts": 1794579940000,
     "kind": "click",
     "path": "/proton-mail-review/",
     "target": "https://proton.me/mail",
     "seconds": 0
    }
   ]
  },
  {
   "country": "IE",
   "town": "Dublin",
   "region": "Leinster",
   "device": "desktop",
   "browser": "Firefox",
   "os": "Windows",
   "source": "Google",
   "first": 1794579400000,
   "last": 1794579970000,
   "views": 1,
   "page": "/how-to-set-up-dmarc/",
   "away": 0,
   "steps": [
    {
     "ts": 1794579940000,
     "kind": "view",
     "path": "/how-to-set-up-dmarc/",
     "target": null,
     "seconds": 210
    }
   ]
  },
  {
   "country": "GB",
   "town": "Bristol",
   "region": "England",
   "device": "mobile",
   "browser": "Chrome",
   "os": "Android",
   "source": "Direct",
   "first": 1794579400000,
   "last": 1794579970000,
   "views": 1,
   "page": "/",
   "away": 1794579960000,
   "steps": [
    {
     "ts": 1794579940000,
     "kind": "view",
     "path": "/",
     "target": null,
     "seconds": 20
    }
   ]
  }
 ]
}
"""#

    static let healthJSON = #"""
{
 "site": "myblog.com",
 "health": [
  {
   "level": "fix",
   "title": "3 links go to pages that are missing",
   "detail": "Readers clicked links on /fastmail-vs-gmail/ that lead to pages that no longer exist.",
   "links": [
    "https://myblog.com/fastmail-vs-gmail/"
   ],
   "key": "broken"
  },
  {
   "level": "attention",
   "title": "/how-to-set-up-dmarc/ is slow on phones",
   "detail": "It took 4.2 seconds to show on phones this week. Large images are the usual cause.",
   "links": [],
   "key": "slow"
  }
 ],
 "marked": [],
 "ai_readiness": {
  "checked": true, "checked_at": "2026-11-11T09:00:00Z", "score": 72, "has_llms": false, "can_check": true,
  "steps": [
   {"ok": false, "title": "No llms.txt yet", "detail": "An llms.txt is a short plain text guide to your best pages that some AI tools read.", "todo": "Copy the one we made below and put it at the top of your site as /llms.txt."},
   {"ok": false, "title": "2 pages don't answer straight away", "detail": "AI answers quote pages that say the answer in the first few lines. /best-walking-boots/ opens with a paragraph of over 90 words.", "todo": "Start each post with two or three sentences that answer what the title promises, then go into the detail."},
   {"ok": true, "title": "AI answer crawlers can read your site", "detail": "Your robots.txt lets ChatGPT search, Perplexity, Claude, Bing and Google in.", "todo": null},
   {"ok": true, "title": "You have a sitemap", "detail": "It helps every crawler, AI ones included, find all your pages.", "todo": null}
  ],
  "llms_txt": "# My blog\n\n> Email hosting reviews and guides.\n\n## Most read\n\n- [Best email hosting in the UK](https://myblog.com/best-email-hosting-uk/)\n"
 },
 "ai_questions": [
  {"query": "is fastmail better than gmail", "page": "/fastmail-vs-gmail/", "impressions": 1840, "clicks": 52, "position": 6.2, "tip": "Answer it in one or two plain sentences near the top of the page."}
 ],
 "what_to_fix": [
  {
   "kind": "page-two",
   "page": "/fastmail-vs-gmail/",
   "query": "fastmail vs gmail",
   "what": "Nearly on page one of Google for \"fastmail vs gmail\" (place 11).",
   "todo": "Add a short comparison table near the top and link to it from your Fastmail review."
  },
  {
   "kind": "few-clicks",
   "page": "/best-email-hosting-uk/",
   "query": "best email hosting uk",
   "what": "Seen 4,120 times in Google but clicked only 61 times.",
   "todo": "Try a clearer title that says who it's for and the year."
  }
 ]
}
"""#
}
