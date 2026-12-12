#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2387
    import IETF_RFC_2387_Coder
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        nonisolated(unsafe) static let boundary: IETF.RFC.`2046`.Boundary = try! IETF.RFC.`2046`.Boundary("----=_Part_2387")

        nonisolated(unsafe) static let related: IETF.RFC.`2387`.Related = try! IETF.RFC.`2387`.Related(
            rootPart: IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<img src='cid:logo@example.com'>"),
            relatedParts: [
                try! IETF.RFC.`2387`.Related.inline(
                    contentID: try! IETF.RFC.`5322`.Message.ID("logo@example.com"),
                    contentType: .imagePNG,
                    content: [Byte](utf8: "PNG")
                )
            ],
            boundary: Self.boundary
        )

        nonisolated(unsafe) static let coder = IETF.RFC.`2387`.Related.coder(boundary: Self.boundary)

        nonisolated(unsafe) static let wire: [Byte] = [Byte](Self.related)

        @Test
        func `IETF.RFC.2387.Related.Coder.init(boundary:) makes no allocation`() {
            Self.record("IETF.RFC.`2387`.Related.Coder.init(boundary:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2387`.Related.Coder<ArraySlice<Byte>, [Byte]>(boundary: Self.boundary))
            }
        }

        @Test
        func `IETF.RFC.2387.Related.coder(boundary:) makes no allocation`() {
            Self.record("IETF.RFC.`2387`.Related.coder(boundary:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`2387`.Related.coder(boundary: Self.boundary))
            }
        }

        @Test
        func `IETF.RFC.2387.Related.Coder.parse(_:) is within its count`() {
            Self.record("IETF.RFC.`2387`.Related.Coder.parse(_:)", expected: 532) {
                var input = Self.wire[...]
                Benchmark.consume(try? Self.coder.parse(&input))
            }
        }

        @Test
        func `IETF.RFC.2387.Related.Coder.serialize(_:into:) is within its count`() {
            Self.record("IETF.RFC.`2387`.Related.Coder.serialize(_:into:)", expected: 11) {
                var buffer: [Byte] = []
                try? Self.coder.serialize(Self.related, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `IETF.RFC.2387.Related.serialize(_:into:) is within its count`() {
            Self.record("IETF.RFC.`2387`.Related.serialize(_:into:)", expected: 11) {
                var buffer: [Byte] = []
                IETF.RFC.`2387`.Related.serialize(Self.related, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `[Byte].init(_:) of a Related is within its count`() {
            Self.record("[Byte].init(_:)", expected: 11) {
                Benchmark.consume([Byte](Self.related))
            }
        }
    }
#endif
