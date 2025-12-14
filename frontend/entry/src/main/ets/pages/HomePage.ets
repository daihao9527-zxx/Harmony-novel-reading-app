import router from '@ohos.router';
import { BookService } from '../services/BookService';
import { Book } from '../models/Book';
import { BookCard } from '../components/BookCard';
import { LoadingView } from '../components/LoadingView';
import { EmptyView } from '../components/EmptyView';
import { Constant } from '../utils/Constant';
import { PageData } from '../models/ApiResponse';
import { ToastUtil } from '../utils/ToastUtil';

/**
 * 首页（展示所有小说，支持触底加载）
 */
@Component
export struct HomePage {
  @State bookList: Book[] = [];
  @State isLoading: boolean = false;
  @State isLoadingMore: boolean = false;
  @State currentPage: number = 1;
  @State hasMore: boolean = true;
  
  // 监听刷新信号
  @StorageProp('homePageRefreshCounter') @Watch('onRefreshCounterChange') refreshCounter: number = 0;
  @State hasTriggeredLoadMore: boolean = false; // 是否触发过加载更多
  @State searchKeyword: string = '';
  @State isSearchMode: boolean = false;  // 是否处于搜索模式
  @State searchResults: Book[] = [];     // 搜索结果
  
  aboutToAppear() {
    this.loadBooks();
  }
  
  /**
   * 监听刷新信号变化
   */
  onRefreshCounterChange() {
    if (this.refreshCounter > 0) {
      console.info('[HomePage] Refresh signal received, refreshing books...');
      this.refreshBooks();
    }
  }
  
  /**
   * 强制刷新图书列表
   */
  async refreshBooks() {
    try {
      const response = await BookService.getBookList(1, Constant.PAGE_SIZE);
      if (response.isSuccess() && response.data) {
        const pageData = new PageData<Book>(response.data);
        this.bookList = pageData.list.map(item => new Book(item));
        this.currentPage = 1;
        this.hasMore = pageData.hasMore;
      }
    } catch (error) {
      console.error('Refresh books failed:', error);
    }
  }
  
