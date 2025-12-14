/**
 * 骨架屏组件 - 书籍卡片加载
 */
@Component
export struct BookCardSkeleton {
  @State shimmerOpacity: number = 0.3;
  
  aboutToAppear() {
    // 闪烁动画
    setInterval((): void => {
      animateTo({ duration: 800, curve: Curve.EaseInOut }, (): void => {
        this.shimmerOpacity = this.shimmerOpacity === 0.3 ? 0.7 : 0.3;
      });
    }, 800);
  }
  
  build() {
    Column() {
      // 封面占位
      Column()
        .width('100%')
        .aspectRatio(0.7)
        .borderRadius(12)
        .backgroundColor('#E8E8E8')
        .opacity(this.shimmerOpacity)
        .animation({ duration: 800, curve: Curve.EaseInOut })
      
      // 标题占位
      Column()
        .width('80%')
        .height(16)
        .borderRadius(4)
        .backgroundColor('#E8E8E8')
        .opacity(this.shimmerOpacity)
        .margin({ top: 12 })
        .animation({ duration: 800, curve: Curve.EaseInOut })
      
      // 描述占位
      Column()
        .width('60%')
        .height(12)
        .borderRadius(4)
        .backgroundColor('#E8E8E8')
        .opacity(this.shimmerOpacity)
        .margin({ top: 8 })
        .animation({ duration: 800, curve: Curve.EaseInOut })
    }
    .width('100%')
    .padding(8)
  }
}

/**
 * 骨架屏组件 - 列表项加载
 */
@Component
export struct ListItemSkeleton {
  @State shimmerOpacity: number = 0.3;
  
  aboutToAppear() {
    setInterval((): void => {
      animateTo({ duration: 800, curve: Curve.EaseInOut }, (): void => {
        this.shimmerOpacity = this.shimmerOpacity === 0.3 ? 0.7 : 0.3;
      });
    }, 800);
  }
  
  build() {
    Row() {
      // 封面占位
      Column()
        .width(65)
        .height(95)
        .borderRadius(8)
        .backgroundColor('#E8E8E8')
        .opacity(this.shimmerOpacity)
        .animation({ duration: 800 })
      
      Column({ space: 10 }) {
        // 标题占位
        Column()
          .width('70%')
          .height(18)
          .borderRadius(4)
          .backgroundColor('#E8E8E8')
          .opacity(this.shimmerOpacity)
          .animation({ duration: 800 })
        
        // 作者占位
        Column()
          .width('40%')
          .height(14)
          .borderRadius(4)
          .backgroundColor('#E8E8E8')
          .opacity(this.shimmerOpacity)
          .animation({ duration: 800 })
        
        // 描述占位
        Column()
          .width('90%')
          .height(12)
          .borderRadius(4)
          .backgroundColor('#E8E8E8')
          .opacity(this.shimmerOpacity)
          .animation({ duration: 800 })
        
        // 标签占位
        Row({ space: 8 }) {
          Column()
            .width(50)
            .height(18)
            .borderRadius(4)
            .backgroundColor('#E8E8E8')
            .opacity(this.shimmerOpacity)
          
          Column()
            .width(40)
            .height(18)
            .borderRadius(4)
            .backgroundColor('#E8E8E8')
            .opacity(this.shimmerOpacity)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}

/**
 * 骨架屏组件 - 首页网格
 */
@Component
export struct HomeGridSkeleton {
  build() {
    Column() {
      ForEach([0, 1, 2], () => {
        Row() {
          BookCardSkeleton()
            .width('48%')
          
          Blank()
          
          BookCardSkeleton()
            .width('48%')
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ top: 16 })
      })
    }
    .width('100%')
  }
}

/**
 * 骨架屏组件 - 热榜列表
 */
@Component
export struct HotListSkeleton {
  build() {
    Column() {
      ForEach([0, 1, 2, 3, 4], () => {
        ListItemSkeleton()
          .margin({ left: 16, right: 16, top: 12 })
      })
    }
    .width('100%')
  }
}
