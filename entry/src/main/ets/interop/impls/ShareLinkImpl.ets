// OpenHarmony build: @kit.ShareKit is HarmonyOS-only, so this capability reports
// failure; the Cangjie side already handles ok=false.
import { registerArkFunc } from 'libohos_app_cangjie_entry.so';
import { InteropMethod } from '../InteropContract';

export function registerShareLink(): void {
  registerArkFunc(InteropMethod.SHARE_LINK, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false}');
  });
}
