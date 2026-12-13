# RoastTrade

RoastTrade is a Flutter coffee storefront that stores accounts, products,
favorites, carts, and orders in a local SQLite database.

## Run the application

Install the Flutter dependencies, then run the app on Android, iOS, Windows,
or Linux:

```shell
flutter pub get
flutter run
```

For Chrome testing, keep the same origin (the same host and port) when
switching between Customer, Admin, and Owner. The web database is isolated by
origin, so different `localhost` ports do not share orders. For example:

```shell
flutter run -d chrome --web-port=55086
```

On the first launch, the local database is created and populated with sample
coffee products and this demo account:

- Email: `nabila@roasttrade.com`
- Phone: `081234567890`
- Password: `123456`

Demo staff accounts (for local testing only):

- Admin: `admin@roasttrade.com` / `admin123`
- Owner: `owner@roasttrade.com` / `owner123`

New registrations always receive the Customer role. Admins can set product
prices, stock, discounts, and order fulfillment statuses. Owners also see
sales summaries and can print date-filtered sales reports with product
quantities and best sellers. Reports include unpaid orders and separate paid
and unpaid totals. Customer checkout uses cash: orders remain unpaid
until the received amount covers the total, the app calculates change, and an
Admin verifies the received amount.

New accounts are stored with salted PBKDF2 password hashes. The seeded demo
passwords are upgraded to hashes the first time they are used successfully.

## Tests

SQLite-backed desktop builds and tests use the FFI database implementation:

```shell
flutter test --concurrency=1
```