  /**
   * 执行搜索
   */
  async doSearch() {
    const keyword = this.searchKeyword.trim();
    if (!keyword) {
      // 清空搜索，返回正常列表
      this.isSearchMode = false;
      this.searchResults = [];
      return;
    }
    
    this.isSearchMode = true;
    this.isLoading = true;
    
    try {
      const response = await BookService.searchBooks(keyword);
      if (response.isSuccess() && response.data) {
        this.searchResults = response.data.map(item => new Book(item));
        console.info(`[HomePage] Search results: ${this.searchResults.length} books`);
      }
    } catch (error) {
      console.error('Search failed:', error);
      ToastUtil.error('搜索失败');
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 清除搜索
   */
  clearSearch() {
    this.searchKeyword = '';
    this.isSearchMode = false;
    this.searchResults = [];
  }
  
  /**
   * 加载图书列表
   */
  async loadBooks() {
    if (this.isLoading || this.isLoadingMore) {
      return;
    }
    
    if (this.currentPage === 1) {
      this.isLoading = true;
    } else {
      this.isLoadingMore = true;
    }
    
    try {
      const response = await BookService.getBookList(this.currentPage, Constant.PAGE_SIZE);
      
      if (response.isSuccess() && response.data) {
        const pageData = new PageData<Book>(response.data);
        const books = pageData.list.map(item => new Book(item));
        
        if (this.currentPage === 1) {
          this.bookList = books;
        } else {
          this.bookList = this.bookList.concat(books);
        }
        
        this.hasMore = pageData.hasMore;
      }
    } catch (error) {
      console.error('Load books failed:', error);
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
      this.loadBooks();
    }
  }
  
  /**
   * 下拉刷新
   */
  onRefresh() {
    this.currentPage = 1;
    this.loadBooks();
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
  
  build() {
    Column() {
      // 搜索栏和分类按钮
      Row() {
        // 搜索框
        Row() {
          Text('🔍')
            .fontSize(20)
            .margin({ right: 8 })
          
          TextInput({ placeholder: '搜索书名或作者', text: this.searchKeyword })
            .layoutWeight(1)
            .backgroundColor(Color.Transparent)
            .onChange((value: string) => {
              this.searchKeyword = value;
              // 清空时退出搜索模式
              if (!value.trim()) {
                this.clearSearch();
              }
            })
            .onSubmit(() => {
              this.doSearch();
            })
          
          // 清除按钮
          if (this.searchKeyword) {
            Text('✕')
              .fontSize(16)
              .fontColor(Constant.TEXT_COLOR_SECONDARY)
              .margin({ left: 8 })
              .onClick(() => {
                this.clearSearch();
              })
          }
        }
        .width('60%')
        .height(44)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .padding({ left: 12, right: 12 })
        
        // 搜索按钮
        Button('搜索')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor(Constant.PRIMARY_COLOR)
          .height(44)
          .borderRadius(8)
          .margin({ left: 8 })
          .onClick(() => {
            this.doSearch();
          })
        
        // 分类按钮
        Button('分类')
          .fontSize(16)
          .fontColor(Constant.TEXT_COLOR)
          .backgroundColor('#F5F5F5')
          .height(44)
          .borderRadius(8)
          .margin({ left: 12 })
          .onClick(() => {
            // 跳转到分类页
            console.info('点击分类按钮');
            ToastUtil.success('正在跳转到分类页...');
            router.pushUrl({
              url: 'pages/CategoryPage'
            }).then(() => {
              console.info('路由跳转成功');
            }).catch((err: Error) => {
              console.error('路由跳转失败:', err.message);
              ToastUtil.error('跳转失败: ' + err.message);
            });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .backgroundColor(Color.White)
      
      if (this.isLoading) {
        LoadingView()
      } else if (this.isSearchMode && this.searchResults.length === 0) {
        EmptyView({ message: '未找到相关小说' })
      } else if (!this.isSearchMode && this.bookList.length === 0) {
        EmptyView({ message: '暂无小说' })
      } else {
        // 图书网格列表（搜索模式显示搜索结果，否则显示全部）
        List() {
          // 使用Grid布局实现两列
          ForEach(this.isSearchMode ? this.searchResults : this.bookList, (book: Book, index: number) => {
            if (index % 2 === 0) {
              ListItem() {
                Row() {
                  // 左侧书籍 - 卡片式设计
                  Column() {
                    // 封面（带渐变评分标签）
                    Stack({ alignContent: Alignment.BottomStart }) {
                      Image(this.getImageResource(book.coverUrl))
                        .width('100%')
                        .aspectRatio(0.7)
                        .objectFit(ImageFit.Cover)
                        .borderRadius(12)
                        .alt($r('app.media.img'))
                      
                      // 底部渐变遮罩
                      Column()
                        .width('100%')
                        .height('35%')
                        .linearGradient({
                          angle: 180,
                          colors: [['rgba(0,0,0,0)', 0], ['rgba(0,0,0,0.5)', 1]]
                        })
                        .borderRadius({ bottomLeft: 12, bottomRight: 12 })
                      
                      // 评分标签 - 渐变背景
                      Text(`${book.rating.toFixed(1)}分`)
                        .fontSize(12)
                        .fontColor(Color.White)
                        .fontWeight(FontWeight.Bold)
                        .linearGradient({
                          angle: 90,
                          colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
                        })
                        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                        .borderRadius(4)
                        .margin({ left: 8, bottom: 8 })
                    }
                    .width('100%')
                    
                    // 书名
                    Text(book.title)
                      .fontSize(15)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(Constant.TEXT_COLOR)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 10 })
                    
                    // 简介
                    Text(book.description)
                      .fontSize(12)
                      .fontColor(Constant.TEXT_COLOR_SECONDARY)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 6 })
                  }
                  .width('48%')
                  .padding(8)
                  .backgroundColor(Color.White)
                  .borderRadius(16)
                  .shadow({
                    radius: 12,
                    color: Constant.SHADOW_COLOR_LIGHT,
                    offsetY: 6
                  })
                  .onClick(() => {
                    this.goToDetail(book);
                  })
                  
                  Blank()
                  
                  // 右侧书籍（如果存在）- 卡片式设计
                  if (index + 1 < (this.isSearchMode ? this.searchResults : this.bookList).length) {
                    Column() {
                      // 封面（带渐变评分标签）
                      Stack({ alignContent: Alignment.BottomStart }) {
                        Image(this.getImageResource((this.isSearchMode ? this.searchResults : this.bookList)[index + 1].coverUrl))
                          .width('100%')
                          .aspectRatio(0.7)
                          .objectFit(ImageFit.Cover)
                          .borderRadius(12)
                          .alt($r('app.media.img'))
                        
                        // 底部渐变遮罩
                        Column()
                          .width('100%')
                          .height('35%')
                          .linearGradient({
                            angle: 180,
                            colors: [['rgba(0,0,0,0)', 0], ['rgba(0,0,0,0.5)', 1]]
                          })
                          .borderRadius({ bottomLeft: 12, bottomRight: 12 })
                        
                        // 评分标签 - 渐变背景
                        Text(`${(this.isSearchMode ? this.searchResults : this.bookList)[index + 1].rating.toFixed(1)}分`)
                          .fontSize(12)
                          .fontColor(Color.White)
                          .fontWeight(FontWeight.Bold)
                          .linearGradient({
                            angle: 90,
                            colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
                          })
                          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                          .borderRadius(4)
                          .margin({ left: 8, bottom: 8 })
                      }
                      .width('100%')
                      
                      // 书名
                      Text((this.isSearchMode ? this.searchResults : this.bookList)[index + 1].title)
                        .fontSize(15)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(Constant.TEXT_COLOR)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 10 })
                      
                      // 简介
                      Text((this.isSearchMode ? this.searchResults : this.bookList)[index + 1].description)
                        .fontSize(12)
                        .fontColor(Constant.TEXT_COLOR_SECONDARY)
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 6 })
                    }
                    .width('48%')
                    .padding(8)
                    .backgroundColor(Color.White)
                    .borderRadius(16)
                    .shadow({
                      radius: 12,
                      color: Constant.SHADOW_COLOR_LIGHT,
                      offsetY: 6
                    })
                    .onClick(() => {
                      this.goToDetail((this.isSearchMode ? this.searchResults : this.bookList)[index + 1]);
                    })
                  }
                }
                .width('100%')
                .alignItems(VerticalAlign.Top)
              }
              .margin({ left: 16, right: 16, top: 16 })
            }
          })
          
          // 加载更多指示器
          if (this.isLoadingMore) {
            ListItem() {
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
            }
          } else if (!this.hasMore && this.bookList.length > 0 && this.hasTriggeredLoadMore) {
            // 只有在用户触发过加载更多后才显示"没有更多了"
            ListItem() {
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
        .layoutWeight(1)
        .edgeEffect(EdgeEffect.Spring)
        .onReachEnd(() => {
          this.loadMore();
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
