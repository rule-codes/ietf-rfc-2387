import Byte
import Foundation
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_2387
import IETF_RFC_5322
import IETF_RFC_6838
import Testing

enum `RFC 2387 Tests` {}

extension `RFC 2387 Tests` {
    @Suite
    struct `Related - Building multipart/related` {

        @Test
        func `Creating multipart/related with HTML and inline image`() throws {
            let htmlPart = IETF.RFC.`2046`.BodyPart(
                contentType: .textHTMLUTF8,
                text: "<img src='cid:logo@example.com'>"
            )

            let imagePart = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("logo@example.com"),
                contentType: .imagePNG,
                content: [Byte](utf8: "PNG")
            )

            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_\(UUID().uuidString)")
            let related = try IETF.RFC.`2387`.Related.multipart(
                rootPart: htmlPart,
                relatedParts: [imagePart],
                boundary: boundary
            )

            #expect(related.subtype == .related)
            #expect(related.parts.count == 2)
        }

        @Test
        func `Multipart/related with root type parameter`() throws {
            let htmlPart = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Test</p>")

            let imagePart = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("img@example.com"),
                contentType: .imageJPEG,
                content: []
            )

            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_\(UUID().uuidString)")
            let related = try IETF.RFC.`2387`.Related.multipart(
                rootPart: htmlPart,
                relatedParts: [imagePart],
                boundary: boundary
            )

            #expect(related.subtype == .related)
            #expect(related.parts.count == 2)
            #expect(related.additionalParameters[.type] == "text/html")
        }

        @Test
        func `Multipart/related with start Content-ID parameter`() throws {
            let htmlPart = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("root@example.com"),
                contentType: .textHTMLUTF8,
                content: [Byte](utf8: "<html><body>Test</body></html>")
            )

            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_\(UUID().uuidString)")
            let related = try IETF.RFC.`2387`.Related.multipart(
                rootPart: htmlPart,
                relatedParts: [],
                boundary: boundary,
                start: try IETF.RFC.`5322`.Message.ID("root@example.com")
            )

            #expect(related.subtype == .related)
            #expect(related.parts.count == 1)
        }

        @Test
        func `Multipart/related with custom boundary`() throws {
            let htmlPart = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Content</p>")

            let customBoundary = try IETF.RFC.`2046`.Boundary("CustomBoundary123")
            let related = try IETF.RFC.`2387`.Related.multipart(
                rootPart: htmlPart,
                relatedParts: [],
                boundary: customBoundary
            )

            #expect(related.boundary == customBoundary)
        }

        @Test
        func `Multiple inline images in multipart/related`() throws {
            let htmlContent = """
                <html>
                    <img src="cid:logo@example.com">
                    <img src="cid:banner@example.com">
                </html>
                """
            let htmlPart = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: htmlContent)

            let logoPart = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("logo@example.com"),
                contentType: .imagePNG,
                content: [Byte](utf8: "logo")
            )

            let bannerPart = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("banner@example.com"),
                contentType: .imageJPEG,
                content: [Byte](utf8: "banner")
            )

            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_\(UUID().uuidString)")
            let related = try IETF.RFC.`2387`.Related.multipart(
                rootPart: htmlPart,
                relatedParts: [logoPart, bannerPart],
                boundary: boundary
            )

            #expect(related.parts.count == 3)
            #expect(IETF.RFC.`2387`.Related.contentID(of: related.parts[1]) == (try IETF.RFC.`5322`.Message.ID("logo@example.com")))
            #expect(IETF.RFC.`2387`.Related.contentID(of: related.parts[2]) == (try IETF.RFC.`5322`.Message.ID("banner@example.com")))
        }

        @Test
        func `a related message without parts is refused`() throws {
            let boundary = try IETF.RFC.`2046`.Boundary("b")
            #expect(throws: IETF.RFC.`2387`.Related.Error.emptyParts) {
                try IETF.RFC.`2387`.Related(parts: [], boundary: boundary)
            }
        }

        @Test
        func `a start-info that no parameter can hold is refused with its value`() throws {
            let root = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Test</p>")
            let boundary = try IETF.RFC.`2046`.Boundary("b")
            #expect(
                throws: IETF.RFC.`2387`.Related.Error.multipartError(.invalidParameterValue(name: "start-info", value: "-o \"ps\""))
            ) {
                try IETF.RFC.`2387`.Related(rootPart: root, relatedParts: [], boundary: boundary, startInfo: "-o \"ps\"")
            }
        }

        @Test
        func `each error says what is wrong`() throws {
            typealias Error = IETF.RFC.`2387`.Related.Error
            #expect(Error.emptyParts.description == "Multipart/related must have at least one body part")
            #expect(Error.missingRootType.description == "Root part must have a Content-Type header")
            #expect(
                Error.startNotFound(try IETF.RFC.`5322`.Message.ID("root@example.com")).description
                    == "Start Content-ID '<root@example.com>' not found in any body part"
            )
            #expect(Error.multipartError(.emptyParts).description == "Multipart error: \(IETF.RFC.`2046`.Multipart.Error.emptyParts)")
        }

        @Test
        func `Creating Related struct directly`() throws {
            let htmlPart = IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Test</p>")

            let boundary = try IETF.RFC.`2046`.Boundary("----=_Part_\(UUID().uuidString)")
            let related = try IETF.RFC.`2387`.Related(
                rootPart: htmlPart,
                relatedParts: [],
                boundary: boundary
            )

            #expect(related.rootType.type.rawValue == "text")
            #expect(related.rootType.subtype.rawValue == "html")
            #expect(related.parts.count == 1)
        }
    }
}

