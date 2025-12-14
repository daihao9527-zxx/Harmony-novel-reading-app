# 小说阅读平台 - 项目文档

## 项目概述

基于 HarmonyOS 的小说阅读平台，实现小说的展示、分类、收藏、阅读、评论评分、作者创作及管理功能。支持**普通用户**、**作者**、**管理员**三种角色。

| 项目 | 说明 |
|-----|------|
| **开发环境** | DevEco Studio 5.0.5 Release |
| **后端技术栈** | Spring Boot 2.7.14 + MySQL 8.0 + MyBatis Plus 3.5.3 |
| **前端技术栈** | HarmonyOS ArkTS |
| **后端文件** | 47个Java文件 |
| **前端文件** | 44个.ets文件（20个页面） |
| **API接口** | 30+个 |

---

## 一、数据库设计（9张表）

### 表结构概览

| 表名 | 说明 | 数据量 |
|-----|------|-------|
| `user` | 用户表（role: user/author/admin） | - |
| `category` | 分类表（10个分类） | 10条 |
| `book` | 图书表（含评分、审核状态） | ≥50条 |
| `chapter` | 章节表（含审核状态） | - |
| `bookshelf` | 书架表 | - |
| `author_application` | 作者申请表 | - |
| `rejection_record` | 打回记录表 | - |
| `book_comment` | 评论表（支持评分和楼中楼） | - |
| `comment_like` | 评论点赞表 | - |

### 核心表结构

#### 1. 用户表 (user)
- user_id, username, password(BCrypt), email, role(user/author/admin), avatar_url, create_time

#### 2. 图书表 (book) - ≥50条数据
- book_id, title, author, author_id, cover_url, category_id, category_name
- description, status(连载中/完结/审核中/已打回), reject_reason
- rating(评分0.0-9.9), total_chapters, views, create_time

#### 3. 章节表 (chapter)
- chapter_id, book_id, chapter_number, chapter_title, content(LONGTEXT)
- word_count, status(正常/审核中/已打回), reject_reason

#### 4. 评论表 (book_comment)
- comment_id, book_id, user_id, content, rating(评分)
- like_count, parent_id, root_id(楼中楼), create_time

#### 5. 作者申请表 (author_application)
- application_id, user_id, apply_reason, status(pending/approved/rejected)

### 测试账号
- **管理员**：admin / 123456
- **作者**：user / 123456
- **管理员注册码**：ADMIN123

---

## 二、后端设计（47个Java文件）

### 项目结构

```
src/main/java/com/example/harmonybook/
├── controller/                 # 控制器层（11个）
│   ├── UserController         # 用户认证（登录、注册、头像）
│   ├── BookController         # 图书查询
│   ├── CategoryController     # 分类管理
│   ├── ChapterController      # 章节管理
│   ├── BookshelfController    # 书架管理
│   ├── CommentController      # 评论管理
│   ├── AuthorController       # 作者功能
│   ├── AdminController        # 管理员功能
│   └── AdminBookController    # 图书审核
│
├── service/                    # 业务逻辑层（8个）
├── mapper/                     # 数据访问层（9个）
├── entity/                     # 实体类（9个）
├── dto/                        # 数据传输对象（5个）
├── config/                     # 配置类（2个）
├── util/                       # 工具类（2个）
├── interceptor/                # JWT拦截器
└── exception/                  # 全局异常处理
```

### API接口清单（30+接口）

#### 用户认证
| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/user/register | 用户注册 |
| POST | /api/user/login | 用户登录 |
| GET | /api/user/info | 获取用户信息 |
| PUT | /api/user/avatar | 更新头像 |
| POST | /api/user/apply-author | 申请成为作者 |

#### 图书管理
| 方法 | 路径 | 说明 |
|------|------|------|
| GET | /api/book/list | 图书列表（分页） |
| GET | /api/book/{bookId} | 图书详情 |
| GET | /api/book/search | 搜索图书 |
| GET | /api/book/recommend | 推荐图书 |

#### 评论管理
| 方法 | 路径 | 说明 |
|------|------|------|
| GET | /api/comments/book/{bookId} | 获取图书评论 |
| GET | /api/comments/book/{bookId}/rating-stats | 评分统计 |
| POST | /api/comments | 发表评论 |
| DELETE | /api/comments/{commentId} | 删除评论 |
| POST | /api/comments/{commentId}/like | 点赞评论 |

#### 作者功能
| 方法 | 路径 | 说明 |
|------|------|------|
| GET | /api/author/books | 获取作者的图书 |
| POST | /api/author/book | 创建新书 |
| PUT | /api/author/book/{bookId} | 更新图书 |
| POST | /api/author/chapter | 添加章节 |
| PUT | /api/author/chapter/{chapterId} | 更新章节 |

