public import Byte
public import IETF_RFC_2045
public import IETF_RFC_2046
public import IETF_RFC_5322

extension IETF.RFC.`2387` {

    @frozen public struct Related: Sendable, Hashable {

        public let multipart: IETF.RFC.`2046`.Multipart

        public let rootType: IETF.RFC.`2045`.ContentType

        public let start: IETF.RFC.`5322`.Message.ID?

        public let startInfo: String?

        package init(
            __unchecked: Void,
            multipart: IETF.RFC.`2046`.Multipart,
            rootType: IETF.RFC.`2045`.ContentType,
            start: IETF.RFC.`5322`.Message.ID?,
            startInfo: String?
        ) {
            self.multipart = multipart
            self.rootType = rootType
            self.start = start
            self.startInfo = startInfo
        }

        public init(
            rootPart: IETF.RFC.`2046`.BodyPart,
            relatedParts: [IETF.RFC.`2046`.BodyPart],
            boundary: IETF.RFC.`2046`.Boundary,
            start: IETF.RFC.`5322`.Message.ID? = nil,
            startInfo: String? = nil
        ) throws(Error) {
            let allParts = [rootPart] + relatedParts

            guard let rootType = rootPart.contentType else {
                throw Error.missingRootType
            }

            try Self.validate(start: start, rootPart: rootPart)

            var parameters: [IETF.RFC.`2045`.Parameter.Name: String] = [:]

            parameters[.type] = Self.typeParameterValue(for: rootType)
            if let start {

                parameters[.start] = start.description
            }
            if let startInfo {
                parameters[.startInfo] = startInfo
            }

            let multipart: IETF.RFC.`2046`.Multipart
            do throws(IETF.RFC.`2046`.Multipart.Error) {
                multipart = try IETF.RFC.`2046`.Multipart(
                    subtype: .related,
                    parts: allParts,
                    boundary: boundary,
                    additionalParameters: parameters
                )
            } catch {
                throw Error.multipartError(error)
            }

            self.init(
                __unchecked: (),
                multipart: multipart,
                rootType: rootType,
                start: start,
                startInfo: startInfo
            )
        }
    }
}

extension IETF.RFC.`2387`.Related {

    static func typeParameterValue(for contentType: IETF.RFC.`2045`.ContentType) -> String {
        "\(contentType.type)/\(contentType.subtype)"
    }
}

extension IETF.RFC.`2387`.Related {

    package static func validate(
        start: IETF.RFC.`5322`.Message.ID?,
        rootPart: IETF.RFC.`2046`.BodyPart
    ) throws(Error) {
        if let start, rootPart.contentID != start {
            throw Error.startNotFound(start)
        }
    }

    package static func inconsistency(
        multipart: IETF.RFC.`2046`.Multipart,
        rootType: IETF.RFC.`2045`.ContentType,
        start: IETF.RFC.`5322`.Message.ID?,
        startInfo: String?
    ) -> String? {
        guard multipart.subtype == .related else {
            return "multipart subtype is \(multipart.subtype), not related"
        }
        guard let rootPart = multipart.parts.first else {
            return Error.emptyParts.description
        }
        guard rootPart.contentType == rootType else {
            return "rootType does not match the root part's Content-Type"
        }
        do throws(Error) {
            try validate(start: start, rootPart: rootPart)
        } catch {
            return error.description
        }
        guard multipart.additionalParameters[.type] == typeParameterValue(for: rootType) else {
            return "type parameter does not describe rootType"
        }
        guard multipart.additionalParameters[.start] == start?.description else {
            return "start parameter does not match start"
        }
        guard multipart.additionalParameters[.startInfo] == startInfo else {
            return "start-info parameter does not match startInfo"
        }
        return nil
    }
}

extension IETF.RFC.`2046`.BodyPart {

    public var contentID: IETF.RFC.`5322`.Message.ID? {
        guard
            let header = headers.custom.first(where: { $0.name == IETF.RFC.`5322`.Header.Name.contentId })
        else { return nil }
        do throws(IETF.RFC.`5322`.Message.ID.Error) {
            return try IETF.RFC.`5322`.Message.ID(header.value.description)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`2387`.Related {

    public static func inline(
        contentID: IETF.RFC.`5322`.Message.ID,
        contentType: IETF.RFC.`2045`.ContentType,
        transferEncoding: IETF.RFC.`2045`.ContentTransferEncoding = .base64,
        content: [Byte]
    ) throws(IETF.RFC.`5322`.Header.Value.Error) -> IETF.RFC.`2046`.BodyPart {
        var headers = IETF.RFC.`2046`.BodyPart.Headers()
        headers.contentType = contentType
        headers.contentTransferEncoding = transferEncoding

        headers.custom.append(
            IETF.RFC.`5322`.Header(
                name: .contentId,
                value: try IETF.RFC.`5322`.Header.Value(contentID.description)
            )
        )

        return IETF.RFC.`2046`.BodyPart(
            headers: headers,
            content: IETF.RFC.`2046`.BodyPart.Content(content)
        )
    }

    public static func multipart(
        rootPart: IETF.RFC.`2046`.BodyPart,
        relatedParts: [IETF.RFC.`2046`.BodyPart],
        boundary: IETF.RFC.`2046`.Boundary,
        start: IETF.RFC.`5322`.Message.ID? = nil
    ) throws(Error) -> IETF.RFC.`2046`.Multipart {
        try Self(
            rootPart: rootPart,
            relatedParts: relatedParts,
            boundary: boundary,
            start: start
        ).multipart
    }
}

extension IETF.RFC.`2045`.Parameter.Name {

    public static let type = Self(__unchecked: (), rawValue: "type")

    public static let start = Self(__unchecked: (), rawValue: "start")

    public static let startInfo = Self(__unchecked: (), rawValue: "start-info")
}

extension IETF.RFC.`2387`.Related {

    public var contentType: IETF.RFC.`2045`.ContentType {
        get throws(Error) {
            do throws(IETF.RFC.`2046`.Multipart.Error) {
                return try multipart.contentType
            } catch {
                throw Error.multipartError(error)
            }
        }
    }

    public var parts: [IETF.RFC.`2046`.BodyPart] {
        multipart.parts
    }

    public var boundary: IETF.RFC.`2046`.Boundary {
        multipart.boundary
    }

    public var rootPart: IETF.RFC.`2046`.BodyPart? {
        multipart.parts.first
    }
}
