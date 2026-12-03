// OpenHarmony build: @kit.PushKit is HarmonyOS-only, so this capability reports
// failure; the Cangjie side already handles ok=false.
import { registerArkFunc } from 'libohos_app_cangjie_entry.so';
import { InteropMethod } from '../InteropContract';

export function registerPushToken(): void {
  registerArkFunc(InteropMethod.PUSH_GET_TOKEN, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false,"token":""}');
  });
}
