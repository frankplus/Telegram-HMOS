// OpenHarmony build: @kit.MapKit is HarmonyOS-only, so this capability reports
// failure; the Cangjie side already handles ok=false.
import { registerArkFunc } from 'libohos_app_cangjie_entry.so';

export function registerMapKit(): void {
  registerArkFunc('map.staticImage', (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false,"path":""}');
  });
  registerArkFunc('map.nearbySearch', (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false,"sites":[]}');
  });
  registerArkFunc('map.queryLocation', (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false}');
  });
}
