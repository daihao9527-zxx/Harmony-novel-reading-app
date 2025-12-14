import router from '@ohos.router';
import { BookService } from '../services/BookService';
import { BookshelfService } from '../services/BookshelfService';
import { Book } from '../models/Book';
import { Chapter } from '../models/Chapter';
import { LoadingView } from '../components/LoadingView';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';

/**
 * 图书详情页 - 美化版
 */
@Entry
@Component
struct BookDetailPage {
  @State book: Book = new Book();
  @State chapterList: Chapter[] = [];
  @State isLoading: boolean = false;
  @State isInBookshelf: boolean = false;
  @State contentOpacity: number = 0;      // 内容入场动画
  @State btnScale1: number = 1.0;          // 加入书架按钮缩放
  @State btnScale2: number = 1.0;          // 开始阅读按钮缩放
  @State coverScale: number = 0.9;         // 封面入场动画
  
  private bookId: number = 0;
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.bookId = params['bookId'] as number;
    this.loadBookDetail();
    this.loadChapterList();
    this.checkBookshelfStatus();
    
    // 触发入场动画
    setTimeout((): void => {
      animateTo({ duration: 500, curve: Curve.EaseOut }, (): void => {
        this.coverScale = 1.0;
      });
    }, 100);
    
    setTimeout((): void => {
      animateTo({ duration: 400, curve: Curve.EaseOut }, (): void => {
        this.contentOpacity = 1;
      });
    }, 200);
  }
  
  /**
   * 页面显示时刷新数据（从评论页返回时更新评分）
   */
  onPageShow() {
    if (this.bookId > 0) {
      this.refreshBookRating();
    }
  }
  
  /**
   * 刷新书籍评分
   */
  async refreshBookRating() {
    try {
      const response = await BookService.getBookDetail(this.bookId);
      if (response.isSuccess() && response.data) {
        // 只更新评分，避免重置其他状态
        this.book.rating = response.data.rating;
      }
    } catch (error) {
      console.error('Refresh book rating failed:', error);
    }
  }
  
  /**
   * 加载图书详情
   */
  async loadBookDetail() {
    this.isLoading = true;
    
    try {
      const response = await BookService.getBookDetail(this.bookId);
      
      if (response.isSuccess() && response.data) {
        this.book = new Book(response.data);
      }
    } catch (error) {
      console.error('Load book detail failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 加载章节列表
   */
  async loadChapterList() {
    try {
      const response = await BookService.getChapterList(this.bookId);
      
      if (response.isSuccess() && response.data) {
        this.chapterList = response.data.map(item => new Chapter(item));
      }
    } catch (error) {
      console.error('Load chapter list failed:', error);
    }
  }
  
  /**
   * 检查书架状态
   */
  async checkBookshelfStatus() {
    try {
      const response = await BookshelfService.checkIsInBookshelf(this.bookId);
      
      if (response.isSuccess() && response.data !== null) {
        this.isInBookshelf = response.data;
        console.info(`BookDetail: bookId=${this.bookId}, isInBookshelf=${this.isInBookshelf}`);
      }
    } catch (error) {
      console.error('Check bookshelf status failed:', error);
    }
  }
  
  /**
   * 添加到书架
   */
  async addToBookshelf() {
    // 防止重复添加
    if (this.isInBookshelf) {
      ToastUtil.warning('该书已在书架中');
      return;
    }
    
    try {
      console.info(`Adding book ${this.bookId} to bookshelf...`);
      const response = await BookshelfService.addToBookshelf(this.bookId);
      
      if (response.isSuccess()) {
        this.isInBookshelf = true;
        ToastUtil.success('已添加到书架');
        console.info(`Book ${this.bookId} added successfully`);
        // 通知书架页面刷新
        const currentCounter = AppStorage.get<number>('bookshelfRefreshCounter') || 0;
        AppStorage.setOrCreate('bookshelfRefreshCounter', currentCounter + 1);
      } else {
        ToastUtil.error(response.message || '添加失败');
      }
    } catch (error) {
      console.error('Add to bookshelf failed:', error);
      ToastUtil.error('添加失败');
    }
  }
  
  /**
   * 阅读章节
   */
  goToChapter(chapter: Chapter) {
    router.pushUrl({
      url: 'pages/ChapterPage',
      params: {
        chapterId: chapter.chapterId,
        bookId: this.bookId
      }
    });
  }
  
  /**
   * 获取图片资源
   */
  getImageResource(): string | Resource {
    if (!this.book.coverUrl) {
      return 'https://via.placeholder.com/400x600';
    }
    
    // 如果是本地资源路径（base/media/xxx.png），转换为资源引用
    if (this.book.coverUrl.startsWith('base/media/')) {
      const resourceName = this.book.coverUrl.replace('base/media/', '').replace('.png', '').replace('.jpg', '');
      return $r(`app.media.${resourceName}`);
    }
    
    // 否则直接返回URL
    return this.book.coverUrl;
  }
  
  build() {
    Column() {
      // 标题栏
      Row() {
        Text('←')
          .fontSize(24)
          .onClick(() => {
            router.back();
          })
        
        Text('图书详情')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .margin({ left: 16 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      
      if (this.isLoading) {
        LoadingView()
      } else {
        Scroll() {
          Column() {
            // 图书信息卡片
            Row() {
              // 封面 - 带阴影和入场动画
              Image(this.getImageResource())
                .width(110)
                .height(165)
                .objectFit(ImageFit.Cover)
                .borderRadius(12)
                .alt($r('app.media.img'))
                .shadow({
                  radius: 15,
                  color: 'rgba(0, 0, 0, 0.15)',
                  offsetY: 8
                })
                .scale({ x: this.coverScale, y: this.coverScale })
                .animation({ duration: 500, curve: Curve.EaseOut })
              
              // 基本信息
              Column({ space: 10 }) {
                Text(this.book.title)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .maxLines(2)
                
                Text(this.book.author)
                  .fontSize(14)
                  .fontColor(Constant.TEXT_COLOR_SECONDARY)
                
                Text(`${this.book.totalChapters}章 · ${this.book.views}阅读`)
                  .fontSize(12)
                  .fontColor(Constant.TEXT_COLOR_DISABLED)
                
                // 标签行：分类 + 状态
                Row({ space: 8 }) {
                  // 分类标签
                  if (this.book.categoryName) {
                    Text(this.book.categoryName)
                      .fontSize(12)
                      .fontColor(Constant.PRIMARY_COLOR)
                      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                      .backgroundColor('#E3F2FD')
                      .borderRadius(4)
                  }
                  
                  // 状态标签
                  Text(this.book.status)
                    .fontSize(12)
                    .fontColor(this.book.status === '完结' ? 
                      Constant.SUCCESS_COLOR : Constant.PRIMARY_COLOR)
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor(this.book.status === '完结' ? '#E8F5E9' : '#FFF3E0')
                    .borderRadius(4)
                }
              }
              .alignItems(HorizontalAlign.Start)
              .margin({ left: 16 })
              .layoutWeight(1)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ top: 16, left: 16, right: 16 })
            
            // 简介
            Column() {
              Text('简介')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .margin({ bottom: 12 })
              
              Text(this.book.description || '暂无简介')
                .fontSize(14)
                .fontColor(Constant.TEXT_COLOR_SECONDARY)
                .lineHeight(24)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ top: 12, left: 16, right: 16 })
            .alignItems(HorizontalAlign.Start)
            
            // 评论入口
            Row() {
              Row({ space: 8 }) {
                Text('💬')
                  .fontSize(18)
                Text('书评')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Constant.TEXT_COLOR)
              }
              
              Blank()
              
              Row({ space: 4 }) {
                if (this.book.rating > 0) {
                  Text('★')
                    .fontSize(14)
                    .fontColor('#FFB800')
                  Text(`${this.book.rating}`)
                    .fontSize(14)
                    .fontColor('#FFB800')
                    .fontWeight(FontWeight.Medium)
                }
                Text('查看全部 >')
                  .fontSize(14)
                  .fontColor(Constant.TEXT_COLOR_SECONDARY)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ top: 12, left: 16, right: 16 })
            .onClick(() => {
              router.pushUrl({
                url: 'pages/CommentPage',
                params: {
                  bookId: this.bookId,
                  bookTitle: this.book.title
                }
              });
            })
            
            // 章节列表
            Column() {
              Row() {
                Text('章节目录')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                
                Blank()
                
                Text(`共${this.chapterList.length}章`)
                  .fontSize(14)
                  .fontColor(Constant.TEXT_COLOR_SECONDARY)
              }
              .width('100%')
              .margin({ bottom: 12 })
              
              ForEach(this.chapterList, (chapter: Chapter) => {
                Row() {
                  Text(`第${chapter.chapterNumber}章`)
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .width(80)
                  
                  Text(chapter.chapterTitle)
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR)
                    .layoutWeight(1)
                    .maxLines(1)
                }
                .width('100%')
                .height(44)
                .onClick(() => {
                  this.goToChapter(chapter);
                })
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ top: 12, left: 16, right: 16, bottom: 80 })
            .alignItems(HorizontalAlign.Start)
          }
        }
        .width('100%')
        .layoutWeight(1)
      }
      
      // 底部操作栏 - 渐变按钮 + 点击动效
      Row({ space: 16 }) {
        Button(this.isInBookshelf ? '✅ 已在书架' : '➕ 加入书架')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.isInBookshelf ? Constant.TEXT_COLOR_DISABLED : Constant.SUCCESS_COLOR)
          .backgroundColor(this.isInBookshelf ? '#F5F5F5' : 'rgba(82, 196, 26, 0.1)')
          .border({ width: 1, color: this.isInBookshelf ? '#E0E0E0' : Constant.SUCCESS_COLOR })
          .borderRadius(25)
          .height(50)
          .layoutWeight(1)
          .enabled(!this.isInBookshelf)
          .scale({ x: this.btnScale1, y: this.btnScale1 })
          .onClick(() => {
            this.addToBookshelf();
          })
          .onTouch((event: TouchEvent) => {
            if (!this.isInBookshelf) {
              if (event.type === TouchType.Down) {
                animateTo({ duration: 100 }, () => { this.btnScale1 = 0.95; });
              } else {
                animateTo({ duration: 150 }, () => { this.btnScale1 = 1.0; });
              }
            }
          })
        
        Button('开始阅读')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .linearGradient({
            angle: 90,
            colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
          })
          .borderRadius(25)
          .height(50)
          .layoutWeight(1)
          .shadow({
            radius: 10,
            color: Constant.SHADOW_COLOR,
            offsetY: 4
          })
          .scale({ x: this.btnScale2, y: this.btnScale2 })
          .onClick(() => {
            if (this.chapterList.length > 0) {
              this.goToChapter(this.chapterList[0]);
            }
          })
          .onTouch((event: TouchEvent) => {
            if (event.type === TouchType.Down) {
              animateTo({ duration: 100 }, () => { this.btnScale2 = 0.95; });
            } else {
              animateTo({ duration: 150 }, () => { this.btnScale2 = 1.0; });
            }
          })
      }
      .width('100%')
      .height(80)
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor(Color.White)
      .shadow({
        radius: 10,
        color: 'rgba(0, 0, 0, 0.05)',
        offsetY: -4
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
