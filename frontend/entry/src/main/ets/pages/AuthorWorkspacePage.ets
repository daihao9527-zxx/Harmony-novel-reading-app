import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { AuthorService, RejectionRecord } from '../services/AuthorService';
import { BookService } from '../services/BookService';
import { Book } from '../models/Book';
import { Chapter } from '../models/Chapter';
import { LoadingView } from '../components/LoadingView';
import { EmptyView } from '../components/EmptyView';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';

/**
 * 作者创作中心页面
 * 参考起点中文网、番茄小说等主流平台设计
 */
@Entry
@Component
struct AuthorWorkspacePage {
  @State currentTabIndex: number = 0;
  @State allBooks: Book[] = [];           // 所有作品
  @State notifications: RejectionRecord[] = []; // 通知消息（审核结果等）
  @State unreadCount: number = 0;         // 未读消息数量
  @State isLoading: boolean = false;
  @State selectedBook: Book | null = null;
  @State chapterList: Chapter[] = [];
  @State showBookDetail: boolean = false;
  @State showRejectReason: boolean = false; // 显示驳回原因弹窗
  @State currentRejectReason: string = '';  // 当前驳回原因

  aboutToAppear() {
    this.loadAllBooks();
    this.loadNotifications();
  }

  onPageShow() {
    // 页面显示时刷新数据
    this.loadAllBooks();
    this.loadNotifications(); // 刷新通知，更新未读数
    // 如果当前在章节管理页面，也刷新章节列表
    if (this.showBookDetail && this.selectedBook) {
      this.loadChapterList(this.selectedBook.bookId);
    }
  }

  /**
   * 加载所有作品
   */
  async loadAllBooks() {
    this.isLoading = true;

    try {
      const response = await AuthorService.getAuthorBooks();

      if (response.isSuccess() && response.data) {
        this.allBooks = response.data.map((item: Book) => new Book(item));
        console.info(`[AuthorWorkspace] Loaded ${this.allBooks.length} books`);
      }
    } catch (error) {
      console.error('Load books failed:', error);
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 加载通知消息
   */
  async loadNotifications() {
    try {
      const response = await AuthorService.getRejectionRecords();
      if (response.isSuccess() && response.data) {
        this.notifications = response.data;
        // 计算未读消息数量（对比上次已读的数量）
        const lastReadCount = AppStorage.get<number>('lastReadNotificationCount') || 0;
        this.unreadCount = Math.max(0, this.notifications.length - lastReadCount);
        console.info(`[AuthorWorkspace] Notifications: ${this.notifications.length}, Unread: ${this.unreadCount}`);
      }
    } catch (error) {
      console.error('Load notifications failed:', error);
    }
  }

  /**
   * 标记消息为已读（切换到审核消息Tab时调用）
   */
  markNotificationsAsRead() {
    AppStorage.setOrCreate('lastReadNotificationCount', this.notifications.length);
    this.unreadCount = 0;
  }

  /**
   * 获取状态标签颜色
   */
  getStatusColor(status: string): ResourceColor {
    switch (status) {
      case '审核中': return '#FF9800';     // 橙色
      case '已打回': return '#F44336';     // 红色
      case '连载中': return Constant.PRIMARY_COLOR; // 主题色
      case '完结': return Constant.SUCCESS_COLOR;   // 绿色
      default: return Constant.TEXT_COLOR_SECONDARY;
    }
  }

  /**
   * 获取状态背景色
   */
  getStatusBgColor(status: string): ResourceColor {
    switch (status) {
      case '审核中': return '#FFF3E0';
      case '已打回': return '#FFEBEE';
      case '连载中': return '#E3F2FD';
      case '完结': return '#E8F5E9';
      default: return '#F5F5F5';
    }
  }

  /**
   * 获取状态显示文本
   */
  getStatusText(status: string): string {
    switch (status) {
      case '审核中': return '⏳ 审核中';
      case '已打回': return '❌ 已驳回';
      case '连载中': return '📖 连载中';
      case '完结': return '✅ 已完结';
      default: return status;
    }
  }

  /**
   * 查看作品详情/管理章节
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
   * 返回作品列表
   */
  backToBookList() {
    this.showBookDetail = false;
    this.selectedBook = null;
    this.chapterList = [];
  }

  /**
   * 查看驳回原因
   */
  viewRejectReason(book: Book) {
    this.currentRejectReason = book.rejectReason || '未提供具体原因';
    this.showRejectReason = true;
  }

  /**
   * 编辑图书信息
   */
  editBook(book: Book) {
    router.pushUrl({
      url: 'pages/EditBookPage',
      params: {
        bookId: book.bookId,
        bookTitle: book.title
      }
    });
  }

  /**
   * 重新提交审核
   */
  resubmitBook(book: Book) {
    promptAction.showDialog({
      title: '重新提交审核',
      message: `确定要将《${book.title}》重新提交审核吗？`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '提交', color: Constant.PRIMARY_COLOR }
      ]
    }, async (err, data) => {
      if (data.index === 1) {
        try {
          // 调用重新提交API
          const response = await AuthorService.updateBook(
            book.bookId,
            book.title,
            book.description,
            book.categoryId,
            book.coverUrl
          );
          if (response.isSuccess()) {
            ToastUtil.success('已重新提交审核');
            await this.loadAllBooks();
          } else {
            ToastUtil.error(response.message || '提交失败');
          }
        } catch (error) {
          ToastUtil.error('提交失败');
        }
      }
    });
  }

