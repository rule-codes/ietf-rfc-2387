#if Coder
    public import Byte
    public import Coder
    public import Cursor
    public import IETF_RFC_2046
    public import IETF_RFC_2387
    import Binary
    import Parser
    import Serializer

    extension IETF.RFC.`2387`.Related {
        @frozen
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {
            public let boundary: IETF.RFC.`2046`.Boundary

            public init(boundary: IETF.RFC.`2046`.Boundary) {
                self.boundary = boundary
            }
        }

        public static func coder(
            boundary: IETF.RFC.`2046`.Boundary
        ) -> Coder<ArraySlice<Byte>, [Byte]> {
            .init(boundary: boundary)
        }
    }

    extension IETF.RFC.`2387`.Related.Coder {
        public typealias Output = IETF.RFC.`2387`.Related

        public typealias Failure = IETF.RFC.`2387`.Related.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let multipartCoder = IETF.RFC.`2046`.Multipart.Coder<Input, Buffer>(
                boundary: boundary,
                subtype: .related
            )

            let multipart: IETF.RFC.`2046`.Multipart
            do throws(IETF.RFC.`2046`.Multipart.Error) {
                multipart = try multipartCoder.parse(&input)
            } catch {
                throw Failure.multipartError(error)
            }

            guard let rootPart = multipart.parts.first else {
                input.seek(to: start)
                throw Failure.emptyParts
            }

            do throws(Failure) {
                return try IETF.RFC.`2387`.Related(
                    rootPart: rootPart,
                    relatedParts: Array(multipart.parts.dropFirst()),
                    boundary: multipart.boundary
                )
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(
            _ output: Output,
            into buffer: inout Buffer
        ) throws(Failure) {
            IETF.RFC.`2046`.Multipart.serialize(output.multipart, into: &buffer)
        }
    }
#endif
