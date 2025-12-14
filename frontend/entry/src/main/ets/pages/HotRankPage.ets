import router from '@ohos.router';
import { BookService } from '../services/BookService';
import { Book } from '../models/Book';
import { LoadingView } from '../components/LoadingView';
import { EmptyView } from '../components/EmptyView';
import { Constant } from '../utils/Constant';

/**
 * 热榜小说页面 - 美化版
 */
@Component
export struct HotRankPage {
  @State bookList: Book[] = [];
  @State isLoading: boolean = false;
  @State isLoadingMore: boolean = false;
  @State currentPage: number = 1;
  @State hasMore: boolean = true;
  @State hasTriggeredLoadMore: boolean = false;
  @State itemAnimated: boolean[] = []; // 列表项动画状态
  @State cardScales: number[] = [];    // 卡片缩放动画
  
  // 监听刷新信号
  @StorageProp('homePageRefreshCounter') @Watch('onRefreshCounterChange') refreshCounter: number = 0;
  
  aboutToAppear() {
    this.loadHotBooks();
  }
  
  /**
   * 监听刷新信号变化
   */
  onRefreshCounterChange() {
    if (this.refreshCounter > 0) {
      this.refreshHotBooks();
    }
  }
  
  /**
   * 刷新热榜
   */
  async refreshHotBooks() {
    try {
      const response = await BookService.getRecommendBooks();
      if (response.isSuccess() && response.data) {
        const books = (response.data as object[]).map(item => new Book(item));
        this.bookList = books;
      }
    } catch (error) {
      console.error('Refresh hot books failed:', error);
    }
  }
  
  // 触发列表项入场动画
  triggerItemAnimations() {
    this.bookList.forEach((_, index) => {
      this.cardScales[index] = 1.0;
      setTimeout((): void => {
        animateTo({ duration: 400, curve: Curve.EaseOut }, (): void => {
          this.itemAnimated[index] = true;
        });
      }, index * 80); // 每个项延迟80ms
    });
  }
  
  /**
   * 加载热榜图书（按评分从高到低排序的前20本）
   */
  async loadHotBooks() {
    if (this.isLoading || this.isLoadingMore) {
      return;
    }
    
    if (this.currentPage === 1) {
      this.isLoading = true;
    } else {
      this.isLoadingMore = true;
    }
    
    try {
      // 调用推荐接口，后端按评分排序返回前20本
      const response = await BookService.getRecommendBooks();
      
      if (response.isSuccess() && response.data) {
        // 后端已按评分排序，直接使用
        const books = (response.data as object[]).map(item => new Book(item));
        
        this.bookList = books;
        // 初始化动画状态
        this.itemAnimated = books.map(() => false);
        this.cardScales = books.map(() => 1.0);
        // 触发入场动画
        setTimeout((): void => { this.triggerItemAnimations(); }, 100);
        
        // 热榜固定20本，不需要加载更多
        this.hasMore = false;
      }
    } catch (error) {
      console.error('Load hot books failed:', error);
    } finally {
      this.isLoading = false;
      this.isLoadingMore = false;
    }
  }
  
  /**
   * 触底加载更多
   */
  loadMore() {
    if (this.hasMore && !this.isLoadingMore) {
      this.hasTriggeredLoadMore = true;
      this.currentPage++;
      this.loadHotBooks();
    }
  }
  
  /**
   * 跳转到图书详情
   */
  goToDetail(book: Book) {
    router.pushUrl({
      url: 'pages/BookDetailPage',
      params: { bookId: book.bookId }
    });
  }
  
  /**
   * 获取图片资源
   */
  getImageResource(coverUrl: string): string | Resource {
    if (!coverUrl) {
      return $r('app.media.img');
    }
    
    // 如果是本地资源路径（base/media/xxx.png），转换为资源引用
    if (coverUrl.startsWith('base/media/')) {
      const resourceName = coverUrl.replace('base/media/', '').replace('.png', '').replace('.jpg', '');
      return $r(`app.media.${resourceName}`);
    }
    
    // 否则直接返回URL
    return coverUrl;
  }
  
  /**
   * 获取排名颜色
   */
  getRankColor(rank: number): string {
    if (rank === 1) return '#FF4D4F'; // 第一名红色
    if (rank === 2) return '#FF7A45'; // 第二名橙色
    if (rank === 3) return '#FFA940'; // 第三名黄色
    return '#8C8C8C'; // 其他灰色
  }
  
