import router from '@ohos.router';
import { CategoryService } from '../services/CategoryService';
import { Category } from '../models/Category';
import { Book } from '../models/Book';
import { LoadingView } from '../components/LoadingView';
import { EmptyView } from '../components/EmptyView';
import { Constant } from '../utils/Constant';
import { PageData } from '../models/ApiResponse';

/**
 * 分类页（左侧分类列表，右侧小说列表）
 */
@Entry
@Component
struct CategoryPage {
  @State categoryList: Category[] = [];
  @State bookList: Book[] = [];
  @State selectedCategoryId: number = 0;
  @State selectedStatus: string = '全部';
  @State isLoadingCategory: boolean = false;
  @State isLoadingBooks: boolean = false;
  @State currentPage: number = 1;
  @State hasMore: boolean = true;
  
  aboutToAppear() {
    this.loadCategories();
  }
  
  /**
   * 加载分类列表
   */
  async loadCategories() {
    this.isLoadingCategory = true;
    
    try {
      const response = await CategoryService.getCategoryList();
      
      if (response.isSuccess() && response.data) {
        this.categoryList = response.data.map(item => new Category(item));
        this.selectedCategoryId = 0;
        this.loadCategoryBooks();
      }
    } catch (error) {
      console.error('Load categories failed:', error);
    } finally {
      this.isLoadingCategory = false;
    }
  }
  
  /**
   * 加载分类下的图书
   */
  async loadCategoryBooks() {
    this.isLoadingBooks = true;
    
    try {
      let books: Book[] = [];
      
      if (this.selectedCategoryId === 0) {
        // 全部分类：加载所有书籍（不按分类筛选）
        const response = await CategoryService.getCategoryBooks(
          0,  // 0表示查询全部分类
          this.currentPage,
          Constant.PAGE_SIZE
        );
        
        if (response.isSuccess() && response.data) {
          const pageData = new PageData<Book>(response.data);
          books = pageData.list.map(item => new Book(item));
          this.hasMore = pageData.hasMore;
        }
      } else {
        const response = await CategoryService.getCategoryBooks(
          this.selectedCategoryId,
          this.currentPage,
          Constant.PAGE_SIZE
        );
        
        if (response.isSuccess() && response.data) {
          const pageData = new PageData<Book>(response.data);
          books = pageData.list.map(item => new Book(item));
          this.hasMore = pageData.hasMore;
        }
      }
      
      // 根据状态筛选
      if (this.selectedStatus !== '全部') {
        // 将UI显示的状态映射到实际的书籍状态
        // UI: '连载' -> 书籍状态: '连载中'
        // UI: '完结' -> 书籍状态: '完结'
        const statusMap: Record<string, string> = {
          '连载': '连载中',
          '完结': '完结'
        };
        const actualStatus = statusMap[this.selectedStatus] || this.selectedStatus;
        books = books.filter(book => book.status === actualStatus);
      }
      
      if (this.currentPage === 1) {
        this.bookList = books;
      } else {
        this.bookList = this.bookList.concat(books);
      }
    } catch (error) {
      console.error('Load category books failed:', error);
    } finally {
      this.isLoadingBooks = false;
    }
  }
  
  /**
   * 切换分类
   */
  selectCategory(categoryId: number) {
    if (this.selectedCategoryId === categoryId) {
      return;
    }
    
    this.selectedCategoryId = categoryId;
    this.currentPage = 1;
    this.bookList = [];
    this.loadCategoryBooks();
  }
  
  /**
   * 切换状态
   */
  selectStatus(status: string) {
    if (this.selectedStatus === status) {
      return;
    }
    
    this.selectedStatus = status;
    this.currentPage = 1;
    this.bookList = [];
    this.loadCategoryBooks();
  }
  
