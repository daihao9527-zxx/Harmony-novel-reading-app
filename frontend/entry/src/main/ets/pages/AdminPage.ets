import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { BookService } from '../services/BookService';
import { AdminService, AuthorApplicationData } from '../services/AdminService';
import { Book } from '../models/Book';
import { LoadingView } from '../components/LoadingView';
import { EmptyView } from '../components/EmptyView';
import { Constant } from '../utils/Constant';
import { StorageUtil } from '../utils/StorageUtil';
import { ToastUtil } from '../utils/ToastUtil';
import { PageData } from '../models/ApiResponse';

/**
 * 管理员页面（2个Tab：图书管理、我的）
 */
// 作者申请数据模型
type AuthorApplication = AuthorApplicationData;

@Entry
@Component
struct AdminPage {
  @State currentIndex: number = 0;
  @State bookManageTabIndex: number = 0; // 图书管理子Tab索引：0-已上架 1-待审核
  @State publishedBooks: Book[] = []; // 已上架图书
  @State reviewingBooks: Book[] = []; // 待审核图书
  @State filteredPublishedBooks: Book[] = []; // 过滤后的已上架图书
  @State filteredReviewingBooks: Book[] = []; // 过滤后的待审核图书
  @State searchKeyword: string = ''; // 搜索关键词
  @State authorApplications: AuthorApplication[] = [];
  @State isLoading: boolean = false;
  @State isLoadingApplications: boolean = false;
  @State currentPage: number = 1;
  @State hasMore: boolean = true;
  @State showRejectDialog: boolean = false; // 是否显示打回弹窗
  @State rejectReason: string = ''; // 打回理由
  @State currentRejectBook: Book | null = null; // 当前要打回的图书
  
  private tabsController: TabsController = new TabsController();
  private bookManageTabsController: TabsController = new TabsController();
  
  aboutToAppear() {
    this.loadPublishedBooks();
    this.loadReviewingBooks();
    this.loadAuthorApplications();
  }

  /**
   * 页面显示时刷新数据（从审核详情页返回时触发）
   */
  onPageShow() {
    console.info('[AdminPage] onPageShow - refreshing data');
    this.loadPublishedBooks();
    this.loadReviewingBooks();
  }
  
