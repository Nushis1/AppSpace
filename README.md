# AppSpace

Natywna aplikacja iOS 26+ (SwiftUI, Liquid Glass), w której tworzysz niezależne instancje aplikacji webowych. Każda instancja ma własne ciasteczka, localStorage i cache (`WKWebsiteDataStore(forIdentifier:)`), więc startuje jak świeża, a reset i usunięcie czyszczą tylko jej dane.

## Ograniczenia

iOS nie pozwala aplikacji ani wylistować innych zainstalowanych aplikacji, ani uruchomić ich w osobnym kontenerze. Dlatego AppSpace obsługuje strony i aplikacje webowe, nie natywne aplikacje. Logowanie przez Google bywa blokowane w osadzonych widokach WebKit.

## Uruchomienie lokalnie (macOS, Xcode 26+)

```sh
brew install xcodegen
xcodegen generate
open AppSpace.xcodeproj
```

Testy: `xcodebuild test -project AppSpace.xcodeproj -scheme AppSpace -destination 'platform=iOS Simulator,name=iPhone 17'` (dopasuj nazwę symulatora).

## CI/CD (Codemagic)

Konfiguracja w `codemagic.yaml`: workflow `pr-check` (testy dla pull requestów) i `testflight` (build i wysyłka po pushu do `main`). Instrukcja wstępna jest na górze pliku.