  build() {
    Column() {
      // 标题栏 - 渐变背景
      Row() {
        Text('🔥')
          .fontSize(24)
          .margin({ right: 8 })
        Text('热榜小说')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .linearGradient({
        angle: 90,
        colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
      })
      
      if (this.isLoading) {
        LoadingView()
      } else if (this.bookList.length === 0) {
        EmptyView({ message: '暂无热榜小说' })
      } else {
        // 热榜列表
        List() {
          ForEach(this.bookList, (book: Book, index: number) => {
            ListItem() {
              Row() {
                // 排名 - 前三名特效
                if (index === 0) {
                  // 第一名 - 金色皇冠
                  Column() {
                    Text('👑')
                      .fontSize(28)
                    Text('1')
                      .fontSize(12)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#D4AF37')
                  }
                  .width(45)
                  .justifyContent(FlexAlign.Center)
                } else if (index === 1) {
                  // 第二名 - 银色
                  Text('🥈')
                    .fontSize(32)
                    .width(45)
                    .textAlign(TextAlign.Center)
                } else if (index === 2) {
                  // 第三名 - 铜色
                  Text('🥉')
                    .fontSize(32)
                    .width(45)
                    .textAlign(TextAlign.Center)
                } else {
                  // 其他名次 - 渐变圆形
                  Text(`${index + 1}`)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Color.White)
                    .width(32)
                    .height(32)
                    .textAlign(TextAlign.Center)
                    .borderRadius(16)
                    .linearGradient({
                      angle: 135,
                      colors: [[Constant.ACCENT_PURPLE, 0], ['#764BA2', 1]]
                    })
                    .margin({ left: 6, right: 6 })
                }
                
                // 封面
                Image(this.getImageResource(book.coverUrl))
                  .width(65)
                  .height(95)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .alt($r('app.media.img'))
                  .margin({ left: 8 })
                  .shadow({
                    radius: 8,
                    color: 'rgba(0, 0, 0, 0.1)',
                    offsetY: 4
                  })
                
                // 图书信息
                Column({ space: 6 }) {
                  Text(book.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Constant.TEXT_COLOR)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  
                  Text(book.author)
                    .fontSize(13)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .maxLines(1)
                  
                  Text(book.description)
                    .fontSize(12)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  
                  Row() {
                    // 评分标签
                    Row() {
                      Text('⭐')
                        .fontSize(12)
                      Text(`${book.rating.toFixed(1)}`)
                        .fontSize(12)
                        .fontColor('#FF9500')
                        .fontWeight(FontWeight.Bold)
                        .margin({ left: 2 })
                    }
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .backgroundColor('rgba(255, 149, 0, 0.1)')
                    .borderRadius(4)
                    
                    // 热度标签
                    Row() {
                      Text('🔥')
                        .fontSize(12)
                      Text(`${book.views}`)
                        .fontSize(12)
                        .fontColor(Constant.ERROR_COLOR)
                        .margin({ left: 2 })
                    }
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .backgroundColor('rgba(255, 77, 79, 0.1)')
                    .borderRadius(4)
                    .margin({ left: 8 })
                    
                    // 状态标签
                    Text(book.status)
                      .fontSize(11)
                      .fontColor(book.status === '完结' ? Constant.SUCCESS_COLOR : Constant.PRIMARY_COLOR)
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                      .backgroundColor(book.status === '完结' ? 'rgba(82, 196, 26, 0.1)' : 'rgba(255, 107, 107, 0.1)')
                      .borderRadius(4)
                      .margin({ left: 8 })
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
              .shadow({
                radius: 10,
                color: Constant.SHADOW_COLOR_LIGHT,
                offsetY: 4
              })
              .scale({ x: this.cardScales[index] || 1.0, y: this.cardScales[index] || 1.0 })
              .opacity(this.itemAnimated[index] ? 1 : 0)
              .translate({ x: this.itemAnimated[index] ? 0 : 30 })
              .animation({ duration: 400, curve: Curve.EaseOut })
              .onClick(() => {
                // 点击动效
                animateTo({ duration: 100 }, () => {
                  this.cardScales[index] = 0.97;
                });
                setTimeout((): void => {
                  animateTo({ duration: 150 }, (): void => {
                    this.cardScales[index] = 1.0;
                  });
                  this.goToDetail(book);
                }, 100);
              })
            }
            .margin({ left: 16, right: 16, top: 12 })
          })
        }
        .width('100%')
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
        .onReachEnd(() => {
          this.loadMore();
        })
        
        // 加载更多指示器
        if (this.isLoadingMore) {
          Row() {
            LoadingProgress()
              .width(30)
              .height(30)
              .color(Constant.PRIMARY_COLOR)
            
            Text('加载中...')
              .fontSize(14)
              .fontColor(Constant.TEXT_COLOR_SECONDARY)
              .margin({ left: 8 })
          }
          .width('100%')
          .height(60)
          .justifyContent(FlexAlign.Center)
        } else if (!this.hasMore && this.bookList.length > 0 && this.hasTriggeredLoadMore) {
          // 只有在用户触发过加载更多后才显示"没有更多了"
          Text('没有更多了')
            .fontSize(14)
            .fontColor(Constant.TEXT_COLOR_DISABLED)
            .width('100%')
            .height(60)
            .textAlign(TextAlign.Center)
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
