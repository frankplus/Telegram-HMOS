// OpenHarmony build: @kit.OnlineAuthenticationKit is HarmonyOS-only, so this capability reports
// failure; the Cangjie side already handles ok=false.
import { registerArkFunc } from 'libohos_app_cangjie_entry.so';
import { InteropMethod } from '../InteropContract';

export function registerPasskey(): void {
  registerArkFunc(InteropMethod.PASSKEY_REGISTER, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false,"code":-1,"cancelled":false,"msg":"unsupported"}');
  });
}
