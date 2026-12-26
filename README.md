# ietf-rfc-2387

Use this package when you build or read a multipart/related body, such as an HTML email whose images are attached and referenced by Content-ID.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-2387", branch: "main")`
- `.product(name: "IETF RFC 2387", package: "ietf-rfc-2387")`
- `.product(name: "IETF RFC 2387 Foundation Integration", package: "ietf-rfc-2387")`
- `.product(name: "IETF RFC 2387 Coder", package: "ietf-rfc-2387")`, which needs `traits: ["Coder"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 2387` (library)
- `IETF RFC 2387 Foundation Integration` (library)
- `IETF RFC 2387 Coder` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_2387

- `IETF.RFC.2387` (enum)
- `IETF.RFC.2387.Related` (struct)
- `IETF.RFC.2387.Related.Error` (enum)

### IETF_RFC_2387_Coder

- `IETF.RFC.2387.Related.Coder` (struct)
- `IETF.RFC.2387.Related.Coder.Failure` (typealias)
- `IETF.RFC.2387.Related.Coder.Output` (typealias)
