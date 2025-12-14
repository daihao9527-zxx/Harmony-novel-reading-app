import router from '@ohos.router';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';
import { AuthorService } from '../services/AuthorService';

/**
 * 路由参数接口
 */
interface RouterParams {
  chapterId: number;
  bookId: number;
  chapterNumber: number;
  chapterTitle: string;
  rejectReason: string;
}

/**
 * 章节编辑页面 - 用于修改被打回的章节
 */
@Entry
@Component
struct EditChapterPage {
  @State chapterId: number = 0;
  @State bookId: number = 0;
  @State chapterNumber: number = 1;
  @State chapterTitle: string = '';
  @State chapterContent: string = '';
  @State rejectReason: string = '';
  @State isSubmitting: boolean = false;
  @State btnScale: number = 1.0;
  @State isLoading: boolean = false;
  @State wordCount: number = 0;
  
  aboutToAppear() {
    // 获取路由参数
    const params = router.getParams() as RouterParams;
    if (params) {
      this.chapterId = params.chapterId || 0;
      this.bookId = params.bookId || 0;
      this.chapterNumber = params.chapterNumber || 1;
      this.chapterTitle = params.chapterTitle || '';
      this.rejectReason = params.rejectReason || '';
    }
    
    this.loadChapterContent();
  }
  
  /**
   * 加载章节内容
   */
  async loadChapterContent() {
    this.isLoading = true;
    try {
      const response = await AuthorService.getChapterContent(this.chapterId);
      if (response.isSuccess() && response.data) {
        this.chapterContent = response.data.content || '';
        this.wordCount = this.chapterContent.length;
      }
    } catch (error) {
      console.error('Load chapter content failed:', error);
      ToastUtil.error('加载章节内容失败');
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 提交修改
   */
  async submitChanges() {
    // 表单验证
    if (!this.chapterTitle.trim()) {
      ToastUtil.warning('请输入章节标题');
      return;
    }
    
    if (!this.chapterContent.trim()) {
      ToastUtil.warning('请输入章节内容');
      return;
    }
    
    if (this.chapterContent.length < 100) {
      ToastUtil.warning('章节内容不少于100字');
      return;
    }
    
    this.isSubmitting = true;
    
    try {
      const response = await AuthorService.updateChapter(
        this.chapterId,
        this.chapterTitle,
        this.chapterContent
      );
      
      if (response.isSuccess()) {
        ToastUtil.success('章节修改已提交，等待重新审核');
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
            .fontColor(Color.White)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(18)
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .onClick(() => {
              router.back();
            })
          
          Text('编辑章节')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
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
            
            // 章节标题
            Column() {
              Row() {
                Text('📄 章节标题')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Constant.TEXT_COLOR)
                
                Blank()
                
                Text(`第${this.chapterNumber}章`)
                  .fontSize(14)
                  .fontColor(Constant.PRIMARY_COLOR)
              }
              .width('100%')
              .margin({ bottom: 12 })
              
              Row() {
                TextInput({ placeholder: '请输入章节标题', text: this.chapterTitle })
                  .layoutWeight(1)
                  .height(50)
                  .fontSize(15)
                  .backgroundColor(Color.Transparent)
                  .onChange((value: string) => {
                    this.chapterTitle = value;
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
            
            // 章节内容
            Column() {
              Row() {
                Text('📝 章节内容')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Constant.TEXT_COLOR)
                
                Blank()
                
                Text(`${this.wordCount}字`)
                  .fontSize(14)
                  .fontColor(Constant.TEXT_COLOR_SECONDARY)
              }
              .width('100%')
              .margin({ bottom: 12 })
              
              TextArea({ placeholder: '请输入章节内容（不少于100字）', text: this.chapterContent })
                .width('100%')
                .height(300)
                .fontSize(15)
                .backgroundColor('#F7F7F7')
                .borderRadius(12)
                .padding(12)
                .onChange((value: string) => {
                  this.chapterContent = value;
                  this.wordCount = value.length;
                })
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