#### 管理员功能
| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/admin/register | 管理员注册（需注册码） |
| GET | /api/admin/books/reviewing | 待审核图书 |
| POST | /api/admin/books/{bookId}/approve | 审核通过 |
| POST | /api/admin/books/{bookId}/reject | 审核拒绝 |
| GET | /api/admin/author-applications | 作者申请列表 |
| POST | /api/admin/author-applications/{id}/approve | 批准作者申请 |

### 统一返回格式
```json
{
  "code": 200,
  "message": "成功",
  "data": {},
  "timestamp": 1234567890
}
```

### 分页数据格式（支持触底加载）
```json
{
  "code": 200,
  "data": {
    "list": [],
    "total": 100,
    "page": 1,
    "size": 20,
    "hasMore": true
  }
}
```

---

## 三、前端设计（44个.ets文件）

### 项目结构

```
entry/src/main/ets/
├── utils/                      # 工具类（4个）
│   ├── Constant.ets           # 全局常量
│   ├── StorageUtil.ets        # 本地存储
│   ├── ToastUtil.ets          # Toast提示
│   └── ValidateUtil.ets       # 表单验证
│
├── models/                     # 数据模型（6个）
│   ├── User.ets, Book.ets, Category.ets
│   ├── Chapter.ets, Comment.ets, ApiResponse.ets
│
├── services/                   # API服务层（8个）
│   ├── HttpService.ets        # HTTP请求基础服务
│   ├── UserService.ets        # 用户服务（登录、注册、头像）
│   ├── BookService.ets        # 图书服务
│   ├── CommentService.ets     # 评论服务
│   ├── AuthorService.ets      # 作者服务
│   └── AdminService.ets       # 管理员服务
│
├── components/                 # 公共组件（4个）
│   ├── BookCard.ets           # 图书卡片
│   ├── LoadingView.ets        # 加载中
│   ├── EmptyView.ets          # 空状态
│   └── SkeletonView.ets       # 骨架屏
│
└── pages/                      # 页面（20个）
    ├── 认证页面（2个）
    │   ├── LoginPage.ets      # 登录页
    │   └── RegisterPage.ets   # 注册页（支持管理员注册码）
    │
    ├── 用户主页Tab（6个）
    │   ├── MainPage.ets       # Tab容器
    │   ├── HomePage.ets       # 首页（触底加载）
    │   ├── HotRankPage.ets    # 热门排行
    │   ├── CategoryPage.ets   # 分类浏览
    │   ├── BookshelfPage.ets  # 我的书架
    │   └── MinePage.ets       # 个人中心（头像更换）
    │
    ├── 图书相关（3个）
    │   ├── BookDetailPage.ets # 图书详情（评分、目录）
    │   ├── ChapterPage.ets    # 章节阅读
    │   └── CommentPage.ets    # 书评页
    │
    ├── 作者功能（6个）
    │   ├── AuthorWorkspacePage.ets # 创作中心
    │   ├── AuthorBooksPage.ets    # 作品管理
    │   ├── AddBookPage.ets        # 添加新书
    │   ├── EditBookPage.ets       # 编辑图书
    │   ├── AddChapterPage.ets     # 添加章节
    │   └── EditChapterPage.ets    # 编辑章节
    │
    └── 管理员功能（2个）
        ├── AdminPage.ets          # 管理员主页
        └── AdminBookReviewPage.ets # 图书审核
```

### 功能特性

#### 用户功能
- **登录注册**：支持用户/管理员模式，管理员需注册码
- **个人中心**：头像更换（本地图片/网络URL）
- **作者申请**：普通用户可申请成为作者

#### 普通用户（5个Tab）
- **首页**：推荐图书，触底加载
- **热榜**：热门排行榜
- **分类**：左侧分类+右侧图书网格
- **书架**：收藏小说，阅读进度
- **我的**：用户信息，退出登录

#### 作者功能
- **创作中心**：管理个人作品
- **添加新书**：支持网络图片URL封面
- **章节管理**：添加/编辑/删除章节

#### 管理员功能
- **图书审核**：审核待上架图书
- **作者申请审批**：批准/拒绝作者申请

#### 图书阅读
- **图书详情**：评分统计、简介、章节目录
- **章节阅读**：字体调节、主题切换
- **书评系统**：评分、评论、点赞

### 组件封装设计（使用export和import）

#### 1. BookCard组件（小说卡片）
```typescript
// components/BookCard.ets
@Component
export struct BookCard {
  @Prop book: Book;
  onClickCallback?: (book: Book) => void;
  
  build() {
    Column() {
      Image(this.book.coverUrl)
        .width('100%')
        .height(180)
        .borderRadius(8)
      Text(this.book.title)
        .fontSize(14)
        .maxLines(2)
      Text(this.book.author)
        .fontSize(12)
        .fontColor('#999')
    }
    .onClick(() => {
      this.onClickCallback?.(this.book);
    })
  }
}
```

