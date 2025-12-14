# 小说阅读平台 - 前端技术文档

基于 HarmonyOS ArkTS 开发的小说阅读平台前端应用

---

## 项目结构

```
entry/src/main/ets/
├── utils/                      # 工具类（4个文件）
│   ├── Constant.ets           # 全局常量（颜色、API地址等）
│   ├── StorageUtil.ets        # 本地存储工具
│   ├── ToastUtil.ets          # Toast提示工具
│   └── ValidateUtil.ets       # 表单验证工具
│
├── models/                     # 数据模型（6个文件）
│   ├── ApiResponse.ets        # API响应模型
│   ├── Book.ets               # 图书模型
│   ├── Category.ets           # 分类模型
│   ├── Chapter.ets            # 章节模型
│   ├── Comment.ets            # 评论模型
│   └── User.ets               # 用户模型
│
├── services/                   # API服务层（8个文件）
│   ├── HttpService.ets        # HTTP请求基础服务
│   ├── UserService.ets        # 用户服务（登录、注册、头像）
│   ├── BookService.ets        # 图书服务
│   ├── CategoryService.ets    # 分类服务
│   ├── BookshelfService.ets   # 书架服务
│   ├── CommentService.ets     # 评论服务
│   ├── AuthorService.ets      # 作者服务
│   └── AdminService.ets       # 管理员服务
│
├── components/                 # 公共组件（4个文件）
│   ├── BookCard.ets           # 图书卡片组件
│   ├── LoadingView.ets        # 加载中组件
│   ├── EmptyView.ets          # 空状态组件
│   └── SkeletonView.ets       # 骨架屏组件
│
├── pages/                      # 页面（20个文件）
│   ├── Index.ets              # 入口页
│   ├── LoginPage.ets          # 登录页
│   ├── RegisterPage.ets       # 注册页（支持普通用户/管理员）
│   │
│   ├── MainPage.ets           # 用户主页（Tab容器）
│   ├── HomePage.ets           # 首页（推荐图书）
│   ├── HotRankPage.ets        # 热门排行页
│   ├── CategoryPage.ets       # 分类页
│   ├── BookshelfPage.ets      # 书架页
│   ├── MinePage.ets           # 我的页面（头像、设置）
│   │
│   ├── BookDetailPage.ets     # 图书详情页
│   ├── ChapterPage.ets        # 章节阅读页
│   ├── CommentPage.ets        # 书评页
│   │
│   ├── AuthorWorkspacePage.ets # 作者创作中心
│   ├── AuthorBooksPage.ets    # 作者图书管理
│   ├── AddBookPage.ets        # 添加新书（支持网络图片URL）
│   ├── EditBookPage.ets       # 编辑图书
│   ├── AddChapterPage.ets     # 添加章节
│   ├── EditChapterPage.ets    # 编辑章节
│   │
│   ├── AdminPage.ets          # 管理员主页
│   └── AdminBookReviewPage.ets # 图书审核页
│
└── entryability/
    └── EntryAbility.ets       # 应用入口
```

---

## 第一步：配置项目

### 1. 添加网络权限
编辑 `entry/src/main/module.json5`，在 `module` 中添加：
```json
"requestPermissions": [
  { "name": "ohos.permission.INTERNET" }
]
```

### 2. 目录结构说明
在 `entry/src/main/ets/` 下包含：
- `utils/` - 工具类（4个）
- `models/` - 数据模型（6个）
- `services/` - API服务（8个）
- `components/` - 公共组件（4个）
- `pages/` - 页面（20个）

---

## 第二步：开发工具类 (utils/)

### Constant.ets
```typescript
export class Constant {
  static readonly BASE_URL = 'http://192.168.1.100:8080/api';
  static readonly TOKEN_KEY = 'token';
  static readonly USER_INFO_KEY = 'userInfo';
  static readonly PAGE_SIZE = 20;
  static readonly PRIMARY_COLOR = '#1890FF';
}
```

