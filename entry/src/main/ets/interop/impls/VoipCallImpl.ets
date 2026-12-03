// OpenHarmony build: @kit.CallServiceKit is HarmonyOS-only, so this capability reports
// failure; the Cangjie side already handles ok=false.
import { registerArkFunc } from 'libohos_app_cangjie_entry.so';
import { InteropMethod } from '../InteropContract';

export function registerVoipCall(): void {
  registerArkFunc(InteropMethod.VOIP_REPORT_INCOMING, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false,"reason":-1,"err":"unsupported"}');
  });
  registerArkFunc(InteropMethod.VOIP_REPORT_STATE, (_argJson: string, onResult: (r: string) => void): void => {
    onResult('{"ok":false}');
  });
}
