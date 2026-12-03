// OpenHarmony build: @kit.MapKit is HarmonyOS-only. Render nothing, as the
// original does when the map fails to initialise, so the Cangjie OSM
// snapshot fallback shows instead.
@Component
export struct AttachMapView {
  @Prop lat: number = 0;
  @Prop lng: number = 0;

  build() {
    Column().width(0).height(0)
  }
}