### StorageUtil.ets
```typescript
import preferences from '@ohos.data.preferences';

export class StorageUtil {
  private static prefs: preferences.Preferences;
  
  static async init(context: Context) {
    this.prefs = await preferences.getPreferences(context, 'BookStore');
  }
  
  static async set(key: string, value: string) {
    await this.prefs.put(key, value);
    await this.prefs.flush();
  }
  
  static async get(key: string): Promise<string> {
    return await this.prefs.get(key, '') as string;
  }
}
```

### ToastUtil.ets
```typescript
import promptAction from '@ohos.promptAction';

export class ToastUtil {
  static show(message: string) {
    promptAction.showToast({ message, duration: 2000 });
  }
}
```

---

## 第三步：定义数据模型 (models/)

### User.ets
```typescript
export class User {
  userId: number = 0;
  username: string = '';
  email: string = '';
  role: string = 'user';
  
  constructor(data?: any) {
    if (data) {
      this.userId = data.userId || data.user_id || 0;
      this.username = data.username || '';
      this.email = data.email || '';
      this.role = data.role || 'user';
    }
  }
}
```

### Book.ets
```typescript
export class Book {
  bookId: number = 0;
  title: string = '';
  author: string = '';
  coverUrl: string = '';
  categoryId: number = 0;
  description: string = '';
  
  constructor(data?: any) {
    if (data) {
      this.bookId = data.bookId || data.book_id || 0;
      this.title = data.title || '';
      this.author = data.author || '';
      this.coverUrl = data.coverUrl || data.cover_url || '';
      this.categoryId = data.categoryId || data.category_id || 0;
      this.description = data.description || '';
    }
  }
}
```

### ApiResponse.ets
```typescript
export class ApiResponse<T> {
  code: number = 200;
  message: string = '';
  data: T | null = null;
  isSuccess(): boolean { return this.code === 200; }
}

export class PageData<T> {
  list: T[] = [];
  total: number = 0;
  hasMore: boolean = false;
}
```

---

## 第四步：开发API服务 (services/)

### HttpService.ets
```typescript
import http from '@ohos.net.http';
import { Constant } from '../utils/Constant';
import { StorageUtil } from '../utils/StorageUtil';

export class HttpService {
  static async get<T>(url: string, params?: object) {
    return this.request('GET', this.buildUrl(url, params));
  }
  
  static async post<T>(url: string, data?: object) {
    return this.request('POST', Constant.BASE_URL + url, data);
  }
  
  private static async request<T>(method: string, url: string, data?: object) {
    return new Promise(async (resolve, reject) => {
      const httpRequest = http.createHttp();
      const token = await StorageUtil.get(Constant.TOKEN_KEY);
      
      httpRequest.request(url, {
        method: method as http.RequestMethod,
        header: {
          'Content-Type': 'application/json',
          'Authorization': token ? `Bearer ${token}` : ''
        },
        extraData: data ? JSON.stringify(data) : undefined
      }, (err, response) => {
        if (!err) {
          resolve(JSON.parse(response.result as string));
        } else {
          reject(err);
        }
        httpRequest.destroy();
      });
    });
  }
  
  private static buildUrl(url: string, params?: object): string {
    let fullUrl = Constant.BASE_URL + url;
    if (params) {
      const query = Object.entries(params)
        .map(([k, v]) => `${k}=${v}`)
        .join('&');
      fullUrl += '?' + query;
    }
    return fullUrl;
  }
}
```

### UserService.ets, BookService.ets
参考README中的API设计，封装对应方法。

---

## 第五步：开发组件 (components/)

### BookCard.ets
```typescript
import { Book } from '../models/Book';

@Component
export struct BookCard {
  @Prop book: Book;
  onClickCallback?: (book: Book) => void;
  
  build() {
    Column() {
      Image(this.book.coverUrl)
        .width('100%')
        .height(160)
        .borderRadius(8)
      Text(this.book.title)
        .fontSize(14)
        .maxLines(2)
        .margin({ top: 8 })
      Text(this.book.author)
        .fontSize(12)
        .fontColor('#999')
    }
    .width(110)
    .onClick(() => this.onClickCallback?.(this.book))
  }
}
```

---

## 第六步：开发页面 (pages/)

