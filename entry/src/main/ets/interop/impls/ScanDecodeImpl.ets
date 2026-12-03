// OpenHarmony build: @kit.ScanKit is HarmonyOS-only, so this capability reports
// failure; the Cangjie side already handles ok=false.
import { registerArkFunc } from 'libohos_app_cangjie_entry.so';
import { InteropMethod } from '../InteropContract';

export function registerScanDecode(): void {
  registerArkFunc(InteropMethod.SCAN_DECODE_FILE, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false}');
  });
  registerArkFunc(InteropMethod.SCAN_PICK_ALBUM, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false,"code":"","status":"error"}');
  });
}
