# 🎮 Modern Retro Critic

A Flutter-based mobile application for reviewing video games with an AI-powered sentiment analysis engine. The app features a clean "Modern Retro" dark UI, real-time data visualization, and persistent local storage.

## ✨ Key Features

* **Sentiment Analysis Engine:** Automatically analyzes user reviews to assign star ratings (1-5) based on a vast dictionary of formal English and modern gaming slang (e.g., "Goated", "Mid", "Peak").
* **Dynamic Data Visualization:** Displays a trend line chart showing how review scores fluctuate over time for each game.
* **Auto-Tagging System:** Automatically generates tags (e.g., `VISUALS`, `GAMEPLAY`, `AUDIO`) based on keywords in the review.
* **Hall of Fame:** A leaderboard system that ranks games into tiers (GOD, S, A, B, F) based on their average score.
* **Persistent Storage:** Uses `shared_preferences` to save all games and reviews locally on the device.
* **Modern Retro UI:** A sleek dark-mode interface with neon purple and teal accents, using the Roboto font for readability.

## 🛠️ Tech Stack

* **Framework:** Flutter (Dart)
* **State Management:** `setState` (Local State)
* **Local Storage:** `shared_preferences`
* **Charting:** `fl_chart`
* **Serialization:** Native JSON serialization

## 📂 Project Structure

### 1. Main Entry Point (`ModernRetroCritic`)
Sets up the `MaterialApp` with a custom dark theme:
* **Background:** Clean Dark Grey (`#121212`)
* **Primary Color:** Soft Purple (`#BB86FC`)
* **Accent Color:** Teal Accent (`#03DAC6`)
* **AppBar:** Custom deep purple styling.

### 2. Data Models
* **`Review`**: Stores individual review text, star rating, sentiment score, timestamp, and auto-generated tags.
* **`Game`**: Represents a game title containing a list of reviews. Includes logic to calculate `averageStars` and assign a `tier`.

### 3. Sentiment Engine (`SentimentEngine`)
A custom logic class containing a weighted dictionary of over 100+ terms.
* **Weights:** Words are assigned values from +3 (Exceptional) to -3 (Abysmal).
* **Context Awareness:** Handles negations (e.g., "not bad") and intensifiers (e.g., "very good").
* **Tagging:** Scans for keywords like "plot", "graphics", or "bugs" to categorize feedback.

### 4. Screens
* **`MainScreen`**: Handles the bottom navigation bar and loads/saves data.
* **`GameListScreen`**: Displays the user's library of games. Allows adding new games and deleting existing ones.
* **`HallOfFameScreen`**: A leaderboard that sorts games by rating and assigns color-coded tiers.
* **`GameDetailScreen`**: The core interaction screen. Shows the rating history chart, list of reviews with highlighted sentiment words, and an input field for new reviews.

## 🚀 How to Run

1.  **Prerequisites:**
    * Flutter SDK installed.
    * A mobile device or emulator connected.

2.  **Install Dependencies:**
    Add the following to your `pubspec.yaml`:
    ```yaml
    dependencies:
      flutter:
        sdk: flutter
      shared_preferences: ^2.2.0
      fl_chart: ^0.66.0
    ```

3.  **Run the App:**
    ```bash
    flutter pub get
    flutter run
    ```

## 🧠 Sentiment Dictionary Examples

The engine understands both formal language and gaming slang:

| Term | Score | Category |
| :--- | :---: | :--- |
| **"Masterpiece"** | +3 | Formal (Positive) |
| **"Goated"** | +3 | Slang (Positive) |
| **"Solid"** | +1 | Neutral/Good |
| **"Mid"** | -1 | Slang (Mixed) |
| **"Unplayable"** | -3 | Formal (Negative) |
| **"Dogwater"** | -3 | Slang (Negative) |

## 📸 UI Components

* **ModernGameCard:** A custom widget displaying the game icon, title, star rating, and review count with a sleek shadow effect.
* **LineChart:** Visualizes the trajectory of game ratings using `fl_chart`.
* **Review Highlight:** Uses `RichText` to color-code positive (Teal) and negative (Red) words within the review text.

## 💾 Data Persistence
The app saves data to a JSON string under the key `vis_reviews_v6`.
* **Save Trigger:** Data is saved immediately when adding a game, deleting a game, or posting a review.
* **Load Trigger:** Data is loaded asynchronously when the app launches.