### LoginPage.ets - 登录页
```typescript
import router from '@ohos.router';
import { UserService } from '../services/UserService';
import { StorageUtil } from '../utils/StorageUtil';
import { ToastUtil } from '../utils/ToastUtil';
import { Constant } from '../utils/Constant';

@Entry
@Component
struct LoginPage {
  @State username: string = '';
  @State password: string = '';
  
  async handleLogin() {
    const response = await UserService.login(this.username, this.password);
    if (response.isSuccess() && response.data) {
      await StorageUtil.set(Constant.TOKEN_KEY, response.data.token);
      await StorageUtil.set(Constant.USER_INFO_KEY, JSON.stringify(response.data.user));
      
      if (response.data.user.role === 'admin') {
        router.replaceUrl({ url: 'pages/AdminPage' });
      } else {
        router.replaceUrl({ url: 'pages/MainPage' });
      }
    }
  }
  
  build() {
    Column() {
      Text('图书管理系统').fontSize(24).margin({ top: 100, bottom: 50 })
      TextInput({ placeholder: '用户名' })
        .width('80%')
        .margin({ bottom: 16 })
        .onChange((v) => { this.username = v; })
      TextInput({ placeholder: '密码' })
        .width('80%')
        .type(InputType.Password)
        .margin({ bottom: 30 })
        .onChange((v) => { this.password = v; })
      Button('登录')
        .width('80%')
        .onClick(() => { this.handleLogin(); })
    }
    .width('100%')
    .height('100%')
  }
}
```

### MainPage.ets - Tab容器
```typescript
import { HomePage } from './HomePage';
import { CategoryPage } from './CategoryPage';
import { BookshelfPage } from './BookshelfPage';
import { MinePage } from './MinePage';

@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0;
  
  build() {
    Tabs({ index: this.currentIndex }) {
      TabContent() { HomePage() }.tabBar('首页')
      TabContent() { CategoryPage() }.tabBar('分类')
      TabContent() { BookshelfPage() }.tabBar('书架')
      TabContent() { MinePage() }.tabBar('我的')
    }
    .barPosition(BarPosition.End)
    .onChange((index) => { this.currentIndex = index; })
  }
}
```

### HomePage.ets - 首页（触底加载）
```typescript
import router from '@ohos.router';
import { Book } from '../models/Book';
import { BookService } from '../services/BookService';
import { BookCard } from '../components/BookCard';

@Component
export struct HomePage {
  @State bookList: Book[] = [];
  @State page: number = 1;
  @State hasMore: boolean = true;
  
  aboutToAppear() {
    this.loadBooks();
  }
  
  async loadBooks() {
    const response = await BookService.getBookList(this.page, 20);
    if (response.isSuccess() && response.data) {
      this.bookList = [...this.bookList, ...response.data.list];
      this.hasMore = response.data.hasMore;
    }
  }
  
  build() {
    Column() {
      Text('图书列表').fontSize(20).padding(16)
      List() {
        ForEach(this.bookList, (book: Book) => {
          ListItem() {
            BookCard({
              book: book,
              onClickCallback: (book) => {
                router.pushUrl({
                  url: 'pages/BookDetailPage',
                  params: { bookId: book.bookId }
                });
              }
            })
          }
        })
      }
      .onReachEnd(() => {
        if (this.hasMore) {
          this.page++;
          this.loadBooks();
        }
      })
    }
  }
}
```

### 页面清单（共20个）
**认证页面**
- `LoginPage.ets` - 登录页（支持普通用户/管理员模式）
- `RegisterPage.ets` - 注册页（支持管理员注册码验证）

**用户主页Tab**
- `MainPage.ets` - Tab容器（4个Tab）
- `HomePage.ets` - 首页（推荐图书列表）
- `HotRankPage.ets` - 热门排行
- `CategoryPage.ets` - 分类浏览
- `BookshelfPage.ets` - 我的书架
- `MinePage.ets` - 个人中心（头像更换、作者申请）

**图书相关**
- `BookDetailPage.ets` - 图书详情（评分、简介、目录）
- `ChapterPage.ets` - 章节阅读（字体调整、主题切换）
- `CommentPage.ets` - 书评页（评分统计、评论列表）