extension `RFC 2387 Tests` {
    @Suite
    struct `Related - Content-ID` {

        @Test
        func `Using inline convenience method`() throws {
            let imagePart = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("logo@example.com"),
                contentType: .imagePNG,
                content: [Byte](utf8: "JPG")
            )

            #expect(IETF.RFC.`2387`.Related.contentID(of: imagePart) == (try IETF.RFC.`5322`.Message.ID("logo@example.com")))
            #expect(imagePart.contentType?.type.rawValue == "image")
            #expect(imagePart.contentType?.subtype.rawValue == "png")
        }

        @Test
        func `Content-ID accessor returns the typed Content-ID`() throws {
            let imagePart = try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID("test@example.com"),
                contentType: .imageGIF,
                content: []
            )

            #expect(IETF.RFC.`2387`.Related.contentID(of: imagePart) == (try IETF.RFC.`5322`.Message.ID("test@example.com")))
        }

        @Test
        func `a Content-ID that is no message identifier is no Content-ID`() throws {
            var headers = IETF.RFC.`2046`.BodyPart.Headers()
            headers.contentType = .imagePNG
            headers.custom.append(
                IETF.RFC.`5322`.Header(name: .contentId, value: try IETF.RFC.`5322`.Header.Value("no identifier"))
            )
            let part = IETF.RFC.`2046`.BodyPart(headers: headers, content: IETF.RFC.`2046`.BodyPart.Content([Byte](utf8: "PNG")))

            #expect(IETF.RFC.`2387`.Related.contentID(of: part) == nil)
        }

        @Test
        func `Content-ID is the RFC 5322 message identifier`() throws {
            let contentID = try IETF.RFC.`5322`.Message.ID("test@example.com")

            #expect(contentID.description == "<test@example.com>")
        }
    }
}

extension `RFC 2387 Tests` {
    @Suite
    struct `Related - start names the root part` {

        static func root(id: String?) throws -> IETF.RFC.`2046`.BodyPart {
            guard let id else {
                return IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Root</p>")
            }
            return try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID(id),
                contentType: .textHTMLUTF8,
                content: [Byte](utf8: "<p>Root</p>")
            )
        }

        static func image(id: String) throws -> IETF.RFC.`2046`.BodyPart {
            try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID(id),
                contentType: .imagePNG,
                content: [Byte](utf8: "PNG")
            )
        }

        @Test
        func `start equal to the root Content-ID is accepted`() throws {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: try Self.root(id: "root@example.com"),
                relatedParts: [try Self.image(id: "logo@example.com")],
                boundary: try IETF.RFC.`2046`.Boundary("b"),
                start: try IETF.RFC.`5322`.Message.ID("root@example.com")
            )
            #expect(related.start == (try IETF.RFC.`5322`.Message.ID("root@example.com")))
            #expect(related.rootPart.flatMap(IETF.RFC.`2387`.Related.contentID(of:)) == related.start)
        }

        @Test
        func `absent start accepts a root without a Content-ID`() throws {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: try Self.root(id: nil),
                relatedParts: [try Self.image(id: "logo@example.com")],
                boundary: try IETF.RFC.`2046`.Boundary("b")
            )
            #expect(related.start == nil)
            #expect(related.parts.count == 2)
        }

        @Test
        func `start with a root that has no Content-ID is refused`() throws {
            let start = try IETF.RFC.`5322`.Message.ID("root@example.com")
            #expect(throws: IETF.RFC.`2387`.Related.Error.startNotFound(start)) {
                try IETF.RFC.`2387`.Related(
                    rootPart: try Self.root(id: nil),
                    relatedParts: [],
                    boundary: try IETF.RFC.`2046`.Boundary("b"),
                    start: start
                )
            }
        }

        @Test
        func `start different from the root Content-ID is refused`() throws {
            let start = try IETF.RFC.`5322`.Message.ID("other@example.com")
            #expect(throws: IETF.RFC.`2387`.Related.Error.startNotFound(start)) {
                try IETF.RFC.`2387`.Related(
                    rootPart: try Self.root(id: "root@example.com"),
                    relatedParts: [],
                    boundary: try IETF.RFC.`2046`.Boundary("b"),
                    start: start
                )
            }
        }

        @Test
        func `start naming only a related part is refused`() throws {
            let start = try IETF.RFC.`5322`.Message.ID("logo@example.com")
            #expect(throws: IETF.RFC.`2387`.Related.Error.startNotFound(start)) {
                try IETF.RFC.`2387`.Related(
                    rootPart: try Self.root(id: "root@example.com"),
                    relatedParts: [try Self.image(id: "logo@example.com")],
                    boundary: try IETF.RFC.`2046`.Boundary("b"),
                    start: start
                )
            }
        }
    }
}

