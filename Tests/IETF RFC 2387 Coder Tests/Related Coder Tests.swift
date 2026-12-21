#if Coder
    import Byte
    import IETF_RFC_2045
    import IETF_RFC_2046
    import IETF_RFC_2387
    import IETF_RFC_2387_Coder
    import IETF_RFC_5322
    import IETF_RFC_6838
    import Testing

    enum `Related Coder Tests` {}

    extension `Related Coder Tests` {
        @Suite
        struct `Related - Coder round trip` {
            @Test
            func `Coder round-trips an HTML root with an inline image`() throws {
                let htmlPart = IETF.RFC.`2046`.BodyPart(
                    contentType: .textHTMLUTF8,
                    text: "<img src='cid:logo@example.com'>"
                )
                let imagePart = try IETF.RFC.`2387`.Related.inline(
                    contentID: try IETF.RFC.`5322`.Message.ID("logo@example.com"),
                    contentType: .imagePNG,
                    content: [Byte](utf8: "PNG")
                )
                let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_2387")
                let original = try IETF.RFC.`2387`.Related(
                    rootPart: htmlPart,
                    relatedParts: [imagePart],
                    boundary: boundary
                )

                let coder = IETF.RFC.`2387`.Related.coder(boundary: boundary)

                var wire: [Byte] = []
                try coder.serialize(original, into: &wire)

                var input = wire[...]
                let parsed = try coder.parse(&input)

                #expect(input.isEmpty)
                #expect(parsed.boundary == boundary)
                #expect(parsed.parts.count == 2)
                #expect(parsed.rootType.type.rawValue == "text")
                #expect(parsed.rootType.subtype.rawValue == "html")
                #expect(parsed.parts[0].content.rawValue == [Byte](utf8: "<img src='cid:logo@example.com'>"))
                #expect(IETF.RFC.`2387`.Related.contentID(of: parsed.parts[1]) == (try IETF.RFC.`5322`.Message.ID("logo@example.com")))
                #expect(parsed.parts[1].content.rawValue == [Byte](utf8: "PNG"))
                #expect(parsed.parts[1].contentType?.subtype.rawValue == "png")
            }

            @Test
            func `Serialized body is delimited by the boundary`() throws {
                let htmlPart = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Hello</p>")
                let boundary = try IETF.RFC.`2046`.Boundary("rel-boundary")
                let related = try IETF.RFC.`2387`.Related(
                    rootPart: htmlPart,
                    relatedParts: [],
                    boundary: boundary
                )

                let text = String(decoding: [Byte](related), as: UTF8.self)

                #expect(text.hasPrefix("--rel-boundary\r\n"))
                #expect(text.hasSuffix("--rel-boundary--\r\n"))
                #expect(text.contains("<p>Hello</p>"))
            }

            @Test
            func `Related serializes exactly as its multipart`() throws {
                let htmlPart = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Hello</p>")
                let boundary = try IETF.RFC.`2046`.Boundary("rel-boundary")
                let related = try IETF.RFC.`2387`.Related(
                    rootPart: htmlPart,
                    relatedParts: [],
                    boundary: boundary
                )

                #expect([Byte](related) == [Byte](related.multipart))
            }
        }
    }

    extension `Related Coder Tests` {
        @Suite
        struct `Related - Coder rejections` {
            @Test
            func `Coder rejects a body whose root part has no Content-Type`() throws {
                let raw = "--b\r\n\r\nhello\r\n--b--\r\n"
                let boundary = try IETF.RFC.`2046`.Boundary("b")
                let coder = IETF.RFC.`2387`.Related.coder(boundary: boundary)

                var input = [Byte](utf8: raw)[...]
                #expect(throws: IETF.RFC.`2387`.Related.Error.missingRootType) {
                    _ = try coder.parse(&input)
                }
                #expect(input.count == raw.utf8.count)
            }

            @Test
            func `Coder rejects a body delimited by a different boundary`() throws {
                let raw = "--other\r\nContent-Type: text/html\r\n\r\nhello\r\n--other--\r\n"
                let boundary = try IETF.RFC.`2046`.Boundary("b")
                let coder = IETF.RFC.`2387`.Related.coder(boundary: boundary)

                var input = [Byte](utf8: raw)[...]
                #expect(throws: IETF.RFC.`2387`.Related.Error.multipartError(.emptyParts)) {
                    _ = try coder.parse(&input)
                }
            }
        }
    }
#endif