**作者功能**
- `AuthorWorkspacePage.ets` - 创作中心
- `AuthorBooksPage.ets` - 作品管理
- `AddBookPage.ets` - 添加新书（支持网络图片URL）
- `EditBookPage.ets` - 编辑图书
- `AddChapterPage.ets` - 添加章节
- `EditChapterPage.ets` - 编辑章节

**管理员功能**
- `AdminPage.ets` - 管理员主页
- `AdminBookReviewPage.ets` - 图书审核

---

## 第七步：配置路由

编辑 `entry/src/main/resources/base/profile/main_pages.json`：
```json
{
  "src": [
    "pages/Index",
    "pages/LoginPage",
    "pages/RegisterPage",
    "pages/MainPage",
    "pages/HomePage",
    "pages/HotRankPage",
    "pages/CategoryPage",
    "pages/BookshelfPage",
    "pages/MinePage",
    "pages/BookDetailPage",
    "pages/ChapterPage",
    "pages/CommentPage",
    "pages/AuthorWorkspacePage",
    "pages/AuthorBooksPage",
    "pages/AddBookPage",
    "pages/EditBookPage",
    "pages/AddChapterPage",
    "pages/EditChapterPage",
    "pages/AdminPage",
    "pages/AdminBookReviewPage"
  ]
}
```

---

## 第八步：初始化StorageUtil

编辑 `entryability/EntryAbility.ets`，在 `onCreate` 中初始化：
```typescript
import { StorageUtil } from '../utils/StorageUtil';

onCreate(want, launchParam) {
  await StorageUtil.init(this.context);
  // ...
}
```

---

## 第九步：运行测试

1. **修改后端地址**：在 `utils/Constant.ets` 中修改 `BASE_URL`
2. **连接设备**：连接鸿蒙设备或启动模拟器
3. **运行项目**：点击DevEco Studio的运行按钮
4. **测试功能**:
   - 登录/注册
   - 浏览图书列表（触底加载）
   - 查看图书详情
   - 添加到书架
   - 切换Tab页面

---

## 关键技术点

### 1. 触底加载实现
```typescript
List()
  .onReachEnd(() => {
    if (this.hasMore && !this.isLoading) {
      this.page++;
      this.loadBooks();
    }
  })
```

### 2. 组件导出导入
```typescript
// 导出
export struct BookCard { }

// 导入
import { BookCard } from '../components/BookCard';
```

### 3. 路由跳转
```typescript
// 带参数跳转
router.pushUrl({
  url: 'pages/BookDetailPage',
  params: { bookId: 123 }
});

// 接收参数
const params = router.getParams() as Record<string, number>;
this.bookId = params.bookId;
```

### 4. Token认证
```typescript
// 保存Token
await StorageUtil.set(Constant.TOKEN_KEY, token);

// 请求时携带
header: {
  'Authorization': `Bearer ${token}`
}
```

---

## 开发规范

1. **命名规范**：驼峰命名法
   - 变量：`bookList`, `currentPage`
   - 函数：`loadBooks()`, `handleLogin()`
   - 组件：`BookCard`, `LoadingView`

2. **模块封装**：
   - 所有组件使用 `@Component export`
   - 工具类使用 `export class`
   - 页面中使用 `import { } from ''`

3. **错误处理**：
   - 使用 try-catch 捕获异常
   - 使用 ToastUtil 提示用户

4. **代码注释**：
   - 关键函数添加注释说明用途

---

## 常见问题

### Q1: 网络请求失败？
- 检查是否添加了 INTERNET 权限
- 确认后端服务已启动
- 检查 BASE_URL 是否正确

### Q2: 页面跳转失败？
- 确认页面已在 main_pages.json 中注册
- 检查路由路径是否正确

### Q3: Token过期？
- 后端返回401时，清除本地Token
- 跳转回登录页

---

## 项目完成标准

- ✅ 至少4个Tab页面（首页、分类、书架、我的）
- ✅ 至少3个Tab页面超出一屏（支持滚动）
- ✅ 至少3次前后端交互（登录、图书列表、详情等）
- ✅ 完整的触底加载功能
- ✅ 代码模块化封装（export/import）
- ✅ 驼峰命名规范
- ✅ 页面精美，用户体验良好

---

**开发完成！** 🎉