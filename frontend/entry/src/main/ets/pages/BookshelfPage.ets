import router from '@ohos.router';
import { BookshelfService } from '../services/BookshelfService';
import { Book } from '../models/Book';
import { LoadingView } from '../components/LoadingView';
import { EmptyView } from '../components/EmptyView';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';
import promptAction from '@ohos.promptAction';

/**
 * 书架页（用户收藏的小说）- 美化版
 */
@Component
export struct BookshelfPage {
  @State bookList: Book[] = [];
  @State isLoading: boolean = false;
  @State isEditMode: boolean = false;
  @State itemAnimated: boolean[] = [];  // 列表项动画状态
  @State cardScales: number[] = [];     // 卡片缩放状态
  @StorageLink('bookshelfShouldRefresh') bookshelfShouldRefresh: boolean = false;
  private refreshCheckInterval: number = -1;
  
  // 触发入场动画
  triggerItemAnimations() {
    this.bookList.forEach((_, index) => {
      this.cardScales[index] = 1.0;
      setTimeout((): void => {
        animateTo({ duration: 350, curve: Curve.EaseOut }, (): void => {
          this.itemAnimated[index] = true;
        });
      }, index * 60);
    });
  }
  
  aboutToAppear() {
    this.loadBookshelf();
    // 启动定时检查刷新标志
    this.refreshCheckInterval = setInterval(() => {
      if (this.bookshelfShouldRefresh) {
        console.info('[BookshelfPage] Refresh flag detected, reloading...');
        this.loadBookshelf();
        AppStorage.setOrCreate('bookshelfShouldRefresh', false);
      }
    }, 500);
  }
  
  aboutToDisappear() {
    if (this.refreshCheckInterval >= 0) {
      clearInterval(this.refreshCheckInterval);
    }
  }
  
