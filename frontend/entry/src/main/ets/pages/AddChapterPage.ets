import router from '@ohos.router';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';
import { AuthorService } from '../services/AuthorService';
import { BookService } from '../services/BookService';
import { Chapter } from '../models/Chapter';

/**
 * 添加章节页面 - 优化版
 * 参考起点中文网、番茄小说等主流平台
 * 支持草稿持久化保存
 */
@Entry
@Component
struct AddChapterPage {
  @State chapterNumber: number = 1;
  @State chapterTitle: string = '';
  @State chapterContent: string = '';
  @State wordCount: number = 0;
  @State isSubmitting: boolean = false;
  @State bookTitle: string = '';
  @State hasDraft: boolean = false;
  @State lastSavedTime: string = '';
  
  private bookId: number = 0;
  private context: common.UIAbilityContext | null = null;
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.bookId = params['bookId'] as number;
    this.bookTitle = (params['bookTitle'] as string) || '';
    // 获取上下文
    this.context = getContext(this) as common.UIAbilityContext;
    // 自动获取下一章节号
    this.loadNextChapterNumber();
    // 加载草稿
    this.loadDraft();
  }
  
  /**
   * 加载草稿
   */
  async loadDraft() {
    if (!this.context) return;
    
    try {
      const store = await preferences.getPreferences(this.context, 'chapter_drafts');
      const title = await store.get(`draft_title_${this.bookId}`, '') as string;
      const content = await store.get(`draft_content_${this.bookId}`, '') as string;
      const savedTime = await store.get(`draft_time_${this.bookId}`, '') as string;
      
      if (content) {
        this.chapterTitle = title;
        this.chapterContent = content;
        this.wordCount = this.calculateWordCount(content);
        this.lastSavedTime = savedTime;
        this.hasDraft = true;
        ToastUtil.info('已恢复草稿');
      }
    } catch (error) {
      console.error('Load draft failed:', error);
    }
  }
  
  /**
   * 保存草稿到本地存储
   */
  async saveDraft() {
    if (!this.context || !this.chapterContent.trim()) return;
    
    try {
      const store = await preferences.getPreferences(this.context, 'chapter_drafts');
      const now = new Date();
      const timeStr = `${now.getHours()}:${now.getMinutes().toString().padStart(2, '0')}`;
      
      await store.put(`draft_title_${this.bookId}`, this.chapterTitle);
      await store.put(`draft_content_${this.bookId}`, this.chapterContent);
      await store.put(`draft_time_${this.bookId}`, timeStr);
      await store.flush();
      
      this.lastSavedTime = timeStr;
      this.hasDraft = true;
    } catch (error) {
      console.error('Save draft failed:', error);
    }
  }
  
  /**
   * 清除草稿
   */
  async clearDraft() {
    if (!this.context) return;
    
    try {
      const store = await preferences.getPreferences(this.context, 'chapter_drafts');
      await store.delete(`draft_title_${this.bookId}`);
      await store.delete(`draft_content_${this.bookId}`);
      await store.delete(`draft_time_${this.bookId}`);
      await store.flush();
      
      this.hasDraft = false;
    } catch (error) {
      console.error('Clear draft failed:', error);
    }
  }
  
  /**
   * 加载下一章节号（自动递增）
   */
  async loadNextChapterNumber() {
    try {
      const response = await BookService.getChapterList(this.bookId);
      if (response.isSuccess() && response.data && response.data.length > 0) {
        // 找到最大章节号 + 1
        let maxChapterNum = 0;
        for (const ch of response.data) {
          const num = ch.chapterNumber || 0;
          if (num > maxChapterNum) {
            maxChapterNum = num;
          }
        }
        this.chapterNumber = maxChapterNum + 1;
      }
    } catch (error) {
      console.error('Load chapter list failed:', error);
      this.chapterNumber = 1;
    }
  }
  
  /**
   * 计算字数（排除空格和换行）
   */
  calculateWordCount(text: string): number {
    return text.replace(/\s/g, '').length;
  }
  
  /**
   * 发布章节
   */
  async publishChapter() {
    // 验证输入
    if (!this.chapterTitle.trim()) {
      ToastUtil.error('请输入章节标题');
      return;
    }
    if (!this.chapterContent.trim()) {
      ToastUtil.error('请输入章节内容');
      return;
    }
    if (this.wordCount < 100) {
      ToastUtil.error('章节内容至少100字');
      return;
    }
    
    this.isSubmitting = true;
    
    try {
      const response = await AuthorService.addChapter(
        this.bookId,
        this.chapterNumber,
        this.chapterTitle.trim(),
        this.chapterContent
      );
      
      if (response.isSuccess()) {
        await this.clearDraft();  // 清除草稿
        ToastUtil.success('章节发布成功');
        router.back();
      } else {
        ToastUtil.error(response.message || '发布失败');
      }
    } catch (error) {
      console.error('Publish chapter failed:', error);
      ToastUtil.error('发布失败');
    } finally {
      this.isSubmitting = false;
    }
  }
  
  build() {
    Column() {
      // 标题栏
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor(Constant.TEXT_COLOR)
          .width(40)
          .height(40)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            router.back();
          })
        
        Column() {
          Text('添加新章节')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
          if (this.bookTitle) {
            Text(this.bookTitle)
              .fontSize(12)
              .fontColor(Constant.TEXT_COLOR_SECONDARY)
              .maxLines(1)
          }
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 8 })
        
        Blank()
        
        Button(this.isSubmitting ? '发布中...' : '发布')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor(this.isSubmitting ? '#CCCCCC' : Constant.PRIMARY_COLOR)
          .borderRadius(20)
          .height(36)
          .enabled(!this.isSubmitting)
          .onClick(() => {
            this.publishChapter();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      
      // 章节信息栏
      Row() {
        // 章节号（自动计算，不可修改）
        Row() {
          Text('第')
            .fontSize(14)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)
          Text(`${this.chapterNumber}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constant.PRIMARY_COLOR)
            .margin({ left: 4, right: 4 })
          Text('章')
            .fontSize(14)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)
          Text('（自动编号）')
            .fontSize(12)
            .fontColor(Constant.TEXT_COLOR_DISABLED)
            .margin({ left: 8 })
        }
        
        Blank()
        
        // 字数统计
        Row() {
          Text('📝')
            .fontSize(14)
          Text(`${this.wordCount}`)
            .fontSize(14)
            .fontColor(this.wordCount >= 100 ? Constant.SUCCESS_COLOR : Constant.ERROR_COLOR)
            .fontWeight(FontWeight.Medium)
            .margin({ left: 4 })
          Text('字')
            .fontSize(14)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)
        }
      }
      .width('100%')
      .height(44)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .border({ width: { top: 1 }, color: '#F0F0F0' })
      
      // 章节标题输入
      TextInput({ placeholder: '请输入章节标题', text: $$this.chapterTitle })
        .width('100%')
        .height(50)
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .backgroundColor(Color.White)
        .padding({ left: 16, right: 16 })
        .border({ width: { bottom: 1 }, color: '#F0F0F0' })
      
      // 章节内容输入
      TextArea({ placeholder: '开始创作你的故事...\n\n建议每章2000-5000字，保持更新节奏', text: $$this.chapterContent })
        .width('100%')
        .layoutWeight(1)
        .fontSize(16)
        .lineHeight(28)
        .backgroundColor(Color.White)
        .padding(16)
        .onChange((value: string) => {
          this.wordCount = this.calculateWordCount(value);
        })
      
      // 底部提示
      Row() {
        // 草稿保存状态
        if (this.hasDraft && this.lastSavedTime) {
          Text(`已保存 ${this.lastSavedTime}`)
            .fontSize(12)
            .fontColor(Constant.SUCCESS_COLOR)
        } else {
          Text('编辑中自动保存')
            .fontSize(12)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)
        }
        
        Blank()
        
        // 手动保存草稿按钮
        Button('保存草稿')
          .fontSize(12)
          .height(28)
          .fontColor(Constant.PRIMARY_COLOR)
          .backgroundColor('#F0F0F0')
          .onClick(() => {
            if (this.chapterContent.trim()) {
              this.saveDraft();
              ToastUtil.success('草稿已保存');
            } else {
              ToastUtil.warning('请先输入内容');
            }
          })
      }
      .width('100%')
      .height(44)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FAFAFA')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