  /**
   * 加载更多
   */
  loadMore() {
    if (this.hasMore && !this.isLoadingBooks) {
      this.currentPage++;
      this.loadCategoryBooks();
    }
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
          Text('←')
            .fontSize(22)
            .fontColor(Constant.TEXT_COLOR)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(18)
            .backgroundColor('#F5F5F5')
            .onClick(() => {
              router.back();
            })
          
          Text('分类')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constant.TEXT_COLOR)
            .margin({ left: 12 })
        }
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      
      // 顶部分类标签 - 带动画
      Scroll() {
        Row({ space: 8 }) {
          // 全部标签
          Text('全部')
            .fontSize(14)
            .fontColor(this.selectedCategoryId === 0 ? Color.White : Constant.TEXT_COLOR)
            .fontWeight(FontWeight.Medium)
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .linearGradient(this.selectedCategoryId === 0 ? {
              angle: 90,
              colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
            } : { angle: 0, colors: [['#F5F5F5', 0], ['#F5F5F5', 1]] })
            .borderRadius(18)
            .animation({ duration: 200 })
            .onClick(() => {
              animateTo({ duration: 200 }, () => {
                this.selectCategory(0);
              });
            })
          
          // 分类列表
          ForEach(this.categoryList, (category: Category) => {
            Text(category.categoryName)
              .fontSize(14)
              .fontColor(this.selectedCategoryId === category.categoryId ? Color.White : Constant.TEXT_COLOR)
              .fontWeight(FontWeight.Medium)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .linearGradient(this.selectedCategoryId === category.categoryId ? {
                angle: 90,
                colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
              } : { angle: 0, colors: [['#F5F5F5', 0], ['#F5F5F5', 1]] })
              .borderRadius(18)
              .animation({ duration: 200 })
              .onClick(() => {
                animateTo({ duration: 200 }, () => {
                  this.selectCategory(category.categoryId);
                });
              })
          })
        }
        .padding({ left: 12, right: 12 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .height(54)
      .backgroundColor(Color.White)
      
      // 状态筛选标签 - 带动画
      Row({ space: 12 }) {
        ForEach(['全部', '连载', '完结'], (status: string) => {
          Column() {
            Text(status)
              .fontSize(14)
              .fontColor(this.selectedStatus === status ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
              .fontWeight(this.selectedStatus === status ? FontWeight.Bold : FontWeight.Normal)
              .animation({ duration: 200 })
            
            // 底部指示条
            Row()
              .width(this.selectedStatus === status ? 20 : 0)
              .height(3)
              .borderRadius(1.5)
              .linearGradient({
                angle: 90,
                colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
              })
              .margin({ top: 6 })
              .animation({ duration: 250, curve: Curve.EaseOut })
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 4 })
          .onClick(() => {
            animateTo({ duration: 200 }, () => {
              this.selectStatus(status);
            });
          })
        })
      }
      .padding({ left: 12, right: 12 })
      .width('100%')
      .height(50)
      .backgroundColor(Color.White)
      
      // 图书列表
      Column() {
        if (this.isLoadingBooks && this.bookList.length === 0) {
          LoadingView()
        } else if (this.bookList.length === 0) {
          EmptyView({ message: '该分类暂无小说' })
        } else {
          List() {
            ForEach(this.bookList, (book: Book) => {
              ListItem() {
                Row() {
                  // 左侧封面
                  Image(this.getImageResource(book.coverUrl))
                    .width(90)
                    .height(120)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(6)
                    .alt($r('app.media.img'))
                  
                  // 右侧信息
                  Column() {
                    // 书名
                    Text(book.title)
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(Constant.TEXT_COLOR)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .width('100%')
                    
                    // 简介
                    Text(book.description)
                      .fontSize(13)
                      .fontColor(Constant.TEXT_COLOR_SECONDARY)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 6 })
                      .width('100%')
                    
                    Blank()
                    
                    // 标签区域
                    Row() {
                      // 分类标签
                      Text(book.categoryName || '玄幻')
                        .fontSize(11)
                        .fontColor('#666666')
                        .backgroundColor('#F0F0F0')
                        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                        .borderRadius(3)
                      
                      // 状态标签
                      Text(book.status || '连载中')
                        .fontSize(11)
                        .fontColor('#666666')
                        .backgroundColor('#F0F0F0')
                        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                        .borderRadius(3)
                        .margin({ left: 6 })
                      
                      // 字数标签
                      Text(`${Math.floor(book.totalChapters * 2.5)}万字`)
                        .fontSize(11)
                        .fontColor('#666666')
                        .backgroundColor('#F0F0F0')
                        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                        .borderRadius(3)
                        .margin({ left: 6 })
                    }
                    .width('100%')
                  }
                  .layoutWeight(1)
                  .height(120)
                  .margin({ left: 12 })
                  .justifyContent(FlexAlign.SpaceBetween)
                }
                .width('100%')
                .padding(12)
                .backgroundColor(Color.White)
                .borderRadius(8)
                .onClick(() => {
                  this.goToDetail(book);
                })
              }
              .margin({ left: 12, right: 12, top: 12 })
            })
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
      .layoutWeight(1)
      .backgroundColor(Constant.BACKGROUND_COLOR)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
