import Testing
@testable import Rerender

struct MirrorDiffTests {
    struct Sample {
        var name: String
        var count: Int
    }

    @Test
    func detectsChangedKey() {
        let a = Sample(name: "x", count: 1)
        let b = Sample(name: "x", count: 2)
        let changed = MirrorDiff.changedKeys(
            previous: MirrorDiff.snapshot(a),
            current: MirrorDiff.snapshot(b)
        )
        #expect(changed == ["count"])
    }

    @Test
    func detectsNoChange() {
        let a = Sample(name: "x", count: 1)
        let snap = MirrorDiff.snapshot(a)
        #expect(MirrorDiff.changedKeys(previous: snap, current: snap).isEmpty)
    }

    @Test
    func detectsMultipleChanges() {
        let a = Sample(name: "x", count: 1)
        let b = Sample(name: "y", count: 2)
        let changed = MirrorDiff.changedKeys(
            previous: MirrorDiff.snapshot(a),
            current: MirrorDiff.snapshot(b)
        )
        #expect(changed == ["count", "name"])
    }
}
