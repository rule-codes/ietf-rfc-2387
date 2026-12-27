import Byte
import Foundation
import IETF_RFC_2045
import IETF_RFC_2046
import IETF_RFC_2387
import IETF_RFC_2387_Foundation_Integration
import IETF_RFC_5322
import Testing

enum `Related Codable Tests` {}

extension `Related Codable Tests` {
    @Suite
    struct `Related - Codable` {

        struct Shape: Decodable {

            struct RootType: Decodable {
                let type: String
                let subtype: String
            }

            let rootType: RootType
            let start: String?
            let startInfo: String?
        }

        static func root(id: String) throws -> IETF.RFC.`2046`.BodyPart {
            try IETF.RFC.`2387`.Related.inline(
                contentID: try IETF.RFC.`5322`.Message.ID(id),
                contentType: .textHTMLUTF8,
                content: [Byte](utf8: "<p>Hello</p>")
            )
        }

        static func encodedObject(
            _ mutate: (inout [String: Any]) -> Void
        ) throws -> Data {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: try root(id: "root@example.com"),
                relatedParts: [
                    try IETF.RFC.`2387`.Related.inline(
                        contentID: try IETF.RFC.`5322`.Message.ID("logo@example.com"),
                        contentType: .imagePNG,
                        content: [Byte](utf8: "PNG")
                    )
                ],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary"),
                start: try IETF.RFC.`5322`.Message.ID("root@example.com"),
                startInfo: "-o ps"
            )
            var object = try #require(
                try JSONSerialization.jsonObject(with: try JSONEncoder().encode(related)) as? [String: Any]
            )
            mutate(&object)
            return try JSONSerialization.data(withJSONObject: object)
        }

        @Test
        func `Decoding the unmodified encoding of a rooted value succeeds`() throws {
            let decoded = try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: try Self.encodedObject { _ in })
            #expect(decoded.start == (try IETF.RFC.`5322`.Message.ID("root@example.com")))
            #expect(decoded.parts.count == 2)
        }

        @Test
        func `Decoding a non-related multipart subtype throws`() throws {
            let data = try Self.encodedObject { object in
                guard var multipart = object["multipart"] as? [String: Any] else {
                    preconditionFailure("encoded object has no multipart dictionary")
                }
                multipart["subtype"] = "mixed"
                object["multipart"] = multipart
            }
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: data)
            }
        }

        @Test
        func `Decoding a root type that contradicts the root part throws`() throws {
            let data = try Self.encodedObject { object in
                guard var rootType = object["rootType"] as? [String: Any] else {
                    preconditionFailure("encoded object has no rootType dictionary")
                }
                rootType["subtype"] = "plain"
                object["rootType"] = rootType
            }
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: data)
            }
        }

        @Test
        func `Decoding a start that names only a related part throws`() throws {
            let data = try Self.encodedObject { object in
                object["start"] = "<logo@example.com>"
            }
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: data)
            }
        }

        static func refusal(replacing text: String, with other: String) throws -> String? {
            let json = String(decoding: try encodedObject { _ in }, as: UTF8.self)
            let corrupted = json.replacingOccurrences(of: text, with: other)
            #expect(corrupted != json)
            do {
                _ = try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: Data(corrupted.utf8))
                return nil
            } catch DecodingError.dataCorrupted(let context) {
                return context.debugDescription
            }
        }

        @Test
        func `Decoding a type parameter that does not name the root type throws`() throws {
            #expect(
                try Self.refusal(replacing: #""text\/html""#, with: #""text\/plain""#)
                    == "type parameter does not describe rootType"
            )
        }

        @Test
        func `Decoding a start that names a related part throws, also where its parameter agrees`() throws {
            let data = try Self.encodedObject { object in
                object["start"] = "<logo@example.com>"
                var multipart = object["multipart"] as? [String: Any]
                var parameters = multipart?["additionalParameters"] as? [String: Any]
                parameters?["start"] = "<logo@example.com>"
                multipart?["additionalParameters"] = parameters
                object["multipart"] = multipart
            }
            #expect {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: data)
            } throws: { error in
                guard case DecodingError.dataCorrupted(let context) = error else { return false }
                return context.debugDescription == "Start Content-ID '<logo@example.com>' not found in any body part"
            }
        }

        @Test
        func `Decoding without start while the start parameter remains throws`() throws {
            let data = try Self.encodedObject { object in
                object["start"] = nil
            }
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: data)
            }
        }

        @Test
        func `Decoding a start-info that contradicts the parameter throws`() throws {
            let data = try Self.encodedObject { object in
                object["startInfo"] = "-o other"
            }
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: data)
            }
        }

        @Test
        func `Round-trip preserves start and start-info`() throws {
            let original = try IETF.RFC.`2387`.Related(
                rootPart: try Self.root(id: "root@example.com"),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary"),
                start: try IETF.RFC.`5322`.Message.ID("root@example.com"),
                startInfo: "-o ps"
            )

            let decoded = try JSONDecoder().decode(
                IETF.RFC.`2387`.Related.self,
                from: try JSONEncoder().encode(original)
            )

            #expect(decoded == original)
            #expect(decoded.start == (try IETF.RFC.`5322`.Message.ID("root@example.com")))
            #expect(decoded.startInfo == "-o ps")
            #expect(decoded.boundary == original.boundary)
        }

        @Test
        func `Round-trip without start keeps optionals absent`() throws {
            let original = try IETF.RFC.`2387`.Related(
                rootPart: IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Hello</p>"),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary")
            )

            let decoded = try JSONDecoder().decode(
                IETF.RFC.`2387`.Related.self,
                from: try JSONEncoder().encode(original)
            )

            #expect(decoded == original)
            #expect(decoded.start == nil)
            #expect(decoded.startInfo == nil)
        }

        @Test
        func `Round-trip preserves inline related parts`() throws {
            let original = try IETF.RFC.`2387`.Related(
                rootPart: IETF.RFC.`2046`.BodyPart(
                    contentType: .textHTMLUTF8,
                    text: "<img src='cid:logo@example.com'>"
                ),
                relatedParts: [
                    try IETF.RFC.`2387`.Related.inline(
                        contentID: try IETF.RFC.`5322`.Message.ID("logo@example.com"),
                        contentType: .imagePNG,
                        content: [Byte](utf8: "PNG")
                    )
                ],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary")
            )

            let decoded = try JSONDecoder().decode(
                IETF.RFC.`2387`.Related.self,
                from: try JSONEncoder().encode(original)
            )

            #expect(decoded == original)
            #expect(decoded.parts.count == 2)
            #expect(IETF.RFC.`2387`.Related.contentID(of: decoded.parts[1]) == (try IETF.RFC.`5322`.Message.ID("logo@example.com")))
            #expect(decoded.multipart.subtype == .related)
        }

        @Test
        func `Encoding writes root type, start and start-info fields`() throws {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: try Self.root(id: "root@example.com"),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary"),
                start: try IETF.RFC.`5322`.Message.ID("root@example.com"),
                startInfo: "-o ps"
            )

            let shape = try JSONDecoder().decode(Shape.self, from: try JSONEncoder().encode(related))

            #expect(shape.rootType.type == "text")
            #expect(shape.rootType.subtype == "html")
            #expect(shape.start == "<root@example.com>")
            #expect(shape.startInfo == "-o ps")
        }

        @Test
        func `Encoding omits absent start and start-info`() throws {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Hello</p>"),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary")
            )

            let shape = try JSONDecoder().decode(Shape.self, from: try JSONEncoder().encode(related))

            #expect(shape.start == nil)
            #expect(shape.startInfo == nil)
        }

        @Test
        func `Decoding a start without an at sign throws`() throws {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: try Self.root(id: "root@example.com"),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary"),
                start: try IETF.RFC.`5322`.Message.ID("root@example.com")
            )
            let json = String(decoding: try JSONEncoder().encode(related), as: UTF8.self)
            let corrupted = json.replacingOccurrences(of: "<root@example.com>", with: "root-example")

            #expect(corrupted != json)
            #expect(throws: IETF.RFC.`5322`.Message.ID.Error.missingAtSign("root-example")) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: Data(corrupted.utf8))
            }
        }

        @Test
        func `Decoding without a root type throws`() throws {
            let related = try IETF.RFC.`2387`.Related(
                rootPart: IETF.RFC.`2046`.BodyPart(contentType: .textHTMLUTF8, text: "<p>Hello</p>"),
                relatedParts: [],
                boundary: try IETF.RFC.`2046`.Boundary("----=_Test_Boundary")
            )
            let json = String(decoding: try JSONEncoder().encode(related), as: UTF8.self)
            let corrupted = json.replacingOccurrences(of: "\"rootType\"", with: "\"rootKind\"")

            #expect(corrupted != json)
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: Data(corrupted.utf8))
            }
        }

        @Test
        func `Decoding an empty object throws`() {
            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`2387`.Related.self, from: Data("{}".utf8))
            }
        }
    }
}
