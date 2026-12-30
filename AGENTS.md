# AGENTS.md

Instructions for coding agents working in this repository.

## Formatting

Format and lint with swift-format, using the `.swift-format` at the root of the repository:

1. `swift format -i <changed files>`
2. `swift format lint --strict <changed files>`, and fix every finding.

## Layout

| Path | Contents |
|---|---|
| `Sources/AppleNewsServerLibrary/AppleNewsServerAPIClient.swift` | The `AppleNewsServerAPIClient` actor, in this order: request plumbing, signing, then one method per endpoint |
| `Sources/AppleNewsServerLibrary/APIResult.swift`, `APIFailure.swift`, `APIError.swift` | The result of an API call, its failure, and the API's error codes |
| `Sources/AppleNewsServerLibrary/RequestPath.swift`, `MultipartFormData.swift`, `DataWrapper.swift` | Internal request helpers: the percent-encoded request path, the multipart/form-data body of the article endpoints, and the `data` envelope the API puts around request and response bodies |
| `Sources/AppleNewsServerLibrary/Models/` | One file per API model and client parameter type, flat, with no subfolders |
| `Sources/AppleNewsServerLibrary/Utility.swift` | Internal helpers, such as the shared JSON encoder and decoder |
| `Tests/AppleNewsServerLibraryTests/<Type>Tests.swift` | Swift Testing suites, one per type under test |
| `Tests/AppleNewsServerLibraryTests/TestingUtility.swift` | Shared test helpers |
| `Tests/AppleNewsServerLibraryTests/resources/models/` | JSON fixtures that the tests load with `TestingUtility.readFile(_:)` |

## Models

- One type per file, named after the type.
- Conform to `Decodable, Encodable, Hashable, Sendable`.
- Use `public var` stored properties.
- Give the type a `public init` that has a default for every optional parameter.
- Start the type's doc comment with the summary from the Apple News API documentation, then a link to its page: `///[Article](https://developer.apple.com/documentation/applenewsapi/article)`. Document every property with the documentation's description.
- Store a string or integer enum from the API as `rawX`, with a computed `x` property of the enum type. Add a second `@_disfavoredOverload` initializer that takes the raw value. That way values the library doesn't know about yet still decode.
- Declare `CodingKeys` explicitly and write `init(from:)` and `encode(to:)` by hand.
- Don't give a type a name that shadows a Swift or Foundation type (`Error`, `Data`, …).

## Client

- Each API call is a method on `AppleNewsServerAPIClient` that returns `APIResult<T>`. The method is named after the title of the endpoint's documentation page in lowerCamelCase, without articles: Search Articles in a Channel is `searchArticlesInChannel`. The doc comment ends with a link to the endpoint's documentation page.
- A failure is returned as `APIResult.failure(APIFailure)`, never thrown.
- Paths are `RequestPath` string interpolations, such as `"/articles/\(articleId)"`, which percent-encode each identifier and reject empty, `.` and `..` segments. A method without a body passes `let request: String? = nil` as its body.
- Requests go through `HTTPClient.shared`. Tests replace the network with `setExecuteRequestOverride(_:)`.
- Every request is signed in `makeAuthorizationHeader`: HMAC SHA-256 with the Base64-decoded API secret, over the method, the full URL, the date and, when there's a body, its Content-Type and the body itself.
- The version in `userAgent` matches the latest version in `CHANGELOG.md`. Only release pull requests change it (see Releases).

## Tests

- Use Swift Testing (`import Testing`, `@Test`, `#expect`).
- Client tests load a JSON response fixture, check the request inside the override closure, then check the decoded response and call `TestingUtility.confirmCodableInternallyConsistent(_:)` on it.

## Repository files

- `CHANGELOG.md` has a `## Version x.y.z` section for each release. Each entry is one line followed by the pull request link in brackets, with indented sub-items for breaking changes, each ending in "which is a breaking change". Only release pull requests change it (see Releases).
- `NOTICE.txt` credits each dependency with its copyright and license. Update it when you add or remove a dependency.
- `LICENSE.txt` is the MIT License.

## CI

- `.github/workflows/ci-prb.yml` runs `swift build`, `swift test` and the swift-format lint on Linux for each pull request and push to `main`.
- Pin actions to a commit SHA, with the version in a comment. Dependabot keeps them up to date.

## Releases

Pull requests for features and fixes don't touch `CHANGELOG.md` or the version. A release is its own pull request:

1. On a `release/vx.y.z` branch, in a pull request titled "Release vx.y.z":
   - Add the `## Version x.y.z` section to `CHANGELOG.md`, with an entry and the link for each pull request merged since the last release.
   - Set the version in the installation instructions of `README.md`.
   - Set the version in `userAgent` in `AppleNewsServerAPIClient.swift`.
2. After it's merged, publish a GitHub release tagged `vx.y.z`, whose notes are that version's section of `CHANGELOG.md` with each link shortened to `[#n]`.

## Before finishing a change

1. Format and lint the changed files (see Formatting).
2. `swift build`
3. `swift test`
4. In the pull request description, say when the change is a breaking change, so the release pull request can mark it.
