# Doggo Browser (Solo 3)

A Flutter app that fetches and displays dog images from the public **Dog CEO** API.

## API Used
- Base: https://dog.ceo/dog-api/
- Example endpoints:
  - List all breeds: `GET /breeds/list/all`
  - Random image: `GET /breeds/image/random`
  - Random N images: `GET /breeds/image/random/{n}`
  - Breed image: `GET /breed/{breed}/images/random`
  - Breed + sub-breed: `GET /breed/{breed}/{subBreed}/images/random`

## How to Run
Open the project base directory in Android Studio
Open in terminal and run: 
  flutter pub get
  flutter run

## User Actions
Press the fetch breed image button to fetch the images of the breeds of dogs you have selected
Press the random set button to fetch a random set of images
Press the reload button to clear out your selections and fetch a random set of images

## Edge Case
Every HTTP call sets a timeout of 8 seconds
  - If the network is down or slow, it throws a SocketException or times out 
  - _prettyError(...) maps that to a friendly message: “No internet connection”
  - This is to ensure that while using this app, you must have stable internet connection
