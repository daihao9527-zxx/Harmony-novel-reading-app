import { Constant } from '../utils/Constant';

/**
 * 空状态组件 - 美化版
 */
@Component
export struct EmptyView {
  @Prop message: string = '暂无数据';
  @Prop subMessage: string = '';
  @Prop showButton: boolean = false;
  @Prop buttonText: string = '去看看';
  @State floatY: number = 0;
  @State iconOpacity: number = 0.6;
  
  aboutToAppear() {
    // 浮动动画
    setInterval((): void => {
      animateTo({ duration: 1500, curve: Curve.EaseInOut }, (): void => {
        this.floatY = this.floatY === 0 ? -10 : 0;
      });
    }, 1500);
  }
  
  build() {
    Column() {
      // 图标 - 带浮动动画
      Column() {
        Text('📚')
          .fontSize(70)
          .opacity(this.iconOpacity)
      }
      .translate({ y: this.floatY })
      .animation({ duration: 1500, curve: Curve.EaseInOut })
      
      // 主信息
      Text(this.message)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(Constant.TEXT_COLOR_SECONDARY)
        .margin({ top: 20 })
      
      // 副信息
      if (this.subMessage) {
        Text(this.subMessage)
          .fontSize(13)
          .fontColor(Constant.TEXT_COLOR_DISABLED)
          .margin({ top: 8 })
      }
      
      // 操作按钮
      if (this.showButton) {
        Button(this.buttonText)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(Constant.PRIMARY_COLOR)
          .backgroundColor('transparent')
          .border({ width: 1.5, color: Constant.PRIMARY_COLOR })
          .borderRadius(20)
          .height(36)
          .padding({ left: 24, right: 24 })
          .margin({ top: 24 })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding({ bottom: 60 })
  }
}