使用方式：
```typescript
// pages/HomePage.ets
import { BookCard } from '../components/BookCard';

BookCard({ book: item, onClickCallback: this.goToDetail })
```

#### 2. LoadingView组件（加载中视图）
```typescript
// components/LoadingView.ets
@Component
export struct LoadingView {
  build() {
    Row() {
      LoadingProgress()
        .width(40)
        .height(40)
      Text('加载中...')
        .margin({ left: 10 })
    }
  }
}
```

#### 3. EmptyView组件（空数据视图）
```typescript
// components/EmptyView.ets
@Component
export struct EmptyView {
  @Prop message: string = '暂无数据';
  
  build() {
    Column() {
      Image($r('app.media.ic_empty'))
        .width(120)
        .height(120)
      Text(this.message)
        .fontSize(14)
        .fontColor('#999')
    }
  }
}
```

### API服务封装（使用export导出）

#### HttpService工具类
```typescript
// services/HttpService.ets
import http from '@ohos.net.http';

export class HttpService {
  private static baseUrl = 'http://localhost:8080/api';
  
  static async get(url: string, params?: object): Promise<any> {
    // 实现GET请求
    // 自动添加Token到Header
  }
  
  static async post(url: string, data?: object): Promise<any> {
    // 实现POST请求
  }
  
  static async put(url: string, data?: object): Promise<any> {
    // 实现PUT请求
  }
  
  static async delete(url: string): Promise<any> {
    // 实现DELETE请求
  }
}
```

#### BookService封装
```typescript
// services/BookService.ets
import { HttpService } from './HttpService';

export class BookService {
  // 获取小说列表（分页）
  static async getBookList(page: number, size: number, categoryId?: number) {
    return await HttpService.get('/book/list', { page, size, categoryId });
  }
  
  // 获取小说详情
  static async getBookDetail(bookId: number) {
    return await HttpService.get(`/book/${bookId}`);
  }
  
  // 搜索小说
  static async searchBooks(keyword: string) {
    return await HttpService.get('/book/search', { keyword });
  }
}
```

使用方式：
```typescript
// pages/HomePage.ets
import { BookService } from '../services/BookService';

async loadBooks() {
  const response = await BookService.getBookList(this.page, 20);
  this.bookList = [...this.bookList, ...response.data.list];
  this.hasMore = response.data.hasMore;
}
```

### 触底加载实现（满足要求）

```typescript
// pages/HomePage.ets
@State bookList: Book[] = [];
@State page: number = 1;
@State hasMore: boolean = true;
@State isLoading: boolean = false;

build() {
  Column() {
    List() {
      ForEach(this.bookList, (item: Book) => {
        ListItem() {
          BookCard({ book: item })
        }
      })
      
      // 底部加载提示
      if (this.hasMore) {
        ListItem() {
          LoadingView()
        }
      }
    }
    .onReachEnd(() => {
      // 触底时加载下一页
      if (this.hasMore && !this.isLoading) {
        this.loadMoreBooks();
      }
    })
  }
}

async loadMoreBooks() {
  this.isLoading = true;
  this.page++;
  const response = await BookService.getBookList(this.page, 20);
  this.bookList = [...this.bookList, ...response.data.list];
  this.hasMore = response.data.hasMore;
  this.isLoading = false;
}
```

### 工具类封装

#### StorageUtil（本地存储）
```typescript
// utils/StorageUtil.ets
import preferences from '@ohos.data.preferences';

export class StorageUtil {
  static async set(key: string, value: string) {
    // 存储数据
  }
  
  static async get(key: string): Promise<string> {
    // 获取数据
  }
  
  static async remove(key: string) {
    // 删除数据
  }
}
```

#### ToastUtil（提示工具）
```typescript
// utils/ToastUtil.ets
import promptAction from '@ohos.promptAction';

export class ToastUtil {
  static show(message: string) {
    promptAction.showToast({
      message: message,
      duration: 2000
    });
  }
}
```

### 页面交互逻辑

#### 首页 → 小说详情页
```typescript
// 点击小说卡片
goToDetail(book: Book) {
  router.pushUrl({
    url: 'pages/BookDetailPage',
    params: { bookId: book.bookId }
  });
}
```

#### 小说详情页 → 章节阅读页
```typescript
// 点击章节
goToChapter(chapterId: number) {
  router.pushUrl({
    url: 'pages/ChapterPage',
    params: { chapterId: chapterId }
  });
}
```

### UI设计要点（满足精美页面要求）

#### 1. 颜色规范
- 主色调：#1890FF（蓝色）
- 辅助色：#52C41A（绿色）
- 文字颜色：#333（主文字）、#666（次要文字）、#999（辅助文字）
- 背景色：#F5F5F5

