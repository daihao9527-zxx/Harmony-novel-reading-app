import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { BookService } from '../services/BookService';
import { AuthorService, RejectionRecord } from '../services/AuthorService';
import { Book } from '../models/Book';
import { Chapter } from '../models/Chapter';
import { LoadingView } from '../components/LoadingView';
import { EmptyView } from '../components/EmptyView';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';

/**
 * 作者图书管理页面
 */
@Entry
@Component
struct AuthorBooksPage {
  @State currentTabIndex: number = 0;
  @State reviewingBooks: Book[] = []; // 审核中的图书
  @State publishedBooks: Book[] = []; // 已上架的图书
  @State rejectionRecords: RejectionRecord[] = []; // 打回记录
  @State isLoading: boolean = false;
  @State selectedBook: Book | null = null;
  @State chapterList: Chapter[] = [];
  @State showBookDetail: boolean = false;
  
  aboutToAppear() {
    this.loadReviewingBooks();
    this.loadPublishedBooks();
    this.loadRejectionRecords();
  }
  
  /**
   * 加载审核中的图书列表
   */
  async loadReviewingBooks() {
    this.isLoading = true;
    
    try {
      // 使用作者专用API获取当前作者审核中的图书
      const response = await AuthorService.getReviewingBooks();
      
      if (response.isSuccess() && response.data) {
        this.reviewingBooks = response.data.map((item: Book) => new Book(item));
        console.info(`[AuthorBooksPage] Loaded ${this.reviewingBooks.length} reviewing books`);
      }
    } catch (error) {
      console.error('Load reviewing books failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 加载已上架的图书列表
   */
  async loadPublishedBooks() {
    this.isLoading = true;
    
    try {
      // 使用作者专用API获取当前作者已上架的图书
      const response = await AuthorService.getPublishedBooks();
      
      if (response.isSuccess() && response.data) {
        this.publishedBooks = response.data.map((item: Book) => new Book(item));
        console.info(`[AuthorBooksPage] Loaded ${this.publishedBooks.length} published books`);
      }
    } catch (error) {
      console.error('Load published books failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 加载打回记录列表
   */
  async loadRejectionRecords() {
    this.isLoading = true;
    
    try {
      const response = await AuthorService.getRejectionRecords();
      if (response.isSuccess() && response.data) {
        this.rejectionRecords = response.data;
      }
    } catch (error) {
      console.error('Load rejection records failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 查看打回意见并修改
   */
  viewRejectionAndModify(record: RejectionRecord) {
    promptAction.showDialog({
      title: '打回意见',
      message: `原因：${record.reason}\n\n打回时间：${record.rejectTime}\n\n是否现在修改？`,
      buttons: [
        { text: '稍后', color: '#999999' },
        { text: '立即修改', color: Constant.PRIMARY_COLOR }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        // 跳转到修改页面
        if (record.itemType === 'book') {
          // 跳转到图书编辑页
          router.pushUrl({
            url: 'pages/EditBookPage',
            params: {
              bookId: record.itemId,
              bookTitle: record.itemTitle,
              rejectReason: record.reason
            }
          });
        } else {
          // 跳转到章节编辑页
          router.pushUrl({
            url: 'pages/EditChapterPage',
            params: {
              chapterId: record.itemId,
              chapterTitle: record.itemTitle,
              rejectReason: record.reason
            }
          });
        }
      }
    });
  }
  
  /**
   * 获取当前Tab的图书列表
   */
  getCurrentBookList(): Book[] {
    return this.currentTabIndex === 0 ? this.reviewingBooks : this.publishedBooks;
  }
  
  /**
   * 查看图书详情
   */
  async viewBookDetail(book: Book) {
    this.selectedBook = book;
    await this.loadChapterList(book.bookId);
    this.showBookDetail = true;
  }
  
  /**
   * 加载章节列表
   */
  async loadChapterList(bookId: number) {
    try {
      const response = await BookService.getChapterList(bookId);
      
      if (response.isSuccess() && response.data) {
        this.chapterList = response.data.map(item => new Chapter(item));
      }
    } catch (error) {
      console.error('Load chapter list failed:', error);
    }
  }
  
  /**
   * 返回图书列表
   */
  backToBookList() {
    this.showBookDetail = false;
    this.selectedBook = null;
    this.chapterList = [];
  }
  
  /**
   * 查看章节
   */
  goToChapter(chapter: Chapter) {
    router.pushUrl({
      url: 'pages/ChapterPage',
      params: {
        chapterId: chapter.chapterId,
        bookId: this.selectedBook?.bookId
      }
    });
  }
  
  /**
   * 删除章节
   */
  deleteChapter(chapter: Chapter) {
    promptAction.showDialog({
      title: '删除章节',
      message: `确定要删除"第${chapter.chapterNumber}章 ${chapter.chapterTitle}"吗？`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '删除', color: '#FF4D4F' }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        this.performDeleteChapter(chapter);
      }
    });
  }
  
  /**
   * 执行删除章节
   */
  async performDeleteChapter(chapter: Chapter) {
    try {
      const response = await AuthorService.deleteChapter(chapter.chapterId);
      if (response.isSuccess()) {
        ToastUtil.success('章节已删除');
        if (this.selectedBook) {
          await this.loadChapterList(this.selectedBook.bookId);
        }
      } else {
        ToastUtil.error(response.message || '删除失败');
      }
    } catch (error) {
      console.error('Delete chapter failed:', error);
      ToastUtil.error('删除失败');
    }
  }
  
  /**
   * 添加新章节
   */
  addNewChapter() {
    if (this.selectedBook) {
      router.pushUrl({
        url: 'pages/AddChapterPage',
        params: {
          bookId: this.selectedBook.bookId
        }
      });
    }
  }
  
  /**
   * 删除图书
   */
  deleteBook(book: Book) {
    promptAction.showDialog({
      title: '删除图书',
      message: `确定要删除"${book.title}"吗？删除后将无法恢复。`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '删除', color: '#FF4D4F' }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        this.performDeleteBook(book);
      }
    });
  }
  
  /**
   * 执行删除图书
   */
  async performDeleteBook(book: Book) {
    try {
      const response = await AuthorService.deleteBook(book.bookId);
      if (response.isSuccess()) {
        ToastUtil.success('图书已删除');
        
        // 从对应列表中移除
        if (this.currentTabIndex === 0) {
          this.reviewingBooks = this.reviewingBooks.filter(b => b.bookId !== book.bookId);
        } else {
          this.publishedBooks = this.publishedBooks.filter(b => b.bookId !== book.bookId);
        }
      } else {
        ToastUtil.error(response.message || '删除失败');
      }
    } catch (error) {
      console.error('Delete book failed:', error);
      ToastUtil.error('删除失败');
    }
  }
  
  /**
   * 获取图片资源
   */
  getImageResource(book: Book): string | Resource {
    if (!book.coverUrl) {
      return 'https://via.placeholder.com/400x600';
    }
    
    if (book.coverUrl.startsWith('base/media/')) {
      const resourceName = book.coverUrl.replace('base/media/', '').replace('.png', '').replace('.jpg', '');
      return $r(`app.media.${resourceName}`);
    }
    
    return book.coverUrl;
  }
  
  /**
   * Tab构建器
   */
  @Builder TabBuilder(index: number, name: string) {
    Column() {
      Text(name)
        .fontSize(16)
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentTabIndex === index ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
  
  /**
   * 构建图书列表项
   */
  @Builder BookListItemBuilder(book: Book) {
    Row() {
      // 封面
      Image(this.getImageResource(book))
        .width(60)
        .height(90)
        .objectFit(ImageFit.Cover)
        .borderRadius(4)
        .alt($r('app.media.img'))
      
      // 图书信息
      Column({ space: 6 }) {
        Text(book.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
        
        Text(`${book.totalChapters}章 · ${book.views}阅读`)
          .fontSize(12)
          .fontColor(Constant.TEXT_COLOR_DISABLED)
        
        Text(book.status)
          .fontSize(12)
          .fontColor(book.status === '审核中' ? '#FF9800' : 
            (book.status === '完结' ? Constant.SUCCESS_COLOR : Constant.PRIMARY_COLOR))
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
      .layoutWeight(1)
      
      // 操作按钮
      Row({ space: 8 }) {
        Button('管理')
          .fontSize(14)
          .height(32)
          .backgroundColor(Constant.PRIMARY_COLOR)
          .onClick(() => {
            this.viewBookDetail(book);
          })
        
        Button('删除')
          .fontSize(14)
          .height(32)
          .backgroundColor(Constant.ERROR_COLOR)
          .onClick(() => {
            this.deleteBook(book);
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(8)
  }
  
  build() {
    Column() {
      // 标题栏
      Row() {
        Text('←')
          .fontSize(22)
          .fontColor(Constant.TEXT_COLOR)
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(18)
          .backgroundColor('#F5F5F5')
          .onClick(() => {
            if (this.showBookDetail) {
              this.backToBookList();
            } else {
              router.back();
            }
          })
        
        Text(this.showBookDetail ? '图书详情' : '我的图书')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constant.TEXT_COLOR)
          .margin({ left: 12 })
        
        Blank()
        
        // 添加新书按钮（仅在列表页显示）
        if (!this.showBookDetail) {
          Row() {
            Text('➕')
              .fontSize(14)
              .fontColor(Color.White)
            Text(' 新书')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
          }
          .height(34)
          .padding({ left: 12, right: 14 })
          .backgroundColor(Constant.PRIMARY_COLOR)
          .borderRadius(17)
          .onClick(() => {
            router.pushUrl({ url: 'pages/AddBookPage' });
          })
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      
      if (!this.showBookDetail) {
        // 图书列表视图（Tab结构）
        Tabs({ barPosition: BarPosition.Start }) {
          // 审核中Tab
          TabContent() {
            Column() {
              if (this.isLoading) {
                LoadingView()
              } else if (this.reviewingBooks.length === 0) {
                EmptyView({ message: '暂无审核中的图书' })
              } else {
                List() {
                  ForEach(this.reviewingBooks, (book: Book) => {
                    ListItem() {
                      this.BookListItemBuilder(book)
                    }
                    .margin({ left: 16, right: 16, top: 12 })
                  })
                }
                .width('100%')
                .layoutWeight(1)
              }
            }
            .width('100%')
            .height('100%')
            .backgroundColor(Constant.BACKGROUND_COLOR)
          }
          .tabBar(this.TabBuilder(0, '审核中'))
          
          // 已上架Tab
          TabContent() {
            Column() {
              if (this.isLoading) {
                LoadingView()
              } else if (this.publishedBooks.length === 0) {
                EmptyView({ message: '暂无已上架的图书' })
              } else {
                List() {
                  ForEach(this.publishedBooks, (book: Book) => {
                    ListItem() {
                      this.BookListItemBuilder(book)
                    }
                    .margin({ left: 16, right: 16, top: 12 })
                  })
                }
                .width('100%')
                .layoutWeight(1)
              }
            }
            .width('100%')
            .height('100%')
            .backgroundColor(Constant.BACKGROUND_COLOR)
          }
          .tabBar(this.TabBuilder(1, '已上架'))
          
          // 审核进程Tab
          TabContent() {
            Column() {
              if (this.isLoading) {
                LoadingView()
              } else if (this.rejectionRecords.length === 0) {
                EmptyView({ message: '暂无打回记录' })
              } else {
                List() {
                  ForEach(this.rejectionRecords, (record: RejectionRecord) => {
                    ListItem() {
                      Row() {
                        // 类型标识
                        Column() {
                          Text(record.itemType === 'book' ? '📚' : '📄')
                            .fontSize(32)
                        }
                        .width(60)
                        .justifyContent(FlexAlign.Center)
                        
                        // 内容信息
                        Column({ space: 8 }) {
                          Row() {
                            Text(record.itemTitle)
                              .fontSize(16)
                              .fontWeight(FontWeight.Medium)
                              .maxLines(1)
                              .layoutWeight(1)
                            
                            Text(record.itemType === 'book' ? '图书' : '章节')
                              .fontSize(12)
                              .fontColor(Color.White)
                              .backgroundColor('#FF9800')
                              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                              .borderRadius(4)
                          }
                          .width('100%')
                          
                          Text(`打回原因：${record.reason}`)
                            .fontSize(14)
                            .fontColor(Constant.TEXT_COLOR_SECONDARY)
                            .maxLines(2)
                          
                          Text(`打回时间：${record.rejectTime}`)
                            .fontSize(12)
                            .fontColor(Constant.TEXT_COLOR_DISABLED)
                        }
                        .alignItems(HorizontalAlign.Start)
                        .layoutWeight(1)
                        .margin({ left: 12 })
                        
                        // 查看按钮
                        Button('查看并修改')
                          .fontSize(14)
                          .height(36)
                          .backgroundColor(Constant.PRIMARY_COLOR)
                          .onClick(() => {
                            this.viewRejectionAndModify(record);
                          })
                      }
                      .width('100%')
                      .padding(16)
                      .backgroundColor(Color.White)
                      .borderRadius(8)
                    }
                    .margin({ left: 16, right: 16, top: 12 })
                  })
                }
                .width('100%')
                .layoutWeight(1)
              }
            }
            .width('100%')
            .height('100%')
            .backgroundColor(Constant.BACKGROUND_COLOR)
          }
          .tabBar(this.TabBuilder(2, '审核进程'))
        }
        .width('100%')
        .layoutWeight(1)
        .barMode(BarMode.Fixed)
        .onChange((index: number) => {
          this.currentTabIndex = index;
        })
      } else {
        // 图书详情视图
        Column() {
          Scroll() {
            Column() {
              // 图书信息卡片
              Row() {
                // 封面
                Image(this.getImageResource(this.selectedBook!))
                  .width(100)
                  .height(150)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .alt($r('app.media.img'))
                
                // 基本信息
                Column({ space: 10 }) {
                  Text(this.selectedBook!.title)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .maxLines(2)
                  
                  Text(this.selectedBook!.author)
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                  
                  Text(`${this.selectedBook!.totalChapters}章 · ${this.selectedBook!.views}阅读`)
                    .fontSize(12)
                    .fontColor(Constant.TEXT_COLOR_DISABLED)
                  
                  Text(this.selectedBook!.status)
                    .fontSize(12)
                    .fontColor(this.selectedBook!.status === '完结' ? 
                      Constant.SUCCESS_COLOR : Constant.PRIMARY_COLOR)
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor('#F0F0F0')
                    .borderRadius(4)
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
                
                Text(this.selectedBook!.description || '暂无简介')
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
                    // 章节信息
                    Column({ space: 4 }) {
                      Text(`第${chapter.chapterNumber}章`)
                        .fontSize(14)
                        .fontColor(Constant.TEXT_COLOR_SECONDARY)
                      
                      Text(chapter.chapterTitle)
                        .fontSize(14)
                        .fontColor(Constant.TEXT_COLOR)
                        .maxLines(1)
                    }
                    .alignItems(HorizontalAlign.Start)
                    .layoutWeight(1)
                    
                    // 操作按钮
                    Row({ space: 8 }) {
                      Button('查看')
                        .fontSize(12)
                        .height(32)
                        .backgroundColor(Constant.PRIMARY_COLOR)
                        .onClick(() => {
                          this.goToChapter(chapter);
                        })
                      
                      Button('删除')
                        .fontSize(12)
                        .height(32)
                        .backgroundColor(Constant.ERROR_COLOR)
                        .onClick(() => {
                          this.deleteChapter(chapter);
                        })
                    }
                  }
                  .width('100%')
                  .padding({ top: 12, bottom: 12 })
                  .borderRadius(4)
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
          
          // 底部添加章节按钮
          Column() {
            Button('➕ 增加新章节')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor(Constant.PRIMARY_COLOR)
              .borderRadius(8)
              .width('90%')
              .height(50)
              .onClick(() => {
                this.addNewChapter();
              })
          }
          .width('100%')
          .padding({ top: 12, bottom: 30 })
          .backgroundColor(Constant.BACKGROUND_COLOR)
        }
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
