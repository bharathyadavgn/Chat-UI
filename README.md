# Chat UI

This project is a Flutter-based chat UI with features inspired by ChatGPT. It demonstrates the implementation of a clean and maintainable UI, handling of streaming data via WebSockets, and proper use of libraries for common frontend tasks.

## Features

- **Responsive UI:** A design similar to chat.openai.com.
- **Message Input:** A text field to type messages, with submission via a button or the **[Enter]** key.
- **File Attachment:** Ability to attach and remove a file.
- **Markdown Support:** Renders chat history with full Markdown capabilities.
- **Streaming Data:** Simulates real-time message streaming from a backend via WebSockets.

## Project Structure

The codebase is organized into logical components to ensure clarity and maintainability:

- **`lib/models`**: Contains data models.
- **`lib/providers`**: Manages application state using the Provider package.
- **`lib/screens`**: Contains the main screen widgets.
- **`lib/widgets`**: Reusable UI components.

## How to Run

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/yourusername/Chat-UI.git](https://github.com/yourusername/Chat-UI.git)
    cd Chat-UI
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the application:**
    ```bash
    flutter run
    ```

## Assumptions and Trade-offs

- **Backend:** This project assumes a WebSocket server is running at `ws://localhost:8080`. The server is expected to send messages in chunks for streaming. For testing, a simple dummy stream is implemented.
- **State Management:** The **Provider** package was chosen for its simplicity and efficiency for this project's scope.
- **Error Handling:** Basic error handling is included, but a production-ready application would require more robust network and file I/O error handling.

## Potential Optimizations

- **State Management:** For larger, more complex applications, a more powerful solution like **Bloc** might be considered.
- **Backend Integration:** The WebSocket URL is hardcoded. It should be moved to an environment variable for easier configuration across different environments (e.g., development, production).
- **Scalability:** For a long chat history, implement a lazy-loading mechanism to fetch and render messages in chunks from a local database or a backend API, instead of keeping all messages in memory.