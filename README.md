# cordova-plugin-screenguard

Protects sensitive screens in OutSystems mobile apps.

| Platform | Screenshots | Screen recording | App switcher |
|----------|-------------|------------------|--------------|
| Android  | Blocked (FLAG_SECURE) | Blocked (black frames) | Hidden |
| iOS      | Not blockable, `screenshot` event fired | Covered with black view + `recording` event | Blurred |

## JS API
```js
cordova.plugins.ScreenGuard.enable(ok, err);
cordova.plugins.ScreenGuard.disable(ok, err);
cordova.plugins.ScreenGuard.isEnabled(function (v) {}, err);
cordova.plugins.ScreenGuard.setEventListener(function (e) {}, err); // iOS events
```

## OutSystems extensibility configuration
```json
{
  "plugin": {
    "url": "https://github.com/Lavanya-Kamal-Guru/cordova-plugin-screenguardupdated.git#1.0.0"
  }
}
```
