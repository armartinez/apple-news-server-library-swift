# Apple News Server Swift Library
The Swift server library for the [Apple News API](https://developer.apple.com/documentation/applenewsapi).

## Table of Contents
1. [Installation](#installation)
2. [Documentation](#documentation)
3. [Usage](#usage)
4. [Support](#support)

## Installation

### Requirements

- Swift 6

### Swift Package Manager
Add the following dependency
```swift
.package(url: "https://github.com/armartinez/apple-news-server-library-swift.git", .upToNextMinor(from: "1.0.0")),
```

Then add the `AppleNewsServerLibrary` product to your target
```swift
.product(name: "AppleNewsServerLibrary", package: "apple-news-server-library-swift"),
```

## Documentation

[Apple News API](https://developer.apple.com/documentation/applenewsapi)

### Obtaining an API key from News Publisher

To use the Apple News API, an API key and secret from News Publisher are required. Sign in to [News Publisher](https://www.icloud.com/newspublisher), select your channel, and open the channel's settings to create an API key. See [About the Apple News Security Model](https://developer.apple.com/documentation/applenews/about-the-apple-news-security-model).

## Usage

### API Usage

```swift
import AppleNewsServerLibrary

let apiKey = "your-api-key-id"
let apiSecret = "your-api-secret"
let channelId = "your-channel-id"

// try! used for example purposes only
let client = try! AppleNewsServerAPIClient(apiKey: apiKey, apiSecret: apiSecret)

let response = await client.readChannelInformation(channelId: channelId)
switch response {
case .success(let response):
    print(response.channel.name)
case .failure(let failure):
    print(failure.statusCode)
    print(failure.errorMessage)
    print(failure.causedBy)
}
```

### Searching Articles

```swift
import AppleNewsServerLibrary
import Foundation

let client = try! AppleNewsServerAPIClient(apiKey: apiKey, apiSecret: apiSecret)

let response = await client.searchArticlesInChannel(channelId: channelId, fromDate: Date(timeIntervalSinceNow: -7 * 24 * 60 * 60))
if case .success(let response) = response {
    for article in response.articles {
        print(article.title, article.state)
    }
}
```

### Sections

```swift
import AppleNewsServerLibrary

let client = try! AppleNewsServerAPIClient(apiKey: apiKey, apiSecret: apiSecret)

if case .success(let response) = await client.listAllSections(channelId: channelId) {
    for section in response.sections {
        print(section.name, section.isDefault)
    }
}
```

## Support

Please see [CONTRIBUTING.md](CONTRIBUTING.md) for how to report bugs and suggest improvements.

## License

This project is licensed under the MIT License. See [LICENSE.txt](LICENSE.txt).

---

Apple and Apple News are trademarks of Apple Inc.
