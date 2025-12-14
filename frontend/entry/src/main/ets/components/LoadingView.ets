import { Constant } from '../utils/Constant';

/**
 * 加载中组件 - 美化版
 */
@Component
export struct LoadingView {
  @Prop message: string = '加载中...';
  @State dotOpacity: number[] = [1, 0.6, 0.3];
  
  aboutToAppear() {
    // 动态点动画
    setInterval((): void => {
      const temp = this.dotOpacity[2];
      this.dotOpacity[2] = this.dotOpacity[1];
      this.dotOpacity[1] = this.dotOpacity[0];
      this.dotOpacity[0] = temp;
    }, 300);
  }
  
  build() {
    Column() {
      // 渐变加载圈
      Stack() {
        LoadingProgress()
          .width(48)
          .height(48)
          .color(Constant.PRIMARY_COLOR)
        
        Column()
          .width(56)
          .height(56)
          .borderRadius(28)
          .border({ width: 2, color: 'rgba(255, 107, 107, 0.2)' })
      }
      
      // 动态点文字
      Row() {
        Text(this.message.replace('...', ''))
          .fontSize(14)
          .fontColor(Constant.TEXT_COLOR_SECONDARY)
        
        Row({ space: 2 }) {
          ForEach([0, 1, 2], (i: number) => {
            Text('.')
              .fontSize(14)
              .fontColor(Constant.TEXT_COLOR_SECONDARY)
              .opacity(this.dotOpacity[i])
              .animation({ duration: 300 })
          })
        }
      }
      .margin({ top: 16 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
