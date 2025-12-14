import router from '@ohos.router';
import picker from '@ohos.file.picker';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';
import { BookService } from '../services/BookService';
import { AuthorService, RejectedChapter } from '../services/AuthorService';

/**
 * 路由参数接口
 */
interface RouterParams {
  bookId: number;
  bookTitle: string;
  rejectReason: string;
}

/**
 * 图书编辑页面 - 用于修改被打回的图书
 */
@Entry
@Component
struct EditBookPage {
  @State bookId: number = 0;
  @State bookTitle: string = '';
  @State bookDescription: string = '';
  @State selectedCategory: string = '玄幻';
  @State coverImageUri: string = '';
  @State rejectReason: string = '';
  @State rejectedChapters: RejectedChapter[] = [];
  @State isSubmitting: boolean = false;
  @State btnScale: number = 1.0;
  @State isLoading: boolean = false;
  
  private categories: string[] = ['玄幻', '奇幻', '武侠', '仙侠', '都市', '历史', '科幻', '游戏', '悬疑', '轻小说'];
  
  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as RouterParams;
    if (params) {
      this.bookId = params.bookId || 0;
      this.bookTitle = params.bookTitle || '';
      this.rejectReason = params.rejectReason || '';
    }
    
    this.loadBookInfo();
    this.loadRejectedChapters();
  }
  
  /**
   * 加载图书信息
   */
  async loadBookInfo() {
    this.isLoading = true;
    try {
      const response = await BookService.getBookDetail(this.bookId);
      if (response.isSuccess() && response.data) {
        this.bookDescription = response.data.description || '';
        this.selectedCategory = response.data.categoryName || '玄幻';
        this.coverImageUri = response.data.coverUrl || '';
      }
    } catch (error) {
      console.error('Load book info failed:', error);
      ToastUtil.error('加载图书信息失败');
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 加载被打回的章节列表
   */
  async loadRejectedChapters() {
    try {
      const response = await AuthorService.getRejectedChapters(this.bookId);
      if (response.isSuccess() && response.data) {
        this.rejectedChapters = response.data;
      }
    } catch (error) {
      console.error('Load rejected chapters failed:', error);
    }
  }
  
  /**
   * 选择封面图片
   */
  async selectCoverImage() {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });
      
      if (result.photoUris && result.photoUris.length > 0) {
        this.coverImageUri = result.photoUris[0];
        ToastUtil.success('封面选择成功');
      }
    } catch (error) {
      console.error('Select cover image failed:', error);
      ToastUtil.error('选择图片失败');
    }
  }
  
  /**
   * 修改章节
   */
  editChapter(chapter: RejectedChapter) {
    router.pushUrl({
      url: 'pages/EditChapterPage',
      params: {
        chapterId: chapter.chapterId,
        bookId: this.bookId,
        chapterNumber: chapter.chapterNumber,
        chapterTitle: chapter.chapterTitle,
        rejectReason: chapter.rejectReason
      }
    });
  }
  
  /**
   * 提交修改
   */
  async submitChanges() {
    // 表单验证
    if (!this.bookTitle.trim()) {
      ToastUtil.warning('请输入书名');
      return;
    }
    
    if (this.bookTitle.length < 2 || this.bookTitle.length > 30) {
      ToastUtil.warning('书名长度应为2-30个字符');
      return;
    }
    
    if (!this.bookDescription.trim()) {
      ToastUtil.warning('请输入书籍简介');
      return;
    }
    
    this.isSubmitting = true;
    
    try {
      // 获取分类ID（根据分类名称查找索引+1）
      const categoryId = this.categories.indexOf(this.selectedCategory) + 1;
      
      const response = await AuthorService.updateBook(
        this.bookId,
        this.bookTitle,
        this.bookDescription,
        categoryId,
        this.coverImageUri || undefined
      );
      
      if (response.isSuccess()) {
        ToastUtil.success('修改已提交，等待重新审核');
        router.back();
      } else {
        ToastUtil.error(response.message || '提交失败');
      }
    } catch (error) {
      console.error('Submit changes failed:', error);
      ToastUtil.error('提交失败，请重试');
    } finally {
      this.isSubmitting = false;
    }
  }
  
  build() {
    Stack() {
      // 渐变头部背景
      Column()
        .width('100%')
        .height(180)
        .linearGradient({
          angle: 135,
          colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
        })
      
      // 装饰圆形
      Column()
        .width(100)
        .height(100)
        .borderRadius(50)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: '80%', y: 20 })
      
      Column() {
        // 标题栏
        Row() {
          Text('←')
            .fontSize(22)
            .fontColor(Color.Black)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(18)
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .onClick(() => {
              router.back();
            })
          
          Text('编辑图书')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)
            .margin({ left: 12 })
          
          Blank()
        }
        .width('100%')
        .height(60)
        .padding({ left: 16, right: 16 })
        
        // 表单内容
        Scroll() {
          Column({ space: 16 }) {
            // 打回原因提示卡片
            if (this.rejectReason) {
              Row() {
                Text('⚠️')
                  .fontSize(20)
                  .margin({ right: 12 })
                
                Column({ space: 4 }) {
                  Text('打回原因')
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#FF9800')
                  Text(this.rejectReason)
                    .fontSize(13)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .maxLines(3)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFF8E1')
              .borderRadius(12)
              .border({ width: 1, color: '#FFE0B2' })
            }
            
            // 封面编辑区域
            Column() {
              Text('📚 图书封面')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              if (this.coverImageUri) {
                // 已选择封面
                Stack({ alignContent: Alignment.TopEnd }) {
                  Image(this.coverImageUri)
                    .width(120)
                    .height(160)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(12)
                    .shadow({
                      radius: 12,
                      color: 'rgba(0, 0, 0, 0.15)',
                      offsetY: 6
                    })
                  
                  Text('✕')
                    .fontSize(14)
                    .fontColor(Color.White)
                    .width(24)
                    .height(24)
                    .textAlign(TextAlign.Center)
                    .borderRadius(12)
                    .backgroundColor('rgba(0, 0, 0, 0.5)')
                    .margin({ top: -8, right: -8 })
                    .onClick(() => {
                      this.coverImageUri = '';
                    })
                }
                .onClick(() => {
                  this.selectCoverImage();
                })
              } else {
                // 上传占位
                Column() {
                  Text('🖼️')
                    .fontSize(40)
                  Text('点击更换封面')
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .margin({ top: 8 })
                }
                .width(120)
                .height(160)
                .borderRadius(12)
                .backgroundColor('#F5F5F5')
                .border({ width: 2, color: '#E0E0E0', style: BorderStyle.Dashed })
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.selectCoverImage();
                })
              }
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Center)
            
            // 书名编辑
            Column() {
              Text('📖 书名')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              Row() {
                TextInput({ placeholder: '请输入书名（2-30字）', text: this.bookTitle })
                  .layoutWeight(1)
                  .height(50)
                  .fontSize(15)
                  .backgroundColor(Color.Transparent)
                  .onChange((value: string) => {
                    this.bookTitle = value;
                  })
              }
              .width('100%')
              .height(54)
              .backgroundColor('#F7F7F7')
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Start)
            
            // 分类选择
            Column() {
              Text('📁 分类')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.categories, (category: string) => {
                  Text(category)
                    .fontSize(14)
                    .fontColor(this.selectedCategory === category ? Color.White : Constant.TEXT_COLOR)
                    .backgroundColor(this.selectedCategory === category ? Constant.PRIMARY_COLOR : '#F5F5F5')
                    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                    .borderRadius(16)
                    .margin({ right: 10, bottom: 10 })
                    .onClick(() => {
                      this.selectedCategory = category;
                    })
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Start)
            
            // 简介编辑
            Column() {
              Text('📝 简介')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              TextArea({ placeholder: '请输入书籍简介（20-500字）', text: this.bookDescription })
                .width('100%')
                .height(120)
                .fontSize(15)
                .backgroundColor('#F7F7F7')
                .borderRadius(12)
                .padding(12)
                .onChange((value: string) => {
                  this.bookDescription = value;
                })
              
              Text(`${this.bookDescription.length}/500`)
                .fontSize(12)
                .fontColor(Constant.TEXT_COLOR_DISABLED)
                .width('100%')
                .textAlign(TextAlign.End)
                .margin({ top: 8 })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Start)
            
            // 被打回章节列表
            Column() {
              Row() {
                Text('📄 被打回章节')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Constant.TEXT_COLOR)
                
                Blank()
                
                Text(`共${this.rejectedChapters.length}章`)
                  .fontSize(14)
                  .fontColor('#FF9800')
              }
              .width('100%')
              .margin({ bottom: 12 })
              
              if (this.rejectedChapters.length === 0) {
                // 无打回章节
                Column() {
                  Text('✅')
                    .fontSize(40)
                  Text('暂无被打回的章节')
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .margin({ top: 8 })
                }
                .width('100%')
                .padding({ top: 30, bottom: 30 })
              } else {
                // 章节列表
                ForEach(this.rejectedChapters, (chapter: RejectedChapter, index: number) => {
                  Column() {
                    Row() {
                      // 章节信息
                      Column({ space: 6 }) {
                        Row() {
                          Text(`第${chapter.chapterNumber}章`)
                            .fontSize(12)
                            .fontColor(Color.White)
                            .backgroundColor('#FF9800')
                            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                            .borderRadius(4)
                          
                          Text(chapter.chapterTitle)
                            .fontSize(15)
                            .fontWeight(FontWeight.Medium)
                            .fontColor(Constant.TEXT_COLOR)
                            .margin({ left: 8 })
                            .maxLines(1)
                            .layoutWeight(1)
                        }
                        .width('100%')
                        
                        Text(`打回原因：${chapter.rejectReason}`)
                          .fontSize(13)
                          .fontColor(Constant.TEXT_COLOR_SECONDARY)
                          .maxLines(2)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        
                        Text(chapter.rejectTime)
                          .fontSize(11)
                          .fontColor(Constant.TEXT_COLOR_DISABLED)
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)
                      
                      // 修改按钮
                      Button('修改')
                        .fontSize(13)
                        .fontColor(Color.White)
                        .backgroundColor(Constant.PRIMARY_COLOR)
                        .height(34)
                        .padding({ left: 16, right: 16 })
                        .borderRadius(17)
                        .onClick(() => {
                          this.editChapter(chapter);
                        })
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)
                  }
                  .width('100%')
                  .padding(14)
                  .backgroundColor('#FFFBF0')
                  .borderRadius(12)
                  .border({ width: 1, color: '#FFE0B2' })
                  .margin({ bottom: index < this.rejectedChapters.length - 1 ? 12 : 0 })
                })
              }
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Start)
            
            // 提交按钮
            Button(this.isSubmitting ? '提交中...' : '提交修改')
              .width('100%')
              .height(54)
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .linearGradient({
                angle: 90,
                colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
              })
              .borderRadius(27)
              .shadow({
                radius: 12,
                color: Constant.SHADOW_COLOR,
                offsetY: 6
              })
              .scale({ x: this.btnScale, y: this.btnScale })
              .enabled(!this.isSubmitting)
              .margin({ top: 8, bottom: 30 })
              .onClick(() => {
                this.submitChanges();
              })
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) {
                  animateTo({ duration: 100 }, (): void => { this.btnScale = 0.95; });
                } else {
                  animateTo({ duration: 150 }, (): void => { this.btnScale = 1.0; });
                }
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