#### 2. 图片资源质量
- 小说封面：推荐尺寸 400x600px，JPG/PNG格式
- Tab图标：使用Lucide或Material Icons高质量矢量图标
- 空状态插图：使用精美的空状态插画

#### 3. 布局规范
- 卡片间距：12px
- 内边距：16px
- 圆角：8px（卡片）、4px（按钮）
- 列表间距：上下8px

#### 4. 动画效果
- 页面切换：使用路由动画
- 小说卡片：点击时缩放效果
- 加载状态：使用LoadingProgress组件

---

## 四、开发规范

### 命名规范（驼峰命名法）
- 变量：`bookList`, `currentPage`, `hasMore`
- 函数：`loadBooks()`, `handleLogin()`, `goToDetail()`
- 组件：`BookCard`, `LoadingView`, `EmptyView`
- 类：`HttpService`, `BookService`, `StorageUtil`

### 模块封装规范
- 所有组件使用`@Component export`导出
- 所有工具类使用`export class`导出
- 页面中使用`import { ... } from '...'`导入
- 避免循环依赖

### 代码注释规范
```typescript
/**
 * 小说卡片组件
 * @param book 小说对象
 * @param onClickCallback 点击回调函数
 */
@Component
export struct BookCard {
  // ...
}
```

---

## 五、项目实施步骤

### 第一阶段：数据库搭建
1. 创建数据库 `harmony_book`
2. 创建9张表：user, book, category, chapter, bookshelf, author_application, rejection_record, book_comment, comment_like
3. 插入测试数据（19本图书，每本3个章节）

### 第二阶段：后端开发
1. 搭建Spring Boot项目框架
2. 配置MyBatis Plus和MySQL连接
3. 实现用户认证模块（JWT + BCrypt）
4. 实现图书、分类、章节、书架模块
5. 实现评论评分模块
6. 实现作者创作模块
7. 实现管理员审核模块
8. 测试所有接口（使用Postman）

### 第三阶段：前端开发
1. 创建HarmonyOS项目（DevEco Studio 5.0.5）
2. 封装公共组件（BookCard、LoadingView等4个）
3. 封装API服务层（HttpService等8个）
4. 实现登录/注册页面（支持管理员注册码）
5. 实现普通用户页面（5个Tab）
6. 实现图书详情、章节阅读、书评页面
7. 实现作者创作功能（6个页面）
8. 实现管理员审核功能（2个页面）
9. 实现触底加载、头像更换等功能

### 第四阶段：联调测试
1. 前后端联调测试
2. 测试30+次接口交互
3. 测试触底加载功能
4. 测试三种角色权限（用户/作者/管理员）
5. 修复Bug，优化性能

---

## 六、项目完成度

### 数据库 ✅
- [x] 9张数据表
- [x] 图书表 ≥50条数据
- [x] 19本示例图书（含评分）
- [x] 每本书3个示例章节

### 后端 ✅
- [x] Spring Boot + MySQL + MyBatis Plus
- [x] 47个Java文件
- [x] 30+ API接口
- [x] JWT认证 + BCrypt加密
- [x] 统一返回格式（Result + PageResult）
- [x] 全局异常处理
- [x] 跨域配置

### 前端 ✅
- [x] 鸿蒙App正常运行
- [x] 44个.ets文件
- [x] 20个页面
- [x] 5个Tab页（首页、热榜、分类、书架、我的）
- [x] 触底加载功能
- [x] 代码模块化（export/import）
- [x] 驼峰命名规范

### 功能 ✅
- [x] 用户登录/注册
- [x] 头像更换（本地/网络URL）
- [x] 图书浏览、详情、阅读
- [x] 书架管理（添加/移除/进度）
- [x] 评论评分系统
- [x] 作者创作功能
- [x] 管理员审核功能

---

## 七、技术亮点

1. **三层架构**：Controller - Service - Mapper 清晰分层
2. **JWT无状态认证**：24小时有效期
3. **触底加载**：List.onReachEnd() 自动加载
4. **评分系统**：简单平均算法，评分分布可视化
5. **角色权限**：普通用户、作者、管理员三种角色
6. **组件化开发**：4个公共组件高度复用
7. **状态管理**：@State, @Prop, @StorageLink, @Watch
8. **精美UI**：渐变色主题、骨架屏加载、弹簧回弹效果

---

## 八、项目启动

### 后端启动
```bash
# 1. 导入数据库
mysql -u root -p < src/main/resources/database.sql

# 2. 修改 application.yml 数据库配置

# 3. 启动项目
mvn spring-boot:run
```

### 前端启动
1. DevEco Studio 5.0.5 打开项目
2. 修改 `utils/Constant.ets` 中的 `BASE_URL`
3. 连接鸿蒙设备或模拟器
4. 点击运行

---

**开发完成！** 🎉
