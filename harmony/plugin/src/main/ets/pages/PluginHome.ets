import { MainPage } from '../components/MainPage';

@Entry
@Component
struct PluginHome {
  build() {
    Column() {
      MainPage()
    }
    .width('100%')
    .height('100%')
  }
}
