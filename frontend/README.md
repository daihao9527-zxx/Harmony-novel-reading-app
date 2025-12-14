# 小说阅读平台 - 鸿蒙前端

基于 HarmonyOS ArkTS 开发的小说阅读平台前端应用。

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
└── pages/                      # 页面（20个文件）
    │
    │── 认证页面
    ├── LoginPage.ets          # 登录页（支持用户/管理员模式）
    ├── RegisterPage.ets       # 注册页（支持管理员注册码）
    │
    │── 用户主页Tab
    ├── MainPage.ets           # 用户主页（Tab容器）
    ├── HomePage.ets           # 首页（推荐图书）
    ├── HotRankPage.ets        # 热门排行
    ├── CategoryPage.ets       # 分类浏览
    ├── BookshelfPage.ets      # 我的书架
    ├── MinePage.ets           # 个人中心（头像更换）
    │
    │── 图书相关
    ├── BookDetailPage.ets     # 图书详情（评分、目录）
    ├── ChapterPage.ets        # 章节阅读（字体、主题）
    ├── CommentPage.ets        # 书评页（评分统计）
    │
    │── 作者功能
    ├── AuthorWorkspacePage.ets # 创作中心
    ├── AuthorBooksPage.ets    # 作品管理
    ├── AddBookPage.ets        # 添加新书（支持网络图片URL）
    ├── EditBookPage.ets       # 编辑图书
    ├── AddChapterPage.ets     # 添加章节
    ├── EditChapterPage.ets    # 编辑章节
    │
    │── 管理员功能
    ├── AdminPage.ets          # 管理员主页
    └── AdminBookReviewPage.ets # 图书审核
```

## 功能特性

### ✅ 用户功能
- **登录注册**：支持用户/管理员模式登录，管理员需注册码验证
- **角色区分**：普通用户、作者、管理员不同界面和功能
- **个人中心**：支持头像更换（本地图片/网络URL）

### ✅ 普通用户（4个Tab）
- **首页**：推荐图书列表，支持触底加载
- **热榜**：热门排行榜
- **分类**：左侧分类列表，右侧小说网格
- **书架**：收藏的小说，支持移除
- **我的**：用户信息、作者申请、退出登录

### ✅ 作者功能
- **创作中心**：管理个人作品
- **添加新书**：填写书籍信息，支持网络图片URL封面
- **章节管理**：添加/编辑/删除章节

### ✅ 管理员功能
- **图书审核**：审核待上架图书
- **用户管理**：管理用户和作者

### ✅ 图书阅读
- **图书详情**：评分统计、简介、章节目录
- **章节阅读**：字体大小调节、阅读主题切换、流畅滚动
- **书评系统**：评分、评论、删除自己的评论

### ✅ 核心功能
- **触底加载**：首页和分类页支持滚动到底部自动加载
- **评分系统**：图书评分统计，评分分布可视化
- **书架管理**：添加/移除小说，自动保存阅读进度

## 开发规范

### 命名规范
- ✅ 驼峰命名法：`bookList`, `currentPage`, `handleLogin()`
- ✅ 组件名：`BookCard`, `LoadingView`, `EmptyView`
- ✅ 服务类：`UserService`, `BookService`

### 代码规范
- ✅ 使用 `export` 和 `import` 模块化管理
- ✅ 所有组件使用 `@Component` 装饰器
- ✅ 所有API调用统一通过Service层
- ✅ 统一的错误处理和Toast提示

## 配置说明

### 1. 修改后端地址

编辑 `utils/Constant.ets`，修改 `BASE_URL`：

```typescript
static readonly BASE_URL: string = 'http://你的后端地址:8080/api';
```

### 2. 网络权限

已在 `module.json5` 中配置：

```json
"requestPermissions": [
  { "name": "ohos.permission.INTERNET" }
]
```

### 3. 路由配置

已在 `main_pages.json` 中配置所有页面路由。

## 运行项目

### 1. 启动后端服务
确保Spring Boot后端服务运行在 `http://localhost:8080`

### 2. 运行鸿蒙前端
在DevEco Studio中：
- 打开项目
- 连接设备或启动模拟器
- 点击运行按钮

### 3. 测试账号
- **管理员**：`admin` / `admin123`
- **普通用户**：注册新用户

## 技术亮点

### 🎯 核心技术
- ✅ ArkTS 语言
- ✅ 模块化架构（utils/models/services/components/pages）
- ✅ 组件化开发（4个公共组件）
- ✅ 状态管理（@State, @Prop, @StorageLink, @Watch）

### 🎯 功能亮点
- ✅ JWT Token 认证
- ✅ 本地数据持久化（preferences）
- ✅ 触底加载（onReachEnd）
- ✅ 弹簧回弹效果（edgeEffect: Spring）
- ✅ 页面刷新信号（AppStorage）
- ✅ 统一的 HTTP 请求封装
- ✅ 完整的错误处理

### 🎯 UI/UX
- ✅ 渐变色主题设计
- ✅ 精美的卡片布局
- ✅ 流畅的页面切换动画
- ✅ 骨架屏加载效果
- ✅ 空状态友好提示
- ✅ 头像更换弹窗

## API接口调用示例

### 用户登录
```typescript
import { UserService } from '../services/UserService';

const response = await UserService.login(username, password);
if (response.isSuccess()) {
  const token = response.data.token;
  const user = new User(response.data.user);
}
```

### 获取图书列表（分页）
```typescript
import { BookService } from '../services/BookService';

const response = await BookService.getBookList(page, size);
if (response.isSuccess()) {
  const pageData = new PageData<Book>(response.data);
  const books = pageData.list.map(item => new Book(item));
  const hasMore = pageData.hasMore;
}
```

### 添加到书架
```typescript
import { BookshelfService } from '../services/BookshelfService';

const response = await BookshelfService.addToBookshelf(bookId);
if (response.isSuccess()) {
  ToastUtil.success('已添加到书架');
}
```

## 常见问题

### Q1: 网络请求失败？
- 检查后端服务是否启动
- 检查 `Constant.ets` 中的 `BASE_URL` 是否正确
- 检查网络权限是否配置

### Q2: Token过期？
- 系统会自动检测401错误并清除Token
- 提示用户重新登录

### Q3: 触底加载不生效？
- 确保List组件添加了 `onReachEnd()` 回调
- 检查 `hasMore` 状态是否正确

## 项目完成度

### 数据库 ✓
- [x] 至少6张表
- [x] 小说表≥50条数据

### 后端 ✓
- [x] Spring Boot + MySQL 正常运行
- [x] JWT 认证
- [x] 统一返回格式
- [x] 分页查询
- [x] 评分系统（简单平均算法）

### 前端 ✓
- [x] 鸿蒙 App 正常运行
- [x] **20个页面**（认证2 + 用户6 + 图书3 + 作者6 + 管理员3）
- [x] 4个 Tab 页（首页、热榜、分类、书架、我的）
- [x] 多个页面超出一屏（支持滚动）
- [x] ≥10次前后端交互
- [x] 触底加载功能
- [x] 代码模块化封装（44个文件）
- [x] 驼峰命名规范
- [x] 作者创作功能
- [x] 书评评分功能
- [x] 头像更换功能

## 开发环境

- **DevEco Studio**: 5.0.5 Release
- **API Version**: 12
- **Language**: ArkTS

## 许可证

MIT License

---

**前端开发完成！** 🎉
