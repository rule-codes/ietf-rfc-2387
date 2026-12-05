public import IETF_RFC_2387
import IETF_RFC_2045
import IETF_RFC_2045_Foundation_Integration
import IETF_RFC_2046
import IETF_RFC_2046_Foundation_Integration
import IETF_RFC_5322
import IETF_RFC_5322_Foundation_Integration

extension IETF.RFC.`2387`.Related: Encodable, Decodable {

    private enum CodingKeys: String, CodingKey {
        case multipart
        case rootType
        case start
        case startInfo
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let multipart = try container.decode(IETF.RFC.`2046`.Multipart.self, forKey: .multipart)
        let rootType = try container.decode(IETF.RFC.`2045`.ContentType.self, forKey: .rootType)
        let start = try container.decodeIfPresent(IETF.RFC.`5322`.Message.ID.self, forKey: .start)
        let startInfo = try container.decodeIfPresent(String.self, forKey: .startInfo)
        if let inconsistency = Self.inconsistency(
            multipart: multipart,
            rootType: rootType,
            start: start,
            startInfo: startInfo
        ) {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: container.codingPath,
                    debugDescription: inconsistency
                )
            )
        }
        self.init(
            __unchecked: (),
            multipart: multipart,
            rootType: rootType,
            start: start,
            startInfo: startInfo
        )
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(multipart, forKey: .multipart)
        try container.encode(rootType, forKey: .rootType)
        try container.encodeIfPresent(start, forKey: .start)
        try container.encodeIfPresent(startInfo, forKey: .startInfo)
    }
}
