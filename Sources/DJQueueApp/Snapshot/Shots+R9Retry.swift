import DJQCore
import SwiftUI

/// Round 9 (prefix r9-): a failed post with its automatic retry coming, on every screen that shows it: the Calendar's
/// Day, 3 Day and Week views, Posts, the inspector and the menu bar. Nothing here is a Problem, so none of them shows a red badge for it.
/// Round 22 (prefix r22-): the chip is one calm pill ("Retrying Thu 8:00 am", no try count, no error), the inspector keeps
/// the error behind Details, and Threads' expired sign-in is one "Reconnect Threads in Postiz" item (Problems, the
/// attention card, the menu bar) while its posts wait.
/// Round 41 (prefix r41-): Threads' "could not process the media" retries like any media problem.
extension SnapshotShots {
  static func r9retry(_ c: SnapshotContext) -> [Shot] {
    let pm = c.postiz
    func show(_ m: AppModel) {
      if var st = try? m.store.settings(), st.publishing.testMode {
        st.publishing.testMode = false
        try? m.store.save(st)
      }
      m.postiz.hasKey = true
      m.postiz.checkedAt = m.now.addingTimeInterval(-240)
      m.refreshNow()
    }
    func scheduled(_ m: AppModel, select: (PlatformPost) -> Bool) {
      show(m)
      BrowseUI.shared.reset()
      ListPrefs.shared.setStatus(.posts, PostsTab.scheduled.rawValue)
      let retrying = m.posts.filter { m.postizState($0)?.isRetrying == true }
      PostsCardState.shared.expanded = Set(PostGrouping.group(retrying, day: { m.dm.key($0) }).map(\.id))
      m.postsSelection = m.posts.first(where: select)?.id
      m.screen = .posts
    }
    return [
      c.main("r9-day", pm) { m in
        show(m)
        m.openCalendarDay()
      },
      c.main("r9-3day", pm) { m in
        show(m)
        m.calendarMode = .threeDay
        m.screen = .calendar
      },
      c.main("r9-posts-scheduled", pm) { m in
        scheduled(m) { _ in false }
      },
      c.main("r9-posts-inspector-attempt", pm) { m in
        scheduled(m) { $0.kind == .retry && $0.platform == .tiktok }
      },
      c.main("r9-posts-inspector-waiting", pm) { m in
        scheduled(m) { $0.state == .failed && $0.platform == .threads && $0.resolution == nil }
      },
      c.main("r9-posts-problems", pm) { m in
        show(m)
        BrowseUI.shared.reset()
        PostsCardState.shared.expanded = []
        ListPrefs.shared.setStatus(.posts, PostsTab.problems.rawValue)
        m.postsSelection = nil
        m.screen = .posts
      },
      c.main("r9-week", pm) { m in
        show(m)
        m.screen = .calendar
      },
      c.view("r9-menubar", width: 320) {
        show(pm)
        return AnyView(MenuBarContent(model: pm, state: MenuBarState(model: pm)))
      },
      c.main("r22-posts-signin", pm) { m in
        show(m)
        BrowseUI.shared.reset()
        PostsCardState.shared.expanded = []
        ListPrefs.shared.setStatus(.posts, PostsTab.problems.rawValue)
        m.postsSelection = nil
        m.screen = .posts
      },
      c.main("r22-inspector-retrying", pm) { m in
        scheduled(m) { $0.state == .failed && $0.platform == .tiktok && $0.resolution == "retried" }
      },
      // Round 41 (last: it ends the sample's Threads sign-in outage): Threads' "could not process the media" is a calm
      // Retrying chip with the error behind Details, not a Problem.
      c.main("r41-threads-retrying", pm) { m in
        struct Cache: Encodable { var fetchedAt: Date; var integrations: [PostizIntegration] }
        let healthy = PostizSamples.channels.map { c -> PostizIntegration in var c = c; c.refreshNeeded = false; return c }
        try? m.store.setKV(PostizChannelCache.kvKey, Cache(fetchedAt: m.now.addingTimeInterval(-25 * 60), integrations: healthy))
        _ = try? m.store.db.run("DELETE FROM kv WHERE key='postiz.signIn.threads'")
        scheduled(m) { $0.state == .failed && $0.platform == .threads && $0.resolution == nil }
      },
    ]
  }
}
