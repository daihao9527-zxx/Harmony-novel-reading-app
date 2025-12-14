import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { BookService } from '../services/BookService';
import { AdminService } from '../services/AdminService';
import { Book } from '../models/Book';
import { Chapter } from '../models/Chapter';
import { LoadingView } from '../components/LoadingView';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';

/**
 * 管理员图书审核详情页
 * 设计理念：整本书审核，不逐章审核
 */
@Entry
@Component
struct AdminBookReviewPage {
  @State book: Book = new Book();
  @State chapterList: Chapter[] = [];
  @State isLoading: boolean = false;
  @State showRejectDialog: boolean = false;
  @State rejectReason: string = '';
  @State selectedChapterIndex: number = 0; // 当前查看的章节索引

  private bookId: number = 0;

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.bookId = params['bookId'] as number;
    this.loadBookDetail();
    this.loadChapterList();
  }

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
   * 通过审核
   */
  approveBook() {
    promptAction.showDialog({
      title: '✅ 通过审核',
      message: `确定要通过《${this.book.title}》的审核吗？\n\n通过后该书将立即上架。`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '通过', color: Constant.SUCCESS_COLOR }
      ]
    }, async (err, data) => {
      if (data.index === 1) {
        try {
          const response = await AdminService.approveBook(this.bookId);
          if (response.isSuccess()) {
            ToastUtil.success('审核通过，图书已上架');
            router.back();
          } else {
            ToastUtil.error(response.message || '操作失败');
          }
        } catch (error) {
          ToastUtil.error('操作失败');
        }
      }
    });
  }

  /**
   * 驳回审核
   */
  rejectBook() {
    this.rejectReason = '';
    this.showRejectDialog = true;
  }

  async performRejectBook() {
    if (!this.rejectReason.trim()) {
      ToastUtil.error('请输入驳回原因');
      return;
    }

    try {
      const response = await AdminService.rejectBook(this.bookId, this.rejectReason);
      if (response.isSuccess()) {
        ToastUtil.success('已驳回');
        this.showRejectDialog = false;
        router.back();
      } else {
        ToastUtil.error(response.message || '操作失败');
      }
    } catch (error) {
      ToastUtil.error('操作失败');
    }
  }

  /**
   * 查看章节内容
   */
  viewChapter(chapter: Chapter) {
    router.pushUrl({
      url: 'pages/ChapterPage',
      params: {
        chapterId: chapter.chapterId,
        bookId: this.bookId
      }
    });
  }

  getImageResource(): string | Resource {
    if (!this.book.coverUrl) {
      return 'https://picsum.photos/seed/default/400/600';
    }
    if (this.book.coverUrl.startsWith('base/media/')) {
      const resourceName = this.book.coverUrl.replace('base/media/', '').replace('.png', '').replace('.jpg', '');
      return $r(`app.media.${resourceName}`);
    }
    return this.book.coverUrl;
  }

  build() {
    Stack() {
      Column() {
        // 顶部导航栏
        Row() {
          Row() {
            Text('←')
              .fontSize(20)
              .fontColor(Constant.TEXT_COLOR)
          }
          .width(40)
          .height(40)
          .justifyContent(FlexAlign.Center)
          .borderRadius(20)
          .backgroundColor('#F5F5F5')
          .onClick(() => router.back())

          Text('审核图书')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 12 })

          Blank()

          // 审核状态标签
          if (this.book.status === '审核中') {
            Text('⏳ 待审核')
              .fontSize(13)
              .fontColor('#FF9800')
              .backgroundColor('#FFF3E0')
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .borderRadius(12)
          }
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
              Column() {
                Row() {
                  Image(this.getImageResource())
                    .width(100)
                    .height(140)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(8)
                    .alt($r('app.media.img'))

                  Column({ space: 10 }) {
                    Text(this.book.title)
                      .fontSize(20)
                      .fontWeight(FontWeight.Bold)
                      .maxLines(2)

                    Row() {
                      Text('作者：')
                        .fontSize(14)
                        .fontColor(Constant.TEXT_COLOR_SECONDARY)
                      Text(this.book.author)
                        .fontSize(14)
                        .fontColor(Constant.TEXT_COLOR)
                    }

                    Row() {
                      Text('分类：')
                        .fontSize(14)
                        .fontColor(Constant.TEXT_COLOR_SECONDARY)
                      Text(this.book.categoryName || '未分类')
                        .fontSize(14)
                        .fontColor(Constant.PRIMARY_COLOR)
                    }

                    Text(`共 ${this.book.totalChapters} 章`)
                      .fontSize(13)
                      .fontColor(Constant.TEXT_COLOR_DISABLED)
                  }
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 16 })
                  .layoutWeight(1)
                }
                .width('100%')

                // 简介
                Column() {
                  Text('作品简介')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .margin({ bottom: 8 })

                  Text(this.book.description || '暂无简介')
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR)
                    .lineHeight(22)
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .margin({ top: 16 })
                .padding({ top: 16 })
                .border({ width: { top: 1 }, color: '#F0F0F0' })
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .margin({ top: 16, left: 16, right: 16 })

              // 章节列表
              Column() {
                Row() {
                  Text('📖 章节目录')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)

                  Blank()

                  Text(`共${this.chapterList.length}章`)
                    .fontSize(13)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                }
                .width('100%')
                .margin({ bottom: 12 })

                if (this.chapterList.length === 0) {
                  Text('暂无章节')
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_DISABLED)
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .padding({ top: 30, bottom: 30 })
                } else {
                  ForEach(this.chapterList, (chapter: Chapter, index: number) => {
                    Row() {
                      // 章节序号
                      Column() {
                        Text(`${chapter.chapterNumber}`)
                          .fontSize(14)
                          .fontColor(Color.White)
                      }
                      .width(28)
                      .height(28)
                      .borderRadius(14)
                      .backgroundColor(Constant.PRIMARY_COLOR)
                      .justifyContent(FlexAlign.Center)

                      // 章节标题
                      Column({ space: 4 }) {
                        Text(chapter.chapterTitle)
                          .fontSize(15)
                          .fontColor(Constant.TEXT_COLOR)
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })

                        Text(`${chapter.wordCount || 0}字`)
                          .fontSize(12)
                          .fontColor(Constant.TEXT_COLOR_DISABLED)
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                      .margin({ left: 12 })

                      // 查看按钮
                      Text('查看内容 ›')
                        .fontSize(13)
                        .fontColor(Constant.PRIMARY_COLOR)
                        .onClick(() => this.viewChapter(chapter))
                    }
                    .width('100%')
                    .padding({ top: 14, bottom: 14 })
                    .border({ width: { bottom: index < this.chapterList.length - 1 ? 1 : 0 }, color: '#F5F5F5' })
                  })
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .margin({ top: 12, left: 16, right: 16, bottom: 120 })
              .alignItems(HorizontalAlign.Start)
            }
          }
          .width('100%')
          .layoutWeight(1)
        }

        // 底部审核操作栏
        if (this.book.status === '审核中') {
          Row({ space: 16 }) {
            // 驳回按钮
            Button('❌ 驳回')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor(Constant.ERROR_COLOR)
              .borderRadius(25)
              .layoutWeight(1)
              .height(50)
              .onClick(() => this.rejectBook())

            // 通过按钮
            Button('✅ 通过审核')
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor(Constant.SUCCESS_COLOR)
              .borderRadius(25)
              .layoutWeight(1)
              .height(50)
              .onClick(() => this.approveBook())
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 12, bottom: 30 })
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
      .backgroundColor(Constant.BACKGROUND_COLOR)

      // 驳回弹窗
      if (this.showRejectDialog) {
        this.RejectDialog()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  RejectDialog() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#80000000')
        .onClick(() => {
          this.showRejectDialog = false;
        })

      Column() {
        Text('❌ 驳回审核')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constant.ERROR_COLOR)
          .margin({ bottom: 8 })

        Text(`《${this.book.title}》`)
          .fontSize(15)
          .fontColor(Constant.TEXT_COLOR_SECONDARY)
          .margin({ bottom: 20 })

        Column() {
          Text('驳回原因（必填）')
            .fontSize(14)
            .fontColor(Constant.TEXT_COLOR)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextArea({ placeholder: '请输入驳回原因，作者将收到此反馈...', text: this.rejectReason })
            .width('100%')
            .height(120)
            .fontSize(14)
            .backgroundColor('#F8F8F8')
            .borderRadius(8)
            .placeholderFont({ size: 14 })
            .maxLength(500)
            .onChange((value: string) => {
              this.rejectReason = value;
            })
        }
        .width('100%')
        .margin({ bottom: 24 })

        Row({ space: 12 }) {
          Button('取消')
            .fontSize(16)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)
            .backgroundColor('#F0F0F0')
            .borderRadius(22)
            .layoutWeight(1)
            .height(44)
            .onClick(() => {
              this.showRejectDialog = false;
            })

          Button('确定驳回')
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor(Constant.ERROR_COLOR)
            .borderRadius(22)
            .layoutWeight(1)
            .height(44)
            .onClick(() => {
              this.performRejectBook();
            })
        }
        .width('100%')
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
