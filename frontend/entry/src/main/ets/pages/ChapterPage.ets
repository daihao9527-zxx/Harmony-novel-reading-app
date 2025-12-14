import router from '@ohos.router';
import { BookService } from '../services/BookService';
import { BookshelfService } from '../services/BookshelfService';
import { Chapter } from '../models/Chapter';
import { LoadingView } from '../components/LoadingView';
import { Constant } from '../utils/Constant';

/**
 * 阅读主题接口
 */
interface ReadTheme {
  bg: string;
  text: string;
  name: string;
  accent: string;
}

/**
 * 章节阅读页 - 美化版
 */
@Entry
@Component
struct ChapterPage {
  @State chapter: Chapter = new Chapter();
  @State isLoading: boolean = false;
  @State fontSize: number = 18;
  @State themeIndex: number = 0;
  @State chapterList: Chapter[] = [];
  @State showCatalog: boolean = false;
  @State isLastChapter: boolean = false;
  @State showEndTip: boolean = false;
  @State bookStatus: string = '';
  @State showThemePanel: boolean = false; // 显示主题选择面板
  
  private chapterId: number = 0;
  private bookId: number = 0;
  private scroller: Scroller = new Scroller();
  
  // 5种主题配置
  private themes: ReadTheme[] = [
    { bg: '#FFFFFF', text: '#333333', name: '默认白', accent: '#FF6B6B' },
    { bg: '#C7EDCC', text: '#2D5016', name: '护眼绿', accent: '#52C41A' },
    { bg: '#F5E6D3', text: '#5D4E37', name: '羊皮纸', accent: '#D4A574' },
    { bg: '#1A1A2E', text: '#E8E8E8', name: '夜间黑', accent: '#667EEA' },
    { bg: '#0D1B2A', text: '#E0E1DD', name: '深海蓝', accent: '#3D5A80' }
  ];
  
  private initialChapterNumber: number = 0;  // 从书架跳转时的章节号
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>;
    this.chapterId = (params['chapterId'] as number) || 0;
    this.bookId = params['bookId'] as number;
    this.initialChapterNumber = (params['chapterNumber'] as number) || 0;
    