  /**
   * 删除图书
   */
  deleteBook(book: Book) {
    promptAction.showDialog({
      title: '删除作品',
      message: `确定要删除《${book.title}》吗？删除后将无法恢复。`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '删除', color: '#FF4D4F' }
      ]
    }, async (err, data) => {
      if (data.index === 1) {
        try {
          const response = await AuthorService.deleteBook(book.bookId);
          if (response.isSuccess()) {
            ToastUtil.success('作品已删除');
            this.allBooks = this.allBooks.filter(b => b.bookId !== book.bookId);
          } else {
            ToastUtil.error(response.message || '删除失败');
          }
        } catch (error) {
          ToastUtil.error('删除失败');
        }
      }
    });
  }

  /**
   * 添加新章节
   */
  addNewChapter() {
    if (this.selectedBook) {
      router.pushUrl({
        url: 'pages/AddChapterPage',
        params: {
          bookId: this.selectedBook.bookId,
          bookTitle: this.selectedBook.title
        }
      });
    }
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
   * 编辑章节（用于修改被打回的章节）
   */
  editChapter(chapter: Chapter) {
    router.pushUrl({
      url: 'pages/EditChapterPage',
      params: {
        chapterId: chapter.chapterId,
        bookId: this.selectedBook?.bookId,
        chapterNumber: chapter.chapterNumber,
        chapterTitle: chapter.chapterTitle,
        rejectReason: chapter.rejectReason || ''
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
    }, async (err, data) => {
      if (data.index === 1) {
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
          ToastUtil.error('删除失败');
        }
      }
    });
  }

  /**
   * 获取图片资源
   */
  getImageResource(book: Book): string | Resource {
    if (!book.coverUrl) {
      return 'https://picsum.photos/seed/default/400/600';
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
  @Builder TabBuilder(index: number, name: string, count?: number) {
    Row() {
      Text(name)
        .fontSize(16)
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentTabIndex === index ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)

      if (count !== undefined && count > 0) {
        Text(`${count}`)
          .fontSize(12)
          .fontColor(Color.White)
          .backgroundColor(Constant.ERROR_COLOR)
          .borderRadius(10)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .margin({ left: 4 })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建作品卡片
   */
  @Builder BookCardBuilder(book: Book) {
    Column() {
      Row() {
        // 封面
        Image(this.getImageResource(book))
          .width(80)
          .height(110)
          .objectFit(ImageFit.Cover)
          .borderRadius(8)
          .alt($r('app.media.img'))

        // 图书信息
        Column({ space: 8 }) {
          // 书名 + 状态标签
          Row() {
            Text(book.title)
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constant.TEXT_COLOR)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)

            Text(this.getStatusText(book.status))
              .fontSize(12)
              .fontColor(this.getStatusColor(book.status))
              .backgroundColor(this.getStatusBgColor(book.status))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
          }
          .width('100%')

          // 统计信息
          Text(`${book.totalChapters}章 · ${book.views}阅读`)
            .fontSize(13)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)

          // 分类
          Text(book.categoryName || '未分类')
            .fontSize(12)
            .fontColor(Constant.TEXT_COLOR_DISABLED)

          // 操作按钮区域 - 根据状态显示不同按钮
          Column({ space: 6 }) {
            if (book.status === '审核中') {
              // 审核中：只能查看
              Row() {
                Button('查看')
                  .fontSize(13)
                  .height(32)
                  .backgroundColor('#E0E0E0')
                  .fontColor(Constant.TEXT_COLOR_SECONDARY)
                  .onClick(() => this.viewBookDetail(book))
              }
              .width('100%')
              .justifyContent(FlexAlign.End)
            } else if (book.status === '已打回') {
              // 已驳回：上方显示原因，下方显示操作按钮
              Row() {
                Text('💬 点击查看驳回原因')
                  .fontSize(12)
                  .fontColor('#F44336')
                  .onClick(() => this.viewRejectReason(book))
              }
              .width('100%')
              .justifyContent(FlexAlign.End)

              Row({ space: 8 }) {
                Button('管理章节')
                  .fontSize(13)
                  .height(32)
                  .backgroundColor(Constant.PRIMARY_COLOR)
                  .onClick(() => this.viewBookDetail(book))

                Button('重新提交')
                  .fontSize(13)
                  .height(32)
                  .backgroundColor(Constant.SUCCESS_COLOR)
                  .onClick(() => this.resubmitBook(book))
              }
              .width('100%')
              .justifyContent(FlexAlign.End)
            } else {
              // 连载中/完结：管理章节
              Row({ space: 8 }) {
                Button('管理章节')
                  .fontSize(13)
                  .height(32)
                  .backgroundColor(Constant.PRIMARY_COLOR)
                  .onClick(() => this.viewBookDetail(book))

                Button('编辑')
                  .fontSize(13)
                  .height(32)
                  .backgroundColor('#E3F2FD')
                  .fontColor(Constant.PRIMARY_COLOR)
                  .onClick(() => this.editBook(book))
              }
              .width('100%')
              .justifyContent(FlexAlign.End)
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.End)
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .layoutWeight(1)
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#10000000',
        offsetY: 2
      })
    }
    .width('100%')
  }

  /**
   * 通知卡片构建器
   */
  @Builder NotificationCardBuilder(record: RejectionRecord) {
    Row() {
      // 图标
      Text(record.itemType === 'book' ? '📚' : '📄')
        .fontSize(28)
        .width(48)

      // 内容
      Column({ space: 6 }) {
        Row() {
          Text(record.itemTitle)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .layoutWeight(1)

          Text(record.itemType === 'book' ? '图书' : '章节')
            .fontSize(11)
            .fontColor(Color.White)
            .backgroundColor('#FF9800')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
        }
        .width('100%')

        Text(`驳回原因：${record.reason}`)
          .fontSize(14)
          .fontColor(Constant.TEXT_COLOR_SECONDARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(record.rejectTime)
          .fontSize(12)
          .fontColor(Constant.TEXT_COLOR_DISABLED)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        // 返回按钮 - 始终显示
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

        Text(this.showBookDetail ? (this.selectedBook?.title || '作品详情') : '创作中心')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constant.TEXT_COLOR)
          .margin({ left: 12 })

        Blank()

        // 创建新书按钮（仅在列表页显示）
        if (!this.showBookDetail) {
          Row() {
            Text('✏️')
              .fontSize(14)
            Text(' 写新书')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
          }
          .height(36)
          .padding({ left: 14, right: 16 })
          .backgroundColor(Constant.PRIMARY_COLOR)
          .borderRadius(18)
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
        // 作品列表视图
        Tabs({ barPosition: BarPosition.Start }) {
          // 全部作品 Tab
          TabContent() {
            Column() {
              if (this.isLoading) {
                LoadingView()
              } else if (this.allBooks.length === 0) {
                Column() {
                  Text('📝')
                    .fontSize(64)
                    .margin({ bottom: 16 })
                  Text('还没有作品')
                    .fontSize(16)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .margin({ bottom: 8 })
                  Text('点击右上角开始创作吧！')
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_DISABLED)
                }
                .width('100%')
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
              } else {
                List() {
                  ForEach(this.allBooks, (book: Book) => {
                    ListItem() {
                      this.BookCardBuilder(book)
                    }
                    .margin({ left: 16, right: 16, top: 12 })
                  })
                }
                .width('100%')
                .layoutWeight(1)
                .padding({ bottom: 20 })
              }
            }
            .width('100%')
            .height('100%')
            .backgroundColor(Constant.BACKGROUND_COLOR)
          }
          .tabBar(this.TabBuilder(0, '全部作品', undefined))

          // 消息通知 Tab
          TabContent() {
            Column() {
              if (this.notifications.length === 0) {
                Column() {
                  Text('🔔')
                    .fontSize(64)
                    .margin({ bottom: 16 })
                  Text('暂无消息')
                    .fontSize(16)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                }
                .width('100%')
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
              } else {
                List() {
                  ForEach(this.notifications, (record: RejectionRecord) => {
                    ListItem() {
                      this.NotificationCardBuilder(record)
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
          .tabBar(this.TabBuilder(1, '审核消息', this.unreadCount))
        }
        .width('100%')
        .layoutWeight(1)
        .barMode(BarMode.Fixed)
        .onChange((index: number) => {
          this.currentTabIndex = index;
          // 切换到审核消息Tab时，标记为已读
          if (index === 1) {
            this.markNotificationsAsRead();
          }
        })
      } else {
        // 作品详情视图（章节管理）
        Column() {
          Scroll() {
            Column() {
              // 图书信息卡片
              Row() {
                Image(this.getImageResource(this.selectedBook!))
                  .width(90)
                  .height(130)
                  .objectFit(ImageFit.Cover)
                  .borderRadius(8)
                  .alt($r('app.media.img'))

                Column({ space: 8 }) {
                  Text(this.selectedBook!.title)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .maxLines(2)

                  Text(this.getStatusText(this.selectedBook!.status))
                    .fontSize(13)
                    .fontColor(this.getStatusColor(this.selectedBook!.status))
                    .backgroundColor(this.getStatusBgColor(this.selectedBook!.status))
                    .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                    .borderRadius(4)

                  Text(`${this.selectedBook!.totalChapters}章 · ${this.selectedBook!.views}阅读`)
                    .fontSize(13)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)

                  Text(this.selectedBook!.categoryName || '未分类')
                    .fontSize(12)
                    .fontColor(Constant.TEXT_COLOR_DISABLED)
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

              // 章节列表标题
              Row() {
                Text('章节目录')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)

                Blank()

                Text(`共${this.chapterList.length}章`)
                  .fontSize(14)
                  .fontColor(Constant.TEXT_COLOR_SECONDARY)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 20, bottom: 12 })

              // 章节列表
              Column() {
                if (this.chapterList.length === 0) {
                  Column() {
                    Text('📖')
                      .fontSize(48)
                      .margin({ bottom: 12 })
                    Text('还没有章节')
                      .fontSize(14)
                      .fontColor(Constant.TEXT_COLOR_SECONDARY)
                  }
                  .width('100%')
                  .padding({ top: 40, bottom: 40 })
                } else {
                  ForEach(this.chapterList, (chapter: Chapter, index: number) => {
                    Row() {
                      // 章节序号
                      Text(`${chapter.chapterNumber}`)
                        .fontSize(14)
                        .fontColor(Constant.TEXT_COLOR_DISABLED)
                        .width(32)
                        .textAlign(TextAlign.Center)

                      // 章节标题和状态
                      Column({ space: 4 }) {
                        Row({ space: 6 }) {
                          Text(chapter.chapterTitle)
                            .fontSize(15)
                            .fontColor(chapter.status === '已打回' ? Constant.ERROR_COLOR : Constant.TEXT_COLOR)
                            .maxLines(1)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                            .layoutWeight(1)

                          // 章节状态标签
                          if (chapter.status === '已打回') {
                            Text('已下架')
                              .fontSize(10)
                              .fontColor(Color.White)
                              .backgroundColor(Constant.ERROR_COLOR)
                              .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                              .borderRadius(4)
                          } else if (chapter.status === '审核中') {
                            Text('审核中')
                              .fontSize(10)
                              .fontColor(Color.White)
                              .backgroundColor('#FF9800')
                              .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                              .borderRadius(4)
                          }
                        }
                        .width('100%')

                        // 字数和打回原因
                        if (chapter.status === '已打回' && chapter.rejectReason) {
                          Text(`原因：${chapter.rejectReason}`)
                            .fontSize(11)
                            .fontColor(Constant.ERROR_COLOR)
                            .maxLines(1)
                            .textOverflow({ overflow: TextOverflow.Ellipsis })
                        } else {
                          Text(`${chapter.wordCount || 0}字`)
                            .fontSize(12)
                            .fontColor(Constant.TEXT_COLOR_DISABLED)
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                      .margin({ left: 8 })

                      // 操作按钮
                      Row({ space: 8 }) {
                        if (chapter.status === '已打回') {
                          Text('编辑')
                            .fontSize(13)
                            .fontColor(Constant.PRIMARY_COLOR)
                            .onClick(() => this.editChapter(chapter))
                        } else {
                          Text('查看')
                            .fontSize(13)
                            .fontColor(Constant.PRIMARY_COLOR)
                            .onClick(() => this.goToChapter(chapter))
                        }

                        Text('删除')
                          .fontSize(13)
                          .fontColor(Constant.ERROR_COLOR)
                          .onClick(() => this.deleteChapter(chapter))
                      }
                    }
                    .width('100%')
                    .padding({ top: 14, bottom: 14, left: 12, right: 12 })
                    .backgroundColor(index % 2 === 0 ? '#FAFAFA' : Color.White)
                  })
                }
              }
              .width('100%')
              .backgroundColor(Color.White)
              .borderRadius(12)
              .margin({ left: 16, right: 16, bottom: 100 })
            }
          }
          .width('100%')
          .layoutWeight(1)

          // 底部添加章节按钮（已打回的图书也可以添加/编辑章节）
          if (this.selectedBook && (this.selectedBook.status === '连载中' || this.selectedBook.status === '完结' || this.selectedBook.status === '已打回')) {
            Column() {
              Button('✏️ 添加新章节')
                .fontSize(16)
                .fontColor(Color.White)
                .backgroundColor(Constant.PRIMARY_COLOR)
                .borderRadius(25)
                .width('90%')
                .height(50)
                .onClick(() => this.addNewChapter())
            }
            .width('100%')
            .padding({ top: 12, bottom: 30 })
            .backgroundColor(Color.White)
            .shadow({
              radius: 10,
              color: '#20000000',
              offsetY: -2
            })
          }
        }
        .width('100%')
        .height('100%')
      }

      // 驳回原因弹窗
      if (this.showRejectReason) {
        this.RejectReasonDialog()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }

  /**
   * 驳回原因弹窗
   */
  @Builder
  RejectReasonDialog() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#80000000')
        .onClick(() => {
          this.showRejectReason = false;
        })

      Column() {
        Text('❌ 审核未通过')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constant.ERROR_COLOR)
          .margin({ bottom: 16 })

        Text('驳回原因')
          .fontSize(14)
          .fontColor(Constant.TEXT_COLOR_SECONDARY)
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 8 })

        Text(this.currentRejectReason)
          .fontSize(15)
          .fontColor(Constant.TEXT_COLOR)
          .lineHeight(24)
          .width('100%')
          .padding(12)
          .backgroundColor('#FFF8F8')
          .borderRadius(8)
          .margin({ bottom: 20 })

        Text('请根据以上原因修改后重新提交审核')
          .fontSize(13)
          .fontColor(Constant.TEXT_COLOR_DISABLED)
          .margin({ bottom: 20 })

        Button('我知道了')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor(Constant.PRIMARY_COLOR)
          .width('100%')
          .height(44)
          .borderRadius(22)
          .onClick(() => {
            this.showRejectReason = false;
          })
      }
      .width('85%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
  }
}
