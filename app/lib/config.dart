// URL base de la API, sin "/v1" al final.
//
// TODO 5 (Integración): la URL no debe quedar escrita en el código.
// Léala de una variable de compilación con String.fromEnvironment('API_URL'),
// de modo que la app se ejecute así:
//   flutter run --dart-define=API_URL=http://10.0.2.2:<puerto de su variante>
const String apiUrl = 'http://10.0.2.2:3001';