    // 如果有指定章节号但没有章节ID，先加载章节列表再定位
    if (this.initialChapterNumber > 0 && this.chapterId === 0) {
      this.loadChapterListThenLoadChapter();
    } else {
      this.loadChapter();
      this.loadChapterList();
    }
    this.loadBookInfo();
  }
  
  /**
   * 先加载章节列表，再根据章节号加载对应章节
   */
  async loadChapterListThenLoadChapter() {
    try {
      const response = await BookService.getChapterList(this.bookId);
      
      if (response.isSuccess() && response.data) {
        this.chapterList = response.data.map(item => new Chapter(item));
        
        // 根据章节号找到对应的章节ID
        const targetChapter = this.chapterList.find(ch => ch.chapterNumber === this.initialChapterNumber);
        if (targetChapter) {
          this.chapterId = targetChapter.chapterId;
        } else if (this.chapterList.length > 0) {
          // 如果找不到，默认加载第一章
          this.chapterId = this.chapterList[0].chapterId;
        }
        
        this.loadChapter();
        this.checkIfLastChapter();
      }
    } catch (error) {
      console.error('Load chapter list failed:', error);
    }
  }
  
  /**
   * 加载书籍信息
   */
  async loadBookInfo() {
    try {
      const response = await BookService.getBookDetail(this.bookId);
      
      if (response.isSuccess() && response.data) {
        this.bookStatus = response.data.status;
        console.info(`[ChapterPage] Book status: ${this.bookStatus}`);
      }
    } catch (error) {
      console.error('Load book info failed:', error);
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
        this.checkIfLastChapter();
      }
    } catch (error) {
      console.error('Load chapter list failed:', error);
    }
  }
  
  /**
   * 加载章节内容
   */
  async loadChapter() {
    this.isLoading = true;
    this.showEndTip = false;
    
    try {
      const response = await BookService.getChapterContent(this.chapterId);
      
      if (response.isSuccess() && response.data) {
        this.chapter = new Chapter(response.data);
        
        // 更新阅读进度
        if (this.bookId > 0 && this.chapter.chapterNumber > 0) {
          console.info(`[ChapterPage] Updating progress: bookId=${this.bookId}, chapterNumber=${this.chapter.chapterNumber}`);
          try {
            const progressResp = await BookshelfService.updateProgress(this.bookId, this.chapter.chapterNumber);
            console.info(`[ChapterPage] Progress update result: ${JSON.stringify(progressResp)}`);
          } catch (e) {
            console.error('[ChapterPage] Progress update failed:', e);
          }
        }
        
        // 检查是否为最后一章
        this.checkIfLastChapter();
        
        // 滚动到顶部
        this.scroller.scrollEdge(Edge.Top);
      }
    } catch (error) {
      console.error('Load chapter failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 检查是否为最后一章
   */
  checkIfLastChapter() {
    if (this.chapterList.length > 0) {
      const currentIndex = this.chapterList.findIndex(ch => ch.chapterId === this.chapterId);
      this.isLastChapter = currentIndex === this.chapterList.length - 1;
    }
  }
  
  /**
   * 跳转到下一章
   */
  goToNextChapter() {
    const currentIndex = this.chapterList.findIndex(ch => ch.chapterId === this.chapterId);
    
    if (currentIndex < this.chapterList.length - 1) {
      const nextChapter = this.chapterList[currentIndex + 1];
      this.chapterId = nextChapter.chapterId;
      this.loadChapter();
    } else {
      // 最后一章，显示提示
      this.showEndTip = true;
    }
  }
  
  /**
   * 跳转到指定章节
   */
  goToChapter(chapterId: number) {
    this.chapterId = chapterId;
    this.loadChapter();
    this.showCatalog = false;
  }
  
  /**
   * 处理滚动到底部
   */
  onScrollReachEnd() {
    if (!this.isLastChapter) {
      // 延迟1秒后自动跳转下一章
      setTimeout((): void => {
        this.goToNextChapter();
      }, 1000);
    } else {
      this.showEndTip = true;
    }
  }
  
  /**
   * 增大字体
   */
  increaseFontSize() {
    if (this.fontSize < 24) {
      this.fontSize += 2;
    }
  }
  
  /**
   * 减小字体
   */
  decreaseFontSize() {
    if (this.fontSize > 14) {
      this.fontSize -= 2;
    }
  }
  
  /**
   * 切换阅读主题
   */
  switchTheme(index: number) {
    animateTo({ duration: 300, curve: Curve.EaseOut }, (): void => {
      this.themeIndex = index;
      this.showThemePanel = false;
    });
  }
  
  /**
   * 切换主题面板显示
   */
  toggleThemePanel() {
    animateTo({ duration: 200 }, (): void => {
      this.showThemePanel = !this.showThemePanel;
    });
  }
  
  /**
   * 获取当前主题
   */
  getCurrentTheme(): ReadTheme {
    return this.themes[this.themeIndex];
  }
  
  build() {
    Stack() {
      Column() {
        // 标题栏 - 美化
        Row() {
          // 返回按钮
          Text('←')
            .fontSize(22)
            .fontColor(this.getCurrentTheme().text)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(18)
            .backgroundColor(this.themeIndex >= 3 ? 'rgba(255,255,255,0.1)' : '#F5F5F5')
            .onClick(() => {
              router.back();
            })
          
          Blank()
          
          // 字体大小控制
          Row({ space: 4 }) {
            Text('A-')
              .fontSize(14)
              .fontColor(this.getCurrentTheme().text)
              .width(32)
              .height(32)
              .textAlign(TextAlign.Center)
              .borderRadius(16)
              .backgroundColor(this.themeIndex >= 3 ? 'rgba(255,255,255,0.1)' : '#F0F0F0')
              .onClick(() => {
                this.decreaseFontSize();
              })
            
            Text(`${this.fontSize}`)
              .fontSize(12)
              .fontColor(this.getCurrentTheme().text)
              .width(28)
              .textAlign(TextAlign.Center)
            
            Text('A+')
              .fontSize(14)
              .fontColor(this.getCurrentTheme().text)
              .width(32)
              .height(32)
              .textAlign(TextAlign.Center)
              .borderRadius(16)
              .backgroundColor(this.themeIndex >= 3 ? 'rgba(255,255,255,0.1)' : '#F0F0F0')
              .onClick(() => {
                this.increaseFontSize();
              })
          }
          .margin({ right: 12 })
          
          // 主题切换按钮
          Row() {
            Text('🎨')
              .fontSize(18)
          }
          .width(36)
          .height(36)
          .justifyContent(FlexAlign.Center)
          .borderRadius(18)
          .backgroundColor(this.themeIndex >= 3 ? 'rgba(255,255,255,0.1)' : '#F0F0F0')
          .onClick(() => {
            this.toggleThemePanel();
          })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(this.getCurrentTheme().bg)
        .animation({ duration: 300 })
        
        if (this.isLoading) {
          LoadingView()
        } else {
          Stack({ alignContent: Alignment.BottomStart }) {
            Scroll(this.scroller) {
              Column() {
                // 章节标题
                Text(`第${this.chapter.chapterNumber}章 ${this.chapter.chapterTitle}`)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.getCurrentTheme().text)
                  .margin({ bottom: 20 })
                  .width('100%')
                
                // 章节内容 - 优化渲染性能
                Text(this.chapter.content || '内容加载中...')
                  .fontSize(this.fontSize)
                  .fontColor(this.getCurrentTheme().text)
                  .lineHeight(this.fontSize * 1.8)
                  .width('100%')
                  .textOverflow({ overflow: TextOverflow.None })
                  .copyOption(CopyOptions.LocalDevice)
                
                // 字数统计
                Text(`本章共${this.chapter.wordCount}字`)
                  .fontSize(14)
                  .fontColor(this.getCurrentTheme().text)
                  .opacity(0.6)
                  .margin({ top: 40 })
                  .width('100%')
                  .textAlign(TextAlign.Center)
                
                // 章节结尾提示
                if (this.showEndTip && this.isLastChapter) {
                  // 根据书籍状态显示不同提示
                  if (this.bookStatus === '完结') {
                    Text('📚 该书已完结，这是最后一章。')
                      .fontSize(16)
                      .fontColor(Constant.PRIMARY_COLOR)
                      .margin({ top: 20, bottom: 60 })
                      .width('100%')
                      .textAlign(TextAlign.Center)
                  } else {
                    Text('📖 已经读到最新章节。')
                      .fontSize(16)
                      .fontColor(Constant.PRIMARY_COLOR)
                      .margin({ top: 20, bottom: 60 })
                      .width('100%')
                      .textAlign(TextAlign.Center)
                  }
                } else if (this.showEndTip) {
                  Text('正在加载下一章...')
                    .fontSize(16)
                    .fontColor(Constant.PRIMARY_COLOR)
                    .margin({ top: 20, bottom: 60 })
                    .width('100%')
                    .textAlign(TextAlign.Center)
                } else {
                  Text('')
                    .height(60)
                }
              }
              .width('100%')
              .padding(20)
            }
            .width('100%')
            .layoutWeight(1)
            .backgroundColor(this.getCurrentTheme().bg)
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)
            .friction(0.6)
            .scrollable(ScrollDirection.Vertical)
            .nestedScroll({
              scrollForward: NestedScrollMode.SELF_FIRST,
              scrollBackward: NestedScrollMode.SELF_FIRST
            })
            .onReachEnd(() => {
              this.onScrollReachEnd();
            })
            
            // 左下角目录按钮
            Button({ type: ButtonType.Normal }) {
              Text('📑 目录')
                .fontSize(14)
                .fontColor(Color.White)
            }
            .backgroundColor(Constant.PRIMARY_COLOR)
            .borderRadius(20)
            .width(80)
            .height(40)
            .margin({ left: 16, bottom: 20 })
            .onClick(() => {
              this.showCatalog = true;
            })
          }
          .width('100%')
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
      
      // 主题选择面板
      if (this.showThemePanel) {
        this.ThemePanel()
      }
      
      // 目录弹窗（最上层）
      if (this.showCatalog) {
        this.CatalogDialog()
      }
    }
    .width('100%')
    .height('100%')
  }
  
  /**
   * 主题选择面板
   */
  @Builder
  ThemePanel() {
    Stack({ alignContent: Alignment.TopEnd }) {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.3)')
        .onClick(() => {
          this.toggleThemePanel();
        })
      
      // 主题选择卡片
      Column({ space: 16 }) {
        Text('选择主题')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333')
          .width('100%')
        
        // 主题选项
        Row({ space: 12 }) {
          ForEach(this.themes, (theme: ReadTheme, index: number) => {
            Column({ space: 6 }) {
              // 颜色预览
              Stack() {
                Column()
                  .width(44)
                  .height(44)
                  .borderRadius(22)
                  .backgroundColor(theme.bg)
                  .border({
                    width: this.themeIndex === index ? 3 : 1,
                    color: this.themeIndex === index ? theme.accent : '#E0E0E0'
                  })
                
                if (this.themeIndex === index) {
                  Text('✓')
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(theme.accent)
                }
              }
              
              Text(theme.name)
                .fontSize(11)
                .fontColor(this.themeIndex === index ? theme.accent : '#666')
            }
            .onClick(() => {
              this.switchTheme(index);
            })
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .width(280)
      .padding(20)
      .margin({ top: 60, right: 16 })
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0, 0, 0, 0.15)',
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
  }
  
  /**
   * 目录弹窗
   */
  @Builder
  CatalogDialog() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#80000000')
        .onClick(() => {
          this.showCatalog = false;
        })
      
      // 目录内容（从底部弹出）
      Column() {
        // 标题栏
        Row() {
          Text('章节目录')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constant.TEXT_COLOR)
          
          Blank()
          
          Text('×')
            .fontSize(28)
            .fontColor(Constant.TEXT_COLOR_DISABLED)
            .onClick(() => {
              this.showCatalog = false;
            })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 12, topRight: 12 })
        
        Divider().height(1).color('#F0F0F0')
        
        // 章节列表 - 优化滚动性能
        List() {
          ForEach(this.chapterList, (chapter: Chapter) => {
            ListItem() {
              Row() {
                Text(`第${chapter.chapterNumber}章`)
                  .fontSize(14)
                  .fontColor(this.chapterId === chapter.chapterId ? 
                    Constant.PRIMARY_COLOR : Constant.TEXT_COLOR)
                  .fontWeight(this.chapterId === chapter.chapterId ? 
                    FontWeight.Bold : FontWeight.Normal)
                  .width(80)
                
                Text(chapter.chapterTitle)
                  .fontSize(14)
                  .fontColor(this.chapterId === chapter.chapterId ? 
                    Constant.PRIMARY_COLOR : Constant.TEXT_COLOR)
                  .fontWeight(this.chapterId === chapter.chapterId ? 
                    FontWeight.Bold : FontWeight.Normal)
                  .layoutWeight(1)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                
                if (this.chapterId === chapter.chapterId) {
                  Text('📖')
                    .fontSize(16)
                    .margin({ left: 8 })
                }
              }
              .width('100%')
              .height(48)
              .padding({ left: 16, right: 16 })
              .backgroundColor(this.chapterId === chapter.chapterId ? '#F0F7FF' : Color.White)
              .onClick(() => {
                this.goToChapter(chapter.chapterId);
              })
            }
          }, (chapter: Chapter) => chapter.chapterId.toString())
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(Color.White)
        .cachedCount(10)
        .edgeEffect(EdgeEffect.Spring)
        .scrollBar(BarState.Auto)
        .divider({
          strokeWidth: 1,
          color: '#F0F0F0',
          startMargin: 16,
          endMargin: 16
        })
      }
      .width('100%')
      .height('70%')
    }
    .width('100%')
    .height('100%')
  }
}
