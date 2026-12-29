@Component
export struct MainPage {
  @State count: number = 0;

  build() {
    Column() {
      Text('ArkUI-X 练习台')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 8 })

      Text('页面 UI 放在 plugin 模块')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 24 })

      Row() {
        Button('-')
          .width(56)
          .height(40)
          .onClick(() => {
            this.count -= 1;
          })
        Text(`${this.count}`)
          .fontSize(32)
          .fontWeight(FontWeight.Medium)
          .width(80)
          .textAlign(TextAlign.Center)
        Button('+')
          .width(56)
          .height(40)
          .onClick(() => {
            this.count += 1;
          })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FFFFFF')
  }
}
