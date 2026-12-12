#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2387
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        nonisolated(unsafe) static let html = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<img src='cid:logo@example.com'>")

        nonisolated(unsafe) static let logo: IETF.RFC.`5322`.Message.ID = try! IETF.RFC.`5322`.Message.ID("logo@example.com")

        nonisolated(unsafe) static let image: IETF.RFC.`2046`.BodyPart = try! IETF.RFC.`2387`.Related.inline(
            contentID: Self.logo,
            contentType: .imagePNG,
            content: [Byte](utf8: "PNG")
        )

        nonisolated(unsafe) static let boundary: IETF.RFC.`2046`.Boundary = try! IETF.RFC.`2046`.Boundary("----=_Part_2387")

        nonisolated(unsafe) static let related: IETF.RFC.`2387`.Related = try! IETF.RFC.`2387`.Related(
            rootPart: Self.html,
            relatedParts: [Self.image],
            boundary: Self.boundary
        )

        nonisolated(unsafe) static let content: [Byte] = [Byte](utf8: "PNG")

        @Test
        func `IETF.RFC.2387.Related.init(rootPart:relatedParts:boundary:start:startInfo:) is within its count`() {
            Self.record("IETF.RFC.`2387`.Related.init(rootPart:relatedParts:boundary:start:startInfo:)", expected: 4) {
                Benchmark.consume(try? IETF.RFC.`2387`.Related(rootPart: Self.html, relatedParts: [Self.image], boundary: Self.boundary))
            }
        }

        @Test
        func `IETF.RFC.2387.Related.multipart(rootPart:relatedParts:boundary:start:) is within its count`() {
            Self.record("IETF.RFC.`2387`.Related.multipart(rootPart:relatedParts:boundary:start:)", expected: 4) {
                Benchmark.consume(try? IETF.RFC.`2387`.Related.multipart(rootPart: Self.html, relatedParts: [Self.image], boundary: Self.boundary))
            }
        }

        @Test
        func `IETF.RFC.2387.Related.inline(contentID:contentType:transferEncoding:content:) is within its count`() {
            Self.record("IETF.RFC.`2387`.Related.inline(contentID:contentType:transferEncoding:content:)", expected: 10) {
                Benchmark.consume(try? IETF.RFC.`2387`.Related.inline(contentID: Self.logo, contentType: .imagePNG, content: Self.content))
            }
        }

        @Test
        func `IETF.RFC.2046.BodyPart.contentID is within its count`() {
            Self.record("IETF.RFC.`2046`.BodyPart.contentID", expected: 4) {
                Benchmark.consume(Self.image.contentID)
            }
        }

        @Test
        func `IETF.RFC.2387.Related.boundary makes no allocation`() {
            Self.record("IETF.RFC.`2387`.Related.boundary", expected: 0) {
                Benchmark.consume(Self.related.boundary)
            }
        }

        @Test
        func `IETF.RFC.2387.Related.contentType is within its count`() {
            Self.record("IETF.RFC.`2387`.Related.contentType", expected: 2) {
                Benchmark.consume(Self.related.contentType)
            }
        }

        @Test
        func `IETF.RFC.2387.Related.parts makes no allocation`() {
            Self.record("IETF.RFC.`2387`.Related.parts", expected: 0) {
                Benchmark.consume(Self.related.parts)
            }
        }

        @Test
        func `IETF.RFC.2387.Related.rootPart makes no allocation`() {
            Self.record("IETF.RFC.`2387`.Related.rootPart", expected: 0) {
                Benchmark.consume(Self.related.rootPart)
            }
        }
    }
#endif