extension `RFC 2387 Tests` {
    @Suite
    struct `Related - raw multipart helper start validation` {

        static func part(id: String?) throws -> IETF.RFC.`2046`.BodyPart {
            guard let id else {
                return IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Root</p>")
            }
            return try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID(id),
                contentType: .textHTMLUTF8,
                content: [Byte](utf8: "<p>Root</p>")
            )
        }

        static func image(id: String) throws -> IETF.RFC.`2046`.BodyPart {
            try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID(id),
                contentType: .imagePNG,
                content: [Byte](utf8: "PNG")
            )
        }

        @Test
        func `a start equal to the root Content-ID is accepted and written`() throws {
            let multipart = try IETF.RFC.`2387`.Related.multipart(
                rootPart: try Self.part(id: "root@example.com"),
                relatedParts: [try Self.image(id: "logo@example.com")],
                boundary: try IETF.RFC.`2046`.Boundary("b"),
                start: try IETF.RFC.`5322`.Message.ID("root@example.com")
            )
            #expect(multipart.additionalParameters[.start] == "<root@example.com>")
            #expect(multipart.parts.count == 2)
        }

        @Test
        func `an absent start accepts a root without a Content-ID`() throws {
            let multipart = try IETF.RFC.`2387`.Related.multipart(
                rootPart: try Self.part(id: nil),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("b")
            )
            #expect(multipart.additionalParameters[.start] == nil)
        }

        @Test
        func `a start different from the root Content-ID throws startNotFound`() throws {
            #expect(throws: IETF.RFC.`2387`.Related.Error.startNotFound(try IETF.RFC.`5322`.Message.ID("other@example.com"))) {
                try IETF.RFC.`2387`.Related.multipart(
                    rootPart: try Self.part(id: "root@example.com"),
                    relatedParts: [],
                    boundary: try IETF.RFC.`2046`.Boundary("b"),
                    start: try IETF.RFC.`5322`.Message.ID("other@example.com")
                )
            }
        }

        @Test
        func `a start with a root that has no Content-ID throws startNotFound`() throws {
            #expect(throws: IETF.RFC.`2387`.Related.Error.startNotFound(try IETF.RFC.`5322`.Message.ID("root@example.com"))) {
                try IETF.RFC.`2387`.Related.multipart(
                    rootPart: try Self.part(id: nil),
                    relatedParts: [],
                    boundary: try IETF.RFC.`2046`.Boundary("b"),
                    start: try IETF.RFC.`5322`.Message.ID("root@example.com")
                )
            }
        }

        @Test
        func `a start naming only a related part throws startNotFound`() throws {
            #expect(throws: IETF.RFC.`2387`.Related.Error.startNotFound(try IETF.RFC.`5322`.Message.ID("logo@example.com"))) {
                try IETF.RFC.`2387`.Related.multipart(
                    rootPart: try Self.part(id: "root@example.com"),
                    relatedParts: [try Self.image(id: "logo@example.com")],
                    boundary: try IETF.RFC.`2046`.Boundary("b"),
                    start: try IETF.RFC.`5322`.Message.ID("logo@example.com")
                )
            }
        }

        @Test
        func `a root without a Content-Type throws missingRootType`() throws {
            var headers = IETF.RFC.`2046`.BodyPart.Headers()
            headers.contentTransferEncoding = .base64
            let root = IETF.RFC.`2046`.BodyPart(headers: headers, content: IETF.RFC.`2046`.BodyPart.Content([Byte](utf8: "x")))
            #expect(throws: IETF.RFC.`2387`.Related.Error.missingRootType) {
                try IETF.RFC.`2387`.Related.multipart(
                    rootPart: root,
                    relatedParts: [],
                    boundary: try IETF.RFC.`2046`.Boundary("b")
                )
            }
        }

        @Test
        func `the type parameter is the root's Content-Type without its parameters`() throws {
            let multipart = try IETF.RFC.`2387`.Related.multipart(
                rootPart: try Self.part(id: nil),
                relatedParts: [try Self.image(id: "logo@example.com")],
                boundary: try IETF.RFC.`2046`.Boundary("b")
            )
            #expect(multipart.additionalParameters[.type] == "text/html")
        }
    }
}

extension `RFC 2387 Tests` {
    @Suite
    struct `RFC 2387 Content Type Tests` {
        @Test
        func `the content type of a related message is multipart related`() throws {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Root</p>"),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("b")
            )
            let contentType = try related.contentType
            #expect(contentType.type.rawValue == "multipart")
            #expect(contentType.subtype.rawValue == "related")
        }
    }
}
