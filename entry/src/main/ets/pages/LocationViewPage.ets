// OpenHarmony build: the location viewer draws on @kit.MapKit, which is
// HarmonyOS-only. Show a plain page instead.
@Builder
export function locationViewPageBuilder() {
  LocationViewPageShell();
}

@Component
struct LocationViewPageShell {
  build() {
    NavDestination() {
      Column() {
        Text('Maps are not available on this device')
          .fontSize(16)
          .fontColor(0x8E8E93)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .title('Location')
  }
}
