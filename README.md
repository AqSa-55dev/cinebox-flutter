# CineBox — Flutter Movie Discovery App

A sleek, dark-themed Flutter movie discovery application built with **GetX** and **REST API** integration. Browse trending and popular movies, filter by genre, search in real time, inspect full movie details and cast, write reviews, and manage your personal watchlist.

---

## Screenshots

| Login | Home | Search |
| :---: | :---: | :---: |
| <img src="screenshots/01_login.png" width="220" alt="Login Screen" /> | <img src="screenshots/02_home.png" width="220" alt="Home Screen" /> | <img src="screenshots/03_search.png" width="220" alt="Search Screen" /> |

| Watchlist | Movie Detail | Reviews & Cast | Profile |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/04_watchlist.png" width="200" alt="Watchlist Screen" /> | <img src="screenshots/06_movie_detail_top.png" width="200" alt="Movie Detail Screen" /> | <img src="screenshots/07_movie_detail_reviews.png" width="200" alt="Movie Reviews Screen" /> | <img src="screenshots/05_profile.png" width="200" alt="Profile Screen" /> |

---

## Features

- **Authentication**: Register, login, and persistent JWT session management (`GetStorage`).
- **Home Discovery**: Featured `#1 Trending` hero card, horizontal trending list, genre filter chips, and infinite-scroll popular movies list with pull-to-refresh.
- **Debounced Search**: Real-time movie search by title, actor, or director with result count and empty/error states.
- **Movie Details**: Dynamic backdrop, poster, rating & vote count, runtime/year/language pills, genre badges, director, storyline, cast list, and live watchlist toggle.
- **Reviews & Ratings**: Dynamic average rating summary, review list with user badges, and an interactive bottom sheet to submit 1–5 star reviews.
- **Watchlist**: Live synced watchlist with movie count badge, relative added timestamps, swipe/tap-to-detail navigation, and one-tap removal.

---

## Tech Stack

- **Framework**: Flutter (Dart)
- **State Management & Routing**: `get` (GetX)
- **Local Storage**: `get_storage`
- **Networking**: `http`
- **Responsive UI**: `flutter_screenutil`
- **Typography & Formatting**: `google_fonts`, `intl`

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/AqSa-55dev/cinebox-flutter.git
   cd cinebox-flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```
