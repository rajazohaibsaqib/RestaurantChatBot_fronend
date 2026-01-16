# GoatBytes Restaurant Chatbot

A Flutter-based mobile application that provides an interactive chatbot experience for restaurant customers. Users can engage in conversations with the chatbot, view their chat history, and manage their order history with advanced filtering options.

## Features

- **User Authentication**: Simple login with name, phone, and optional email
- **Interactive Chat**: Real-time conversation with the restaurant chatbot
- **Chat History**: View past conversations with timestamps
- **Order History**: Browse previous orders with detailed information
- **Advanced Filtering**: Filter orders by date and time range
- **Dynamic Backgrounds**: Rotating background images for an engaging UI
- **Cross-Platform**: Built with Flutter for iOS and Android

## Screenshots

*Add screenshots of your app here*

## Installation

### Prerequisites

- Flutter SDK (^3.5.3)
- Dart SDK (^3.5.3)
- Android Studio or Xcode for mobile development
- A running backend server (Flask API)

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/rajazohaibsaqib/RestaurantChatBot_frontend.git
   cd RestaurantChatBot_frontend
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Ensure you have a backend server running on `http://127.0.0.1:5000`. The backend should provide the following endpoints:
   - `POST /users` - Create or fetch user
   - `POST /chat` - Send chat message
   - `GET /chat_history/{user_id}` - Get chat history
   - `GET /order_history/{user_id}` - Get order history

4. Run the app:
   ```bash
   flutter run
   ```

## Usage

1. Launch the app and enter your details on the welcome screen
2. Start chatting with the restaurant chatbot
3. Access the drawer menu to view chat history or order history
4. Use filters in the order history screen to narrow down results

## API Integration

The app communicates with a Flask backend API. Update the `baseUrl` in `lib/api/api.dart` if your backend is hosted elsewhere.

## Project Structure

```
lib/
├── api/
│   └── api.dart          # API service for backend communication
├── screens/
│   ├── login.dart        # Welcome and login screen
│   ├── chat_screen.dart  # Main chat interface
│   ├── ChatHistoryScreen.dart  # Chat history viewer
│   ├── OrderHistoryScreen.dart # Order history with filtering
│   └── FilterScreen.dart # Filter options for orders
├── global.dart           # Global variables
└── main.dart             # App entry point
```

## Dependencies

- `flutter`: UI framework
- `http`: For API calls
- `intl`: Internationalization support

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Built with Flutter
- Powered by a custom Flask backend
