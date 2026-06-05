# MovieApp

An iOS app for browsing movies using the [TMDB API](https://www.themoviedb.org/documentation/api).

## Features

- Browse official movie genres
- Discover movies by genre with infinite scrolling
- View full movie details (overview, rating, runtime, cast genres)
- Watch YouTube trailers embedded in-app
- Read user reviews with infinite scrolling
- Proper error handling with retry support

## Architecture

VIPER — each screen is broken into:

| Layer | Responsibility |
|---|---|
| **View** | Display data, forward user actions to Presenter |
| **Interactor** | Business logic, API calls |
| **Presenter** | Transforms data for View, coordinates Interactor and Router |
| **Entity** | Plain data models |
| **Router** | Module creation and navigation |

```
Modules/
├── GenreList/
│   ├── View/
│   ├── Presenter/
│   ├── Interactor/
│   └── Router/
├── MovieList/
└── MovieDetail/
```

## Tech Stack

| What | Library |
|---|---|
| Networking | [Alamofire 5](https://github.com/Alamofire/Alamofire) |
| Image loading | [SDWebImage 5](https://github.com/SDWebImage/SDWebImage) |
| YouTube playback | WKWebView (YouTube iframe embed) |
| Dependency management | Swift Package Manager |
| Project generation | [XcodeGen](https://github.com/yonaskolb/XcodeGen) |

## Setup

### Prerequisites
- Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

### Steps

1. Clone the repository
2. Get a free API key from [TMDB](https://www.themoviedb.org/settings/api)
3. Copy the config template:
   ```bash
   cp Configurations/Debug.xcconfig.example Configurations/Debug.xcconfig
   cp Configurations/Release.xcconfig.example Configurations/Release.xcconfig
   ```
4. Fill in your API key in both files:
   ```
   TMDB_API_KEY = your_actual_api_key
   ```
5. Generate the Xcode project:
   ```bash
   xcodegen generate
   ```
6. Open `MovieApp.xcodeproj` and run

## Requirements

- iOS 16.0+
- Swift 5.9+