  /**
   * 加载书架
   */
  async loadBookshelf() {
    this.isLoading = true;
    
    try {
      const response = await BookshelfService.getBookshelfList();
      
      if (response.isSuccess() && response.data) {
        this.bookList = response.data.map(item => new Book(item));
        // 初始化动画状态
        this.itemAnimated = this.bookList.map(() => false);
        this.cardScales = this.bookList.map(() => 1.0);
        // 触发入场动画
        setTimeout((): void => { this.triggerItemAnimations(); }, 100);
        console.info(`[BookshelfPage] Loaded ${this.bookList.length} books`);
        console.info(`[BookshelfPage] Raw data: ${JSON.stringify(response.data)}`);
        this.bookList.forEach(b => {
          console.info(`[BookshelfPage] Book: ${b.title}, lastReadChapter=${b.lastReadChapter}, totalChapters=${b.totalChapters}`);
        });
      }
    } catch (error) {
      console.error('Load bookshelf failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 跳转阅读（根据阅读进度决定跳转位置）
   */
  goToRead(book: Book) {
    if (book.lastReadChapter === 0) {
      // 未读过，跳转到图书详情
      router.pushUrl({
        url: 'pages/BookDetailPage',
        params: { bookId: book.bookId }
      });
    } else if (book.lastReadChapter >= book.totalChapters) {
      // 已读完，跳转到最后一章
      router.pushUrl({
        url: 'pages/ChapterPage',
        params: { 
          bookId: book.bookId, 
          chapterNumber: book.totalChapters
        }
      });
    } else {
      // 继续阅读，跳转到上次阅读的章节
      router.pushUrl({
        url: 'pages/ChapterPage',
        params: { 
          bookId: book.bookId, 
          chapterNumber: book.lastReadChapter
        }
      });
    }
  }
  
  /**
   * 获取阅读进度文本
   */
  getProgressText(book: Book): string {
    return book.getReadProgressText();
  }
  
  /**
   * 获取阅读进度颜色
   */
  getProgressColor(book: Book): ResourceColor {
    if (book.lastReadChapter === 0) {
      return Constant.TEXT_COLOR_DISABLED;
    } else if (book.lastReadChapter >= book.totalChapters) {
      return Constant.SUCCESS_COLOR;
    } else {
      return Constant.PRIMARY_COLOR;
    }
  }
  
  /**
   * 移除书架
   */
  async removeBook(book: Book, index: number) {
    try {
      const response = await BookshelfService.removeFromBookshelf(book.bookId);
      
      if (response.isSuccess()) {
        this.bookList.splice(index, 1);
        ToastUtil.success('已移出书架');
      }
    } catch (error) {
      console.error('Remove from bookshelf failed:', error);
    }
  }
  
  /**
   * 获取图书封面资源
   */
  getImageResource(coverUrl: string): string | Resource {
    if (!coverUrl) {
      return 'https://via.placeholder.com/400x600';
    }
    
    if (coverUrl.startsWith('base/media/')) {
      const resourceName = coverUrl.replace('base/media/', '').replace('.png', '').replace('.jpg', '');
      return $r(`app.media.${resourceName}`);
    }
    
    return coverUrl;
  }
  
  build() {
    Column() {
      // 标题栏 - 美化
      Row() {
        Row() {
          Text('📖')
            .fontSize(22)
            .margin({ right: 8 })
          Text('我的书架')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constant.TEXT_COLOR)
        }
        
        Blank()
        
        // 管理按钮 - 动效
        Text(this.isEditMode ? '✓ 完成' : '管理')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.isEditMode ? Color.White : Constant.PRIMARY_COLOR)
          .backgroundColor(this.isEditMode ? Constant.PRIMARY_COLOR : 'rgba(255, 107, 107, 0.1)')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius(16)
          .onClick(() => {
            animateTo({ duration: 200 }, () => {
              this.isEditMode = !this.isEditMode;
            });
          })
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      
      if (this.isLoading) {
        LoadingView()
      } else if (this.bookList.length === 0) {
        EmptyView({ message: '书架空空如也，快去添加小说吧' })
      } else {
        // 网格布局
        Scroll() {
          Column() {
            ForEach(this.bookList, (book: Book, index: number) => {
              // 每三个一行
              if (index % 3 === 0) {
                Row() {
                  // 左侧图书 - 带动画效果
                  Column() {
                    // 封面（带状态标签/删除按钮）
                    Stack({ alignContent: Alignment.TopEnd }) {
                      Image(this.getImageResource(book.coverUrl))
                        .width('100%')
                        .aspectRatio(0.75)
                        .objectFit(ImageFit.Cover)
                        .borderRadius(10)
                        .alt($r('app.media.img'))
                        .shadow({
                          radius: 8,
                          color: 'rgba(0, 0, 0, 0.12)',
                          offsetY: 4
                        })
                      
                      if (!this.isEditMode) {
                        // 状态标签 - 渐变背景
                        Text(book.status === '完结' ? '完结' : '更新')
                          .fontSize(10)
                          .fontColor(Color.White)
                          .linearGradient({
                            angle: 90,
                            colors: book.status === '完结' ? 
                              [['#8E8E8E', 0], ['#666666', 1]] : 
                              [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
                          })
                          .padding({ left: 6, right: 6, top: 3, bottom: 3 })
                          .borderRadius({ topRight: 10, bottomLeft: 6 })
                      } else {
                        // 删除按钮 - 脉冲效果
                        Text('×')
                          .width(22)
                          .height(22)
                          .margin({ top: -6, right: -6 })
                          .linearGradient({
                            angle: 135,
                            colors: [['#FF6B6B', 0], ['#EE5A5A', 1]]
                          })
                          .borderRadius(11)
                          .fontSize(16)
                          .fontColor(Color.White)
                          .textAlign(TextAlign.Center)
                          .shadow({
                            radius: 4,
                            color: 'rgba(255, 77, 79, 0.4)',
                            offsetY: 2
                          })
                          .onClick(() => {
                            this.removeBook(book, index);
                          })
                      }
                    }
                    .width('100%')
                    
                    // 书名
                    Text(book.title)
                      .fontSize(13)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(Constant.TEXT_COLOR)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 8 })
                      .width('100%')
                    
                    // 阅读进度
                    Text(this.getProgressText(book))
                      .fontSize(11)
                      .fontColor(this.getProgressColor(book))
                      .margin({ top: 4 })
                      .width('100%')
                  }
                  .width('30%')
                  .opacity(this.itemAnimated[index] ? 1 : 0)
                  .scale({ x: this.itemAnimated[index] ? 1 : 0.8, y: this.itemAnimated[index] ? 1 : 0.8 })
                  .animation({ duration: 350, curve: Curve.EaseOut })
                  .onClick(() => {
                    if (!this.isEditMode) {
                      // 点击动效
                      animateTo({ duration: 100 }, () => {
                        this.cardScales[index] = 0.95;
                      });
                      setTimeout((): void => {
                        animateTo({ duration: 150 }, (): void => {
                          this.cardScales[index] = 1.0;
                        });
                        this.goToRead(book);
                      }, 100);
                    }
                  })
                  
                  // 中间间距
                  if (index + 1 < this.bookList.length) {
                    Blank().width('3.33%')
                  }
                  
                  // 中间图书
                  if (index + 1 < this.bookList.length) {
                    Column() {
                      Stack({ alignContent: Alignment.TopEnd }) {
                        Image(this.getImageResource(this.bookList[index + 1].coverUrl))
                          .width('100%')
                          .aspectRatio(0.75)
                          .objectFit(ImageFit.Cover)
                          .borderRadius(8)
                          .alt($r('app.media.img'))
                        
                        if (!this.isEditMode) {
                          Text(this.bookList[index + 1].status === '完结' ? '完结' : '更新')
                            .fontSize(12)
                            .fontColor(Color.White)
                            .backgroundColor(this.bookList[index + 1].status === '完结' ? '#999999' : '#FF6B35')
                            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                            .borderRadius({ topRight: 8, bottomLeft: 8 })
                        } else {
                          Text('×')
                            .width(24)
                            .height(24)
                            .margin({ top: -8, right: -8 })
                            .backgroundColor('#FF4444')
                            .borderRadius(12)
                            .fontSize(18)
                            .fontColor(Color.White)
                            .textAlign(TextAlign.Center)
                            .onClick(() => {
                              this.removeBook(this.bookList[index + 1], index + 1);
                            })
                        }
                      }
                      .width('100%')
                      
                      Text(this.bookList[index + 1].title)
                        .fontSize(14)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(Constant.TEXT_COLOR)
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 8 })
                        .width('100%')
                      
                      Text(this.getProgressText(this.bookList[index + 1]))
                        .fontSize(12)
                        .fontColor(this.getProgressColor(this.bookList[index + 1]))
                        .margin({ top: 4 })
                        .width('100%')
                    }
                    .width('30%')
                    .onClick(() => {
                      if (!this.isEditMode) {
                        this.goToRead(this.bookList[index + 1]);
                      }
                    })
                  }
                  
                  // 中间间距
                  if (index + 2 < this.bookList.length) {
                    Blank().width('3.33%')
                  }
                  
                  // 右侧图书
                  if (index + 2 < this.bookList.length) {
                    Column() {
                      Stack({ alignContent: Alignment.TopEnd }) {
                        Image(this.getImageResource(this.bookList[index + 2].coverUrl))
                          .width('100%')
                          .aspectRatio(0.75)
                          .objectFit(ImageFit.Cover)
                          .borderRadius(8)
                          .alt($r('app.media.img'))
                        
                        if (!this.isEditMode) {
                          Text(this.bookList[index + 2].status === '完结' ? '完结' : '更新')
                            .fontSize(12)
                            .fontColor(Color.White)
                            .backgroundColor(this.bookList[index + 2].status === '完结' ? '#999999' : '#FF6B35')
                            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                            .borderRadius({ topRight: 8, bottomLeft: 8 })
                        } else {
                          Text('×')
                            .width(24)
                            .height(24)
                            .margin({ top: -8, right: -8 })
                            .backgroundColor('#FF4444')
                            .borderRadius(12)
                            .fontSize(18)
                            .fontColor(Color.White)
                            .textAlign(TextAlign.Center)
                            .onClick(() => {
                              this.removeBook(this.bookList[index + 2], index + 2);
                            })
                        }
                      }
                      .width('100%')
                      
                      Text(this.bookList[index + 2].title)
                        .fontSize(14)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(Constant.TEXT_COLOR)
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 8 })
                        .width('100%')
                      
                      Text(this.getProgressText(this.bookList[index + 2]))
                        .fontSize(12)
                        .fontColor(this.getProgressColor(this.bookList[index + 2]))
                        .margin({ top: 4 })
                        .width('100%')
                    }
                    .width('30%')
                    .onClick(() => {
                      if (!this.isEditMode) {
                        this.goToRead(this.bookList[index + 2]);
                      }
                    })
                  }
                }
                .width('100%')
                .justifyContent(FlexAlign.Start)
                .margin({ top: index === 0 ? 16 : 12 })
              }
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 20 })
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.Start)
        }
        .width('100%')
        .layoutWeight(1)
        .align(Alignment.Top)
        .scrollable(ScrollDirection.Vertical)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
