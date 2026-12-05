#if Coder
    public import Binary
    public import Byte
    public import IETF_RFC_2387
    import IETF_RFC_2046

    extension IETF.RFC.`2387`.Related: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ related: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`2046`.Multipart.serialize(related.multipart, into: &buffer)
        }
    }

    extension [Byte] {

        public init(_ related: IETF.RFC.`2387`.Related) {
            self = []
            IETF.RFC.`2387`.Related.serialize(related, into: &self)
        }
    }
#endif
