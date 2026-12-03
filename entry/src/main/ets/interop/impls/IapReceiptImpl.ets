// OpenHarmony build: @kit.IAPKit is HarmonyOS-only, so this capability reports
// failure; the Cangjie side already handles ok=false.
import { registerArkFunc } from 'libohos_app_cangjie_entry.so';
import { InteropMethod } from '../InteropContract';

export function registerIapReceipt(): void {
  registerArkFunc(InteropMethod.IAP_RECEIPT, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false}');
  });
}
