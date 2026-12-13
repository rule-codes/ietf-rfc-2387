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
        @Test
        func `IETF.RFC.2387.Related Codable is within its counts`() throws {
            let image = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("logo@example.com"),
                contentType: .imagePNG,
                content: [Byte](utf8: "PNG")
            )
            let related = try IETF.RFC.`2387`.Related(
                rootPart: IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<img src='cid:logo@example.com'>"),
                relatedParts: [image],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Part_2387")
            )
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()
            let json = try encoder.encode(related)
            Self.record("IETF.RFC.`2387`.Related.encode(to:)", expected: 104) {
                do { Benchmark.consume(try encoder.encode(related)) } catch {}
            }
            Self.record("IETF.RFC.`2387`.Related.init(from:)", expected: 209) {
                do { Benchmark.consume(try decoder.decode(IETF.RFC.`2387`.Related.self, from: json)) } catch {}
            }
        }
    }
#endif
