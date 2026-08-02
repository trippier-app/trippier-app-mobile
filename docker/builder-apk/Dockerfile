# Builds the Android APK without an Android SDK on the host — see `make build-apk`.
# npm (not bun) is used on purpose: React Native auto-linking is only guaranteed
# to work with the npm layout, and package-lock.json is the lockfile of record here.
FROM reactnativecommunity/react-native-android:latest

WORKDIR /app

COPY package.json package-lock.json* ./
RUN npm ci || npm install

# The rest of the source, including .env — react-native-dotenv inlines API_URL
# and the MAPTILER_* keys into the bundle at build time.
COPY . .

RUN chmod +x android/gradlew && cd android && ./gradlew clean

CMD ["bash", "-c", "cd android && ./gradlew assembleDebug --no-daemon"]
