import Foundation
import Testing
@testable import DJQCore

/// Round 41: Threads' "could not process the media" (Postiz's text when Threads' media container ends in ERROR or
/// EXPIRED without a reason) retries with fresh media, and a failure an older build left as Eric's re-queues by itself
/// on the next tick. See DECISIONS-R41.md.
@Suite struct R41ThreadsMediaRetryTests {
  typealias Rig = R6PostizLifecycleTests.Rig
  static let generic = "Threads could not process the media, please check the media format and try again"
  let r8 = R8PostizRetryTests()

  /// Postiz's other Threads container texts: not finding the container yet is a plain wait.
  @Test func threadsContainerTextsRetry() {
    #expect(PostizService.classify(Self.generic, on: .threads) == .media)
    #expect(PostizService.classify("Threads  could not\nprocess the media,\nplease check the media format and try again",
                                   on: .threads) == .media)
    #expect(PostizService.classify("Threads could not find the media container yet, please try again in a few seconds",
                                   on: .threads) == .retries)
  }

  /// What v0.31 and older left on Eric's Mac: the failure read as a veto (no promise, no note), so it sat in Problems and
  /// Doctor's posts.failed. After the update the engine's retry step picks it up by itself on the next tick: a fresh
  /// attempt at least an hour out on Threads' slot, nothing for Eric, and Doctor lists it under postiz.auto_retry.
  @Test func aThreadsFailureAnOlderBuildLeftRequeuesByItself() throws {
    let rig = try Rig(1, platforms: [.threads])
    rig.settle()
    let t = try #require(try rig.f.post(.threads, day: R8PostizRetryTests.monday))
    let j = try #require(try rig.job(t))
    rig.fake.fail(j.postizId!, error: Self.generic)
    rig.f.clock.set(j.remoteDate.addingTimeInterval(60))
    try rig.f.updateSettings { $0.paused = true }
    rig.tick(2)  // read during a pause: no attempt yet
    #expect(try r8.attempts(rig, t).count == 1)
    // As an older build left it: no retry record, the bare message, a Problem.
    try rig.store.setKV(PostizService.autoRetryKey(t), PostizAutoRetries())
    var f = try #require(try rig.store.post(id: t.id))
    #expect(f.state == .failed && f.errorType == .uploadFailed)
    f.errorMessage = Self.generic
    try rig.store.save(f, note: "test: as v0.31 left it")
    #expect(try r8.problems(rig) == [t.id])
    #expect(Doctor(store: rig.store).run().findings.contains { $0.id == "posts.failed" })

    rig.f.clock.advance(2 * 86400)
    try rig.f.updateSettings { $0.paused = false }
    let now = rig.f.clock.now
    let uploads = rig.fake.uploadCount
    rig.tick(2)
    let list = try r8.attempts(rig, t)
    #expect(rig.fake.uploadCount > uploads)  // the retry uploads the media again
    #expect(list.count == 2 && list[1].kind == .retry)
    #expect(list[1].scheduledAt >= now.addingTimeInterval(3600))
    #expect(try rig.store.post(id: t.id)?.resolution == "retried")
    #expect(try rig.job(list[1])?.phase == .live)
    #expect(try r8.problems(rig).isEmpty)
    let findings = Doctor(store: rig.store).run().findings
    #expect(!findings.contains { $0.id == "posts.failed" })
    #expect(findings.contains { $0.id == "postiz.auto_retry" && $0.severity == .info })
  }

  /// Review: what follows the generic sentence keeps its own reading. A sign-in waits for the channel; a permission,
  /// a 400 or a private account stays with Eric; a plain "try again later" is still media.
  @Test(arguments: [
    ("Threads could not process the media, please check the media format and try again: access token expired", PostizFailureKind.signIn),
    ("Threads could not process the media: invalid parameter (400)", .stays),
    ("Threads could not process the media: permission denied", .stays),
    ("Threads could not process the media: account is private", .stays),
    ("Threads could not process the media. Please try again later", .media),
  ])
  func whatFollowsTheSentenceKeepsItsReading(_ m: String, _ want: PostizFailureKind) {
    #expect(PostizService.classify(m, on: .threads) == want)
  }

  /// The same text on another platform, or with a real format reason from Threads, still stays with Eric.
  @Test func aRealFormatReasonOnThreadsStillStays() throws {
    let rig = try Rig(1, platforms: [.threads])
    rig.settle()
    let t = try #require(try rig.f.post(.threads, day: R8PostizRetryTests.monday))
    let j = try #require(try rig.job(t))
    rig.fake.fail(j.postizId!, error: "Threads could not process the media: unsupported codec")
    rig.f.clock.set(j.remoteDate.addingTimeInterval(60))
    rig.tick(2)
    #expect(try r8.attempts(rig, t).count == 1)
    #expect(try r8.problems(rig) == [t.id])
  }
}
