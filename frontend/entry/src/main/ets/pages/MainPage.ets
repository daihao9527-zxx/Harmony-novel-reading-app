import { HomePage } from './HomePage';
import { HotRankPage } from './HotRankPage';
import { BookshelfPage } from './BookshelfPage';
import { MinePage } from './MinePage';
import { Constant } from '../utils/Constant';

/**
 * 普通用户主页（4个Tab：首页、热榜、书架、我的）- 美化版
 */
@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0;
  @State tabScale: number[] = [1, 1, 1, 1]; // Tab缩放动画
  
  private tabsController: TabsController = new TabsController();
  
  /**
   * 页面显示时刷新首页数据
   */
  onPageShow() {
    // 通知首页刷新
    const counter = AppStorage.get<number>('homePageRefreshCounter') || 0;
    AppStorage.setOrCreate('homePageRefreshCounter', counter + 1);
  }
  
  // 普通Tab构建器
  @Builder TabBuilder(index: number, name: string, icon: string) {
    Column() {
      // 图标容器
      Column() {
        Text(icon)
          .fontSize(this.currentIndex === index ? 26 : 24)
          .animation({ duration: 200 })
      }
      .width(this.currentIndex === index ? 48 : 40)
      .height(this.currentIndex === index ? 48 : 40)
      .borderRadius(this.currentIndex === index ? 24 : 20)
      .backgroundColor(this.currentIndex === index ? 'rgba(255, 107, 107, 0.15)' : Color.Transparent)
      .justifyContent(FlexAlign.Center)
      .animation({ duration: 200, curve: Curve.EaseOut })
      
      Text(name)
        .fontSize(11)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.currentIndex === index ? Constant.PRIMARY_COLOR : '#999999')
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .scale({ x: this.tabScale[index], y: this.tabScale[index] })
    .onClick(() => {
      // 点击动画
      animateTo({ duration: 100 }, () => {
        this.tabScale[index] = 0.9;
      });
      setTimeout((): void => {
        animateTo({ duration: 150 }, (): void => {
          this.tabScale[index] = 1.0;
        });
      }, 100);
      
      this.currentIndex = index;
      this.tabsController.changeIndex(index);
    })
  }
  
  // 中间凸起的书架Tab构建器
  @Builder CenterTabBuilder(index: number, name: string, icon: string) {
    Column() {
      // 凸起的圆形按钮
      Stack() {
        // 外圈发光效果
        Column()
          .width(60)
          .height(60)
          .borderRadius(30)
          .backgroundColor(this.currentIndex === index ? 'rgba(255, 107, 107, 0.2)' : 'rgba(255, 107, 107, 0.1)')
          .animation({ duration: 200 })
        
        // 主按钮
        Column() {
          Text(icon)
            .fontSize(26)
        }
        .width(52)
        .height(52)
        .borderRadius(26)
        .linearGradient({
          angle: 135,
          colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
        })
        .justifyContent(FlexAlign.Center)
        .shadow({
          radius: 12,
          color: Constant.SHADOW_COLOR,
          offsetY: 4
        })
      }
      .margin({ bottom: -8 })
      
      Text(name)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.currentIndex === index ? Constant.PRIMARY_COLOR : '#999999')
        .margin({ top: 6 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .scale({ x: this.tabScale[index], y: this.tabScale[index] })
    .onClick(() => {
      animateTo({ duration: 100 }, () => {
        this.tabScale[index] = 0.9;
      });
      setTimeout((): void => {
        animateTo({ duration: 150 }, (): void => {
          this.tabScale[index] = 1.0;
        });
      }, 100);
      
      this.currentIndex = index;
      this.tabsController.changeIndex(index);
    })
  }
  
  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
        TabContent() {
          HomePage()
        }
        .tabBar(this.TabBuilder(0, '首页', '🏠'))
        
        TabContent() {
          HotRankPage()
        }
        .tabBar(this.TabBuilder(1, '热榜', '🔥'))
        
        TabContent() {
          BookshelfPage()
        }
        .tabBar(this.CenterTabBuilder(2, '书架', '📖'))
        .onWillShow(() => {
          console.info('[MainPage] Bookshelf tab will show, triggering refresh');
          AppStorage.setOrCreate('bookshelfShouldRefresh', true);
        })
        
        TabContent() {
          MinePage()
        }
        .tabBar(this.TabBuilder(3, '我的', '👤'))
        .onWillShow(() => {
          console.info('[MainPage] Mine tab will show, triggering user info refresh');
          AppStorage.setOrCreate('minePageShouldRefresh', true);
        })
      }
      .width('100%')
      .height('100%')
      .barHeight(70)
      .barBackgroundColor(Color.White)
      .onChange((index: number) => {
        animateTo({ duration: 200 }, () => {
          this.currentIndex = index;
        });
        // 切换到书架Tab时，触发刷新
        if (index === 2) {
          console.info('[MainPage] Switched to Bookshelf tab, triggering refresh');
          const currentCounter = AppStorage.get<number>('bookshelfRefreshCounter') || 0;
          AppStorage.setOrCreate('bookshelfRefreshCounter', currentCounter + 1);
          console.info(`[MainPage] Refresh counter set to: ${currentCounter + 1}`);
        }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
