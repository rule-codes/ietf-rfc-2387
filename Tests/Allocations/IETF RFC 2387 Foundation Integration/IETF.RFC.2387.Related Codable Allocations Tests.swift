#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Foundation
    import IETF_RFC_2046
    import IETF_RFC_2387
    import IETF_RFC_2387_Foundation_Integration
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        nonisolated(unsafe) static let encodable: IETF.RFC.`2387`.Related = try! IETF.RFC.`2387`.Related(
            rootPart: IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<img src='cid:logo@example.com'>"),
            relatedParts: [
                try! IETF.RFC.`2387`.Related.inline(
                    contentID: try! IETF.RFC.`5322`.Message.ID("logo@example.com"),
                    contentType: .imagePNG,
                    content: [Byte](utf8: "PNG")
                )
            ],
            boundary: try! IETF.RFC.`2046`.Boundary("----=_Part_2387")
        )

        nonisolated(unsafe) static let json: Data = try! JSONEncoder().encode(Self.encodable)

        @Test
        func `IETF.RFC.2387.Related.encode(to:) is within its count`() {
            let encoder = JSONEncoder()
            Self.record("IETF.RFC.`2387`.Related.encode(to:)", expected: 104) {
                Benchmark.consume(try? encoder.encode(Self.encodable))
            }
        }

        @Test
        func `IETF.RFC.2387.Related.init(from:) is within its count`() {
            let decoder = JSONDecoder()
            Self.record("IETF.RFC.`2387`.Related.init(from:)", expected: 209) {
                Benchmark.consume(try? decoder.decode(IETF.RFC.`2387`.Related.self, from: Self.json))
            }
        }
    }
#endif
