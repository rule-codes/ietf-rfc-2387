#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2387
    import IETF_RFC_5322
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.2387.Related.init(rootPart:relatedParts:boundary:start:startInfo:) is within its count`() throws {
            let html = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<img src='cid:logo@example.com'>")
            let logo = try IETF.RFC.`5322`.Message.ID("logo@example.com")
            let image = try IETF.RFC.`2387`.Related.inline(contentID: logo, contentType: .imagePNG, content: [Byte](utf8: "PNG"))
            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_2387")
            Self.record("IETF.RFC.`2387`.Related.init(rootPart:relatedParts:boundary:start:startInfo:)", expected: 4) {
                do { Benchmark.consume(try IETF.RFC.`2387`.Related(rootPart: html, relatedParts: [image], boundary: boundary)) } catch {}
            }
        }

        @Test
        func `IETF.RFC.2387.Related.multipart(rootPart:relatedParts:boundary:start:) is within its count`() throws {
            let html = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<img src='cid:logo@example.com'>")
            let logo = try IETF.RFC.`5322`.Message.ID("logo@example.com")
            let image = try IETF.RFC.`2387`.Related.inline(contentID: logo, contentType: .imagePNG, content: [Byte](utf8: "PNG"))
            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_2387")
            Self.record("IETF.RFC.`2387`.Related.multipart(rootPart:relatedParts:boundary:start:)", expected: 4) {
                do {
                    Benchmark.consume(try IETF.RFC.`2387`.Related.multipart(rootPart: html, relatedParts: [image], boundary: boundary))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.2387.Related.inline(contentID:contentType:transferEncoding:content:) is within its count`() throws {
            let logo = try IETF.RFC.`5322`.Message.ID("logo@example.com")
            let content = [Byte](utf8: "PNG")
            Self.record("IETF.RFC.`2387`.Related.inline(contentID:contentType:transferEncoding:content:)", expected: 10) {
                do { Benchmark.consume(try IETF.RFC.`2387`.Related.inline(contentID: logo, contentType: .imagePNG, content: content)) } catch {}
            }
        }

        @Test
        func `IETF.RFC.2387.Related accessors are within their counts`() throws {
            let html = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<img src='cid:logo@example.com'>")
            let logo = try IETF.RFC.`5322`.Message.ID("logo@example.com")
            let image = try IETF.RFC.`2387`.Related.inline(contentID: logo, contentType: .imagePNG, content: [Byte](utf8: "PNG"))
            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_2387")
            let related = try IETF.RFC.`2387`.Related(rootPart: html, relatedParts: [image], boundary: boundary)
            Self.record("IETF.RFC.`2387`.Related.contentID(of:)", expected: 4) {
                Benchmark.consume(IETF.RFC.`2387`.Related.contentID(of: image))
            }
            Self.record("IETF.RFC.`2387`.Related.boundary", expected: 0) {
                Benchmark.consume(related.boundary)
            }
            Self.record("IETF.RFC.`2387`.Related.contentType", expected: 2) {
                do throws(IETF.RFC.`2387`.Related.Error) {
                    Benchmark.consume(try related.contentType)
                } catch {
                    Benchmark.consume(error)
                }
            }
            Self.record("IETF.RFC.`2387`.Related.parts", expected: 0) {
                Benchmark.consume(related.parts)
            }
            Self.record("IETF.RFC.`2387`.Related.rootPart", expected: 0) {
                Benchmark.consume(related.rootPart)
            }
        }
    }
#endif