  /**
   * 加载已上架图书列表
   */
  async loadPublishedBooks() {
    this.isLoading = true;
    
    try {
      // 使用 getAllBooks 获取所有图书（包括审核中的），然后筛选出已上架的
      const response = await BookService.getAllBooks(1, 100);
      
      if (response.isSuccess() && response.data) {
        const allBooks = response.data.list.map((item: Book) => new Book(item));
        // 过滤出已上架的图书（状态为"连载中"或"完结"）
        this.publishedBooks = allBooks.filter((book: Book) => 
          book.status === '连载中' || book.status === '完结'
        );
        this.filteredPublishedBooks = this.publishedBooks;
        console.info(`[AdminPage] Loaded ${this.publishedBooks.length} published books`);
      }
    } catch (error) {
      console.error('Load published books failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 加载待审核图书列表
   */
  async loadReviewingBooks() {
    this.isLoading = true;
    
    try {
      // 使用 getAllBooks 获取所有图书（包括审核中的），然后筛选出待审核的
      const response = await BookService.getAllBooks(1, 100);
      
      if (response.isSuccess() && response.data) {
        const allBooks = response.data.list.map((item: Book) => new Book(item));
        // 过滤出待审核的图书（状态为"审核中"）
        this.reviewingBooks = allBooks.filter((book: Book) => 
          book.status === '审核中'
        );
        this.filteredReviewingBooks = this.reviewingBooks;
        console.info(`[AdminPage] Loaded ${this.reviewingBooks.length} reviewing books`);
      }
    } catch (error) {
      console.error('Load reviewing books failed:', error);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 搜索图书（同时过滤已上架和待审核列表）
   */
  searchBooks(keyword: string) {
    this.searchKeyword = keyword;
    
    if (!keyword || keyword.trim() === '') {
      // 搜索关键词为空，显示全部
      this.filteredPublishedBooks = this.publishedBooks;
      this.filteredReviewingBooks = this.reviewingBooks;
    } else {
      // 按书名或作者名过滤
      const lowerKeyword = keyword.toLowerCase().trim();
      this.filteredPublishedBooks = this.publishedBooks.filter(book => 
        book.title.toLowerCase().includes(lowerKeyword) ||
        (book.author && book.author.toLowerCase().includes(lowerKeyword))
      );
      this.filteredReviewingBooks = this.reviewingBooks.filter(book => 
        book.title.toLowerCase().includes(lowerKeyword) ||
        (book.author && book.author.toLowerCase().includes(lowerKeyword))
      );
    }
  }
  
  /**
   * 加载作者申请列表
   */
  async loadAuthorApplications() {
    this.isLoadingApplications = true;
    
    try {
      // 从真实API获取作者申请列表
      const response = await AdminService.getAuthorApplications();
      
      if (response.isSuccess() && response.data) {
        this.authorApplications = response.data;
        console.info(`[AdminPage] Loaded ${this.authorApplications.length} author applications`);
      }
    } catch (error) {
      console.error('Load author applications failed:', error);
    } finally {
      this.isLoadingApplications = false;
    }
  }
  
  /**
   * 批准作者申请
   */
  approveApplication(application: AuthorApplication) {
    promptAction.showDialog({
      title: '批准申请',
      message: `确定要批准用户"${application.username}"成为作者吗？`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '批准', color: Constant.SUCCESS_COLOR }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        this.performApproveApplication(application);
      }
    });
  }
  
  /**
   * 执行批准申请
   */
  async performApproveApplication(application: AuthorApplication) {
    try {
      // 调用真实API批准作者申请
      const response = await AdminService.approveAuthorApplication(application.applicationId);
      
      if (response.isSuccess()) {
        ToastUtil.success('已批准申请');
        await this.loadAuthorApplications();
      } else {
        ToastUtil.error(response.message || '批准失败');
      }
    } catch (error) {
      console.error('Approve application failed:', error);
      ToastUtil.error('批准失败');
    }
  }
  
  /**
   * 拒绝作者申请
   */
  rejectApplication(application: AuthorApplication) {
    promptAction.showDialog({
      title: '拒绝申请',
      message: `确定要拒绝用户"${application.username}"的申请吗？`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '拒绝', color: Constant.ERROR_COLOR }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        this.performRejectApplication(application);
      }
    });
  }
  
  /**
   * 执行拒绝申请
   */
  async performRejectApplication(application: AuthorApplication) {
    try {
      // 调用真实API拒绝作者申请
      const response = await AdminService.rejectAuthorApplication(application.applicationId);
      
      if (response.isSuccess()) {
        ToastUtil.success('已拒绝申请');
        await this.loadAuthorApplications();
      } else {
        ToastUtil.error(response.message || '拒绝失败');
      }
    } catch (error) {
      console.error('Reject application failed:', error);
      ToastUtil.error('拒绝失败');
    }
  }
  
  /**
   * 退出登录
   */
  handleLogout() {
    StorageUtil.clear();
    ToastUtil.success('已退出登录');
    router.replaceUrl({ url: 'pages/LoginPage' });
  }
  
  /**
   * 通用菜单项点击处理
   */
  handleMenuClick(title: string) {
    ToastUtil.success(`${title}功能待开发`);
  }
  
  /**
   * 审核图书（进入审核页面）
   */
  reviewBook(book: Book) {
    console.info(`[AdminPage] Navigating to AdminBookReviewPage, bookId: ${book.bookId}`);
    router.pushUrl({
      url: 'pages/AdminBookReviewPage',
      params: {
        bookId: book.bookId
      }
    }).then(() => {
      console.info('[AdminPage] Navigation successful');
    }).catch((err: Error) => {
      console.error('[AdminPage] Navigation failed:', err.message);
      ToastUtil.error('页面跳转失败');
    });
  }

  /**
   * 查看图书详情
   */
  viewBookDetail(book: Book) {
    router.pushUrl({
      url: 'pages/BookDetailPage',
      params: {
        bookId: book.bookId
      }
    });
  }

  /**
   * 打回图书
   */
  rejectBook(book: Book) {
    this.currentRejectBook = book;
    this.rejectReason = '';
    this.showRejectDialog = true;
  }
  
  /**
   * 执行打回图书
   */
  async performRejectBook(book: Book, reason: string) {
    try {
      // 调用真实API打回图书
      const response = await AdminService.rejectBook(book.bookId, reason);
      if (response.isSuccess()) {
        ToastUtil.success('图书已打回');
        // 重新加载待审核图书列表
        await this.loadReviewingBooks();
      } else {
        ToastUtil.error(response.message || '打回失败');
      }
    } catch (error) {
      console.error('Reject book failed:', error);
      ToastUtil.error('打回失败');
    }
  }
  
  /**
   * 下架图书（已上架图书 → 已打回状态）
   */
  takeDownBook(book: Book) {
    this.currentRejectBook = book;
    this.rejectReason = '';
    this.showRejectDialog = true;
  }

  /**
   * 执行下架图书
   */
  async performTakeDownBook(book: Book, reason: string) {
    try {
      const response = await AdminService.rejectBook(book.bookId, reason);
      if (response.isSuccess()) {
        ToastUtil.success('图书已下架');
        await this.loadPublishedBooks();
      } else {
        ToastUtil.error(response.message || '下架失败');
      }
    } catch (error) {
      console.error('Take down book failed:', error);
      ToastUtil.error('下架失败');
    }
  }

  /**
   * 强制删除图书（永久删除）
   */
  forceDeleteBook(book: Book) {
    promptAction.showDialog({
      title: '永久删除图书',
      message: `确定要永久删除《${book.title}》吗？\n\n⚠️ 删除后将无法恢复！`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '删除', color: '#FF4D4F' }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        this.performForceDeleteBook(book);
      }
    });
  }
  
  /**
   * 执行强制删除图书
   */
  async performForceDeleteBook(book: Book) {
    try {
      // 调用真实API删除图书
      const response = await AdminService.deleteBook(book.bookId);
      if (response.isSuccess()) {
        ToastUtil.success('图书已删除');
        // 重新加载已上架图书列表
        await this.loadPublishedBooks();
      } else {
        ToastUtil.error(response.message || '删除失败');
      }
    } catch (error) {
      console.error('Delete book failed:', error);
      ToastUtil.error('删除失败');
    }
  }
  
  /**
   * 菜单项构建器
   */
  @Builder MenuItemBuilder(icon: string, title: string, showArrow: boolean = true) {
    Row() {
      Text(icon)
        .fontSize(20)
        .margin({ right: 12 })
      
      Text(title)
        .fontSize(16)
        .fontColor(Constant.TEXT_COLOR)
      
      Blank()
      
      if (showArrow) {
        Text('→')
          .fontSize(20)
          .fontColor(Constant.TEXT_COLOR_DISABLED)
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      this.handleMenuClick(title);
    })
  }
  
  /**
   * 获取图片资源
   */
  getImageResource(coverUrl: string): string | Resource {
    if (!coverUrl) {
      return 'https://via.placeholder.com/400x600';
    }
    
    // 如果是本地资源路径（base/media/xxx.png），转换为资源引用
    if (coverUrl.startsWith('base/media/')) {
      const resourceName = coverUrl.replace('base/media/', '').replace('.png', '').replace('.jpg', '');
      return $r(`app.media.${resourceName}`);
    }
    
    // 否则直接返回URL
    return coverUrl;
  }
  
  @Builder TabBuilder(index: number, name: string) {
    Column() {
      Text(name)
        .fontSize(16)
        .fontColor(this.currentIndex === index ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentIndex = index;
      this.tabsController.changeIndex(index);
    })
  }
  
  /**
   * 图书管理子Tab构建器
   */
  @Builder BookManageTabBuilder(index: number, name: string) {
    Column() {
      Text(name)
        .fontSize(15)
        .fontColor(this.bookManageTabIndex === index ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
        .fontWeight(this.bookManageTabIndex === index ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
  
  build() {
    Stack() {
      Column() {
        // 标题栏
        Row() {
          Text('管理员控制台')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constant.TEXT_COLOR)
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        
        Tabs({ barPosition: BarPosition.Start, controller: this.tabsController }) {
          // 图书管理Tab（包含子Tab）
          TabContent() {
            Column() {
              // 搜索框
              Row() {
                Text('🔍')
                  .fontSize(16)
                  .fontColor(Constant.TEXT_COLOR_DISABLED)
                  .margin({ left: 12, right: 8 })

                TextInput({ placeholder: '搜索书名或作者...', text: this.searchKeyword })
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(14)
                  .backgroundColor(Color.Transparent)
                  .maxLength(50)
                  .placeholderFont({ size: 14 })
                  .onChange((value: string) => {
                    this.searchKeyword = value;
                    this.searchBooks(value);
                  })

                if (this.searchKeyword) {
                  Text('✕')
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_DISABLED)
                    .margin({ right: 12 })
                    .onClick(() => {
                      this.searchKeyword = '';
                      this.searchBooks('');
                    })
                }
              }
              .width('100%')
              .height(44)
              .backgroundColor(Color.White)
              .borderRadius(22)
              .margin({ left: 16, right: 16, top: 12, bottom: 12 })
              
              // 子Tab：已上架 / 待审核
              Tabs({ barPosition: BarPosition.Start, controller: this.bookManageTabsController }) {
                // 已上架图书Tab
                TabContent() {
                  Column() {
                    if (this.isLoading) {
                      LoadingView()
                    } else if (this.filteredPublishedBooks.length === 0) {
                      EmptyView({ message: this.searchKeyword ? '未找到相关图书' : '暂无已上架图书' })
                    } else {
                      List() {
                        ForEach(this.filteredPublishedBooks, (book: Book) => {
                          ListItem() {
                            Row() {
                              // 封面
                              Image(this.getImageResource(book.coverUrl))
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
                              
                              Text(book.author)
                                .fontSize(14)
                                .fontColor(Constant.TEXT_COLOR_SECONDARY)
                              
                              Text(`${book.totalChapters}章 · ${book.views}阅读`)
                                .fontSize(12)
                                .fontColor(Constant.TEXT_COLOR_DISABLED)
                            }
                            .alignItems(HorizontalAlign.Start)
                            .margin({ left: 12 })
                            .layoutWeight(1)
                            
                            // 操作按钮
                            Column({ space: 8 }) {
                              Button('管理')
                                .fontSize(12)
                                .height(28)
                                .backgroundColor(Constant.PRIMARY_COLOR)
                                .onClick(() => {
                                  this.reviewBook(book);  // 跳转到管理员审核页面，可管理章节
                                })
                              
                              Button('下架')
                                .fontSize(12)
                                .height(28)
                                .backgroundColor(Constant.ERROR_COLOR)
                                .onClick(() => {
                                  this.takeDownBook(book);  // 下架整书
                                })
                            }
                          }
                          .width('100%')
                          .padding(12)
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
                .tabBar(this.BookManageTabBuilder(0, '已上架'))
                
                // 待审核图书Tab
                TabContent() {
                  Column() {
                    if (this.isLoading) {
                      LoadingView()
                    } else if (this.filteredReviewingBooks.length === 0) {
                      EmptyView({ message: this.searchKeyword ? '未找到相关图书' : '暂无待审核图书' })
                    } else {
                      List() {
                        ForEach(this.filteredReviewingBooks, (book: Book) => {
                          ListItem() {
                            Row() {
                              // 封面
                              Image(this.getImageResource(book.coverUrl))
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
                              
                              Text(book.author)
                                .fontSize(14)
                                .fontColor(Constant.TEXT_COLOR_SECONDARY)
                              
                              Text(`${book.totalChapters}章 · ${book.views}阅读`)
                                .fontSize(12)
                                .fontColor(Constant.TEXT_COLOR_DISABLED)
                              
                              Text(book.status)
                                .fontSize(12)
                                .fontColor('#FF9800')
                            }
                            .alignItems(HorizontalAlign.Start)
                            .margin({ left: 12 })
                            .layoutWeight(1)
                            
                            // 操作按钮
                            Column({ space: 8 }) {
                              Button('审核')
                                .fontSize(12)
                                .height(28)
                                .backgroundColor(Constant.PRIMARY_COLOR)
                                .onClick(() => {
                                  this.reviewBook(book);
                                })
                              
                              Button('打回')
                                .fontSize(12)
                                .height(28)
                                .backgroundColor(Constant.ERROR_COLOR)
                                .onClick(() => {
                                  this.rejectBook(book);
                                })
                            }
                          }
                          .width('100%')
                          .padding(12)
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
                .tabBar(this.BookManageTabBuilder(1, '待审核'))
              }
              .width('100%')
              .layoutWeight(1)
              .barMode(BarMode.Fixed)
              .onChange((index: number) => {
                this.bookManageTabIndex = index;
              })
            }
            .width('100%')
            .height('100%')
            .backgroundColor(Constant.BACKGROUND_COLOR)
          }
          .tabBar(this.TabBuilder(0, '图书管理'))
          
          // 审批Tab
          TabContent() {
            Column() {
              if (this.isLoadingApplications) {
                LoadingView()
              } else if (this.authorApplications.length === 0) {
                EmptyView({ message: '暂无申请' })
              } else {
                List() {
                  ForEach(this.authorApplications, (application: AuthorApplication) => {
                    ListItem() {
                      Row() {
                        // 用户信息
                        Column({ space: 8 }) {
                          Row() {
                            Text(application.username)
                            .fontSize(16)
                            .fontWeight(FontWeight.Medium)
                          
                            Text(application.email)
                              .fontSize(14)
                              .fontColor(Constant.TEXT_COLOR_SECONDARY)
                              .margin({ left: 12 })
                          }
                          
                          Text(`申请时间：${application.applyTime}`)
                            .fontSize(12)
                            .fontColor(Constant.TEXT_COLOR_DISABLED)
                        }
                        .alignItems(HorizontalAlign.Start)
                        .layoutWeight(1)
                        
                        // 操作按钮
                        Row({ space: 8 }) {
                          Button('批准')
                            .fontSize(12)
                            .height(32)
                            .backgroundColor(Constant.SUCCESS_COLOR)
                            .onClick(() => {
                              this.approveApplication(application);
                            })
                          
                          Button('拒绝')
                            .fontSize(12)
                            .height(32)
                            .backgroundColor(Constant.ERROR_COLOR)
                            .onClick(() => {
                              this.rejectApplication(application);
                            })
                        }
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
          .tabBar(this.TabBuilder(1, '审批'))
          
          // 我的Tab
          TabContent() {
            Scroll() {
              Column() {
                // 管理员信息卡片
                Column() {
                  Text('👨‍💼')
                    .fontSize(60)
                    .margin({ top: 20 })
                  
                  Text('管理员')
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Constant.TEXT_COLOR)
                    .margin({ top: 16, bottom: 20 })
                }
                .width('100%')
                .backgroundColor(Color.White)
                .borderRadius(12)
                .margin({ top: 16, left: 16, right: 16 })
                
                // 功能列表
                Column() {
                  // 内容管理功能组
                  Column() {
                    this.MenuItemBuilder('📚', '分类管理')
                    Divider().height(1).color('#F0F0F0').margin({ left: 48 })
                    this.MenuItemBuilder('📝', '章节管理')
                  }
                .width('100%')
                .backgroundColor(Color.White)
                .borderRadius(12)
                .margin({ bottom: 12 })
                
                // 用户管理功能组
                Column() {
                  this.MenuItemBuilder('👥', '用户管理')
                  Divider().height(1).color('#F0F0F0').margin({ left: 48 })
                  this.MenuItemBuilder('✅', '审核管理')
                  Divider().height(1).color('#F0F0F0').margin({ left: 48 })
                  this.MenuItemBuilder('💬', '评论管理')
                }
                .width('100%')
                .backgroundColor(Color.White)
                .borderRadius(12)
                .margin({ bottom: 12 })
                
                // 数据与系统功能组
                Column() {
                  this.MenuItemBuilder('📊', '数据统计')
                  Divider().height(1).color('#F0F0F0').margin({ left: 48 })
                  this.MenuItemBuilder('📢', '公告管理')
                  Divider().height(1).color('#F0F0F0').margin({ left: 48 })
                  this.MenuItemBuilder('📄', '日志查看')
                }
                .width('100%')
                .backgroundColor(Color.White)
                .borderRadius(12)
                .margin({ bottom: 12 })
                
                // 退出登录
                Row() {
                  Text('🚪')
                    .fontSize(20)
                    .margin({ right: 12 })
                  
                  Text('退出登录')
                    .fontSize(16)
                    .fontColor(Constant.ERROR_COLOR)
                  
                  Blank()
                  
                  Text('→')
                    .fontSize(20)
                    .fontColor(Constant.TEXT_COLOR_DISABLED)
                }
                .width('100%')
                .height(56)
                .padding({ left: 16, right: 16 })
                .backgroundColor(Color.White)
                .borderRadius(12)
                .onClick(() => {
                  this.handleLogout();
                })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 16 })
              
              // 版本信息
              Text('管理员版本 1.0.0')
                .fontSize(12)
                .fontColor(Constant.TEXT_COLOR_DISABLED)
                .margin({ top: 30, bottom: 20 })
            }
            .width('100%')
          }
          .width('100%')
          .height('100%')
          .backgroundColor(Constant.BACKGROUND_COLOR)
          }
          .tabBar(this.TabBuilder(2, '我的'))
        }
        .width('100%')
        .layoutWeight(1)
        .barHeight(50)
        .onChange((index: number) => {
          this.currentIndex = index;
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Constant.BACKGROUND_COLOR)
      
      // 打回弹窗
      if (this.showRejectDialog) {
        this.RejectDialog()
      }
    }
    .width('100%')
    .height('100%')
  }
  
  /**
   * 打回弹窗
   */
  @Builder
  RejectDialog() {
    Stack({ alignContent: Alignment.Center }) {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#80000000')
        .onClick(() => {
          this.showRejectDialog = false;
        })
      
      // 弹窗内容
      Column() {
        // 标题（根据图书状态显示不同文案）
        Text(this.currentRejectBook?.status === '审核中' ? '打回图书' : '下架图书')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constant.TEXT_COLOR)
          .margin({ bottom: 16 })
        
        // 图书信息
        Text(`《${this.currentRejectBook?.title || ''}》`)
          .fontSize(16)
          .fontColor(Constant.TEXT_COLOR_SECONDARY)
          .margin({ bottom: 20 })
        
        // 理由输入框
        Column() {
          Text(this.currentRejectBook?.status === '审核中' ? '打回理由（必填）' : '下架原因（必填）')
            .fontSize(14)
            .fontColor(Constant.TEXT_COLOR)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })
          
          TextArea({ 
            placeholder: this.currentRejectBook?.status === '审核中' 
              ? '请输入打回理由，如：内容违规、质量不达标等...' 
              : '请输入下架原因，如：违规内容、版权问题等...', 
            text: this.rejectReason 
          })
            .width('100%')
            .height(120)
            .fontSize(14)
            .backgroundColor('#F5F5F5')
            .borderRadius(8)
            .placeholderFont({ size: 14 })
            .maxLength(500)
            .onChange((value: string) => {
              this.rejectReason = value;
            })
        }
        .width('100%')
        .margin({ bottom: 24 })
        
        // 按钮组
        Row({ space: 12 }) {
          Button('取消')
            .fontSize(16)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)
            .backgroundColor('#F0F0F0')
            .layoutWeight(1)
            .onClick(() => {
              this.showRejectDialog = false;
            })
          
          Button(this.currentRejectBook?.status === '审核中' ? '确定打回' : '确定下架')
            .fontSize(16)
            .fontColor(Color.White)
            .backgroundColor(Constant.ERROR_COLOR)
            .layoutWeight(1)
            .onClick(() => {
              if (!this.rejectReason || this.rejectReason.trim() === '') {
                ToastUtil.error(this.currentRejectBook?.status === '审核中' ? '请输入打回理由' : '请输入下架原因');
                return;
              }
              if (this.currentRejectBook) {
                if (this.currentRejectBook.status === '审核中') {
                  this.performRejectBook(this.currentRejectBook, this.rejectReason);
                } else {
                  this.performTakeDownBook(this.currentRejectBook, this.rejectReason);
                }
                this.showRejectDialog = false;
              }
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(24)
      .backgroundColor(Color.White)
      .borderRadius(12)
    }
    .width('100%')
    .height('100%')
  }
}
