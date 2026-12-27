public import IETF_RFC_2046
public import IETF_RFC_5322

extension IETF.RFC.`2387`.Related {

    @frozen public enum Error: Swift::Error, Equatable {

        case emptyParts

        case missingRootType

        case startNotFound(IETF.RFC.`5322`.Message.ID)

        case multipartError(IETF.RFC.`2046`.Multipart.Error)
    }
}

extension IETF.RFC.`2387`.Related.Error {
    package static func wrapping<Value>(
        _ body: () throws(IETF.RFC.`2046`.Multipart.Error) -> Value
    ) throws(Self) -> Value {
        do throws(IETF.RFC.`2046`.Multipart.Error) {
            return try body()
        } catch {
            throw .multipartError(error)
        }
    }
}

extension IETF.RFC.`2387`.Related.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .emptyParts:
            return "Multipart/related must have at least one body part"

        case .missingRootType:
            return "Root part must have a Content-Type header"

        case .startNotFound(let id):
            return "Start Content-ID '\(id)' not found in any body part"

        case .multipartError(let error):
            return "Multipart error: \(error)"
        }
    }
}

extension IETF.RFC.`2387`.Related.Error: Swift.Hashable {}
