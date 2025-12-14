# 小说阅读平台 - 后端项目

## 项目简介

基于 Spring Boot + MySQL + MyBatis Plus 的小说阅读平台后端 API 服务。支持小说内容存储、用户管理、章节阅读、评论评分、作者创作、管理员审核等功能。

## 技术栈

- **框架**: Spring Boot 2.7.14
- **ORM**: MyBatis Plus 3.5.3
- **数据库**: MySQL 8.0
- **安全**: JWT + BCrypt
- **工具**: Lombok

## 项目结构（47个Java文件）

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
│   ├── UserService            # 用户服务
│   ├── BookService            # 图书服务
│   ├── CategoryService        # 分类服务
│   ├── ChapterService         # 章节服务
│   ├── BookshelfService       # 书架服务
│   ├── CommentService         # 评论服务（评分计算）
│   ├── AdminService           # 管理员服务
│   └── RejectionRecordService # 打回记录
│
├── mapper/                     # 数据访问层（9个）
│   ├── UserMapper, BookMapper, CategoryMapper
│   ├── ChapterMapper, BookshelfMapper
│   ├── BookCommentMapper, CommentLikeMapper
│   └── AuthorApplicationMapper, RejectionRecordMapper
│
├── entity/                     # 实体类（9个）
│   ├── User, Book, Category, Chapter, Bookshelf
│   ├── BookComment, CommentLike
│   └── AuthorApplication, RejectionRecord
│
├── dto/                        # 数据传输对象（5个）
│   ├── Result, PageResult
│   ├── LoginRequest, RegisterRequest
│   └── BookshelfItemDTO
│
├── config/                     # 配置类（2个）
│   ├── WebConfig              # Web配置（拦截器）
│   └── CorsConfig             # 跨域配置
│
├── util/                       # 工具类（2个）
│   ├── JwtUtil                # JWT工具
│   └── PasswordUtil           # 密码工具
│
├── interceptor/
│   └── JwtInterceptor         # JWT拦截器
│
├── exception/
│   └── GlobalExceptionHandler # 全局异常处理
│
└── HarmonyBookApplication.java # 启动类
```

## 快速开始

### 1. 数据库配置

创建数据库并执行SQL脚本：

```bash
mysql -u root -p < src/main/resources/database.sql
```

### 2. 修改配置

编辑 `src/main/resources/application.yml`，修改数据库连接信息：

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/harmony_book
    username: root
    password: your_password
```

### 3. 运行项目

```bash
# Maven方式
mvn spring-boot:run

# 或打包运行
mvn clean package
java -jar target/harmony-book-backend-1.0.0.jar
```

项目启动后访问：http://localhost:8080

## API接口清单（30+接口）

### 用户认证

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| POST | /api/user/register | 用户注册 | 否 |
| POST | /api/user/login | 用户登录 | 否 |
| GET | /api/user/info | 获取用户信息 | 是 |
| PUT | /api/user/avatar | 更新头像 | 是 |
| POST | /api/user/apply-author | 申请成为作者 | 是 |

### 图书管理

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| GET | /api/book/list | 图书列表（分页） | 否 |
| GET | /api/book/{bookId} | 图书详情 | 否 |
| GET | /api/book/search | 搜索图书 | 否 |
| GET | /api/book/recommend | 推荐图书 | 否 |

### 分类管理

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| GET | /api/category/list | 分类列表 | 否 |
| GET | /api/category/{categoryId}/books | 分类下的图书 | 否 |

### 章节管理

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| GET | /api/chapter/list/{bookId} | 章节列表 | 否 |
| GET | /api/chapter/{chapterId} | 章节内容 | 否 |

### 书架管理

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| GET | /api/bookshelf/list | 我的书架 | 是 |
| POST | /api/bookshelf/add | 添加到书架 | 是 |
| DELETE | /api/bookshelf/remove/{bookId} | 移除书架 | 是 |
| PUT | /api/bookshelf/progress | 更新阅读进度 | 是 |

### 评论管理

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| GET | /api/comments/book/{bookId} | 获取图书评论 | 否 |
| GET | /api/comments/book/{bookId}/rating-stats | 评分统计 | 否 |
| POST | /api/comments | 发表评论 | 是 |
| DELETE | /api/comments/{commentId} | 删除评论 | 是 |
| POST | /api/comments/{commentId}/like | 点赞评论 | 是 |

### 作者功能

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| GET | /api/author/books | 获取作者的图书 | 是 |
| POST | /api/author/book | 创建新书 | 是 |
| PUT | /api/author/book/{bookId} | 更新图书 | 是 |
| DELETE | /api/author/book/{bookId} | 删除图书 | 是 |
| POST | /api/author/chapter | 添加章节 | 是 |
| PUT | /api/author/chapter/{chapterId} | 更新章节 | 是 |
| DELETE | /api/author/chapter/{chapterId} | 删除章节 | 是 |

### 管理员功能

| 方法 | 路径 | 说明 | Token |
|------|------|------|-------|
| POST | /api/admin/register | 管理员注册（需注册码） | 否 |
| GET | /api/admin/books/reviewing | 待审核图书 | 是 |
| POST | /api/admin/books/{bookId}/approve | 审核通过 | 是 |
| POST | /api/admin/books/{bookId}/reject | 审核拒绝 | 是 |
| GET | /api/admin/author-applications | 作者申请列表 | 是 |
| POST | /api/admin/author-applications/{id}/approve | 批准作者申请 | 是 |

## 统一返回格式

```json
{
  "code": 200,
  "message": "成功",
  "data": {},
  "timestamp": 1234567890
}
```

## 数据库（9张表）

| 表名 | 说明 |
|-----|------|
| user | 用户表（role: user/author/admin） |
| category | 分类表（10个分类） |
| book | 图书表（含评分、审核状态） |
| chapter | 章节表（含审核状态） |
| bookshelf | 书架表 |
| author_application | 作者申请表 |
| rejection_record | 打回记录表 |
| book_comment | 评论表（支持评分） |
| comment_like | 评论点赞表 |

## 测试账号

- **管理员**: admin / 123456
- **作者**: user / 123456
- **管理员注册码**: ADMIN123

## 开发说明

### 添加新接口

1. 在对应的Service中添加业务方法
2. 在对应的Controller中添加接口
3. 如需权限验证，在WebConfig中配置拦截路径

### 数据库字段命名

- 使用下划线命名：`user_id`, `book_name`
- MyBatis Plus自动转换为驼峰：`userId`, `bookName`

### 密码加密

使用BCrypt加密，示例：

```java
String encoded = PasswordUtil.encode("password");
boolean matches = PasswordUtil.matches("password", encoded);
```

### JWT认证

Token有效期24小时，Header格式：

```
Authorization: Bearer <token>
```

## 常见问题

### Q1: 启动报错连接数据库失败？
- 检查MySQL是否启动
- 检查application.yml中的数据库配置
- 确认数据库harmony_book已创建

### Q2: 接口返回401？
- 检查Token是否正确
- 检查Token是否过期
- 确认接口路径是否在拦截器白名单中

### Q3: 跨域问题？
- 已配置CorsConfig，允许所有来源
- 确认前端请求携带正确的Header

## 项目特点

✅ 三层架构清晰（Controller - Service - Mapper）  
✅ 统一返回格式（Result + PageResult）  
✅ JWT 无状态认证  
✅ 全局异常处理  
✅ 跨域配置  
✅ 分页查询支持  
✅ 密码 BCrypt 加密  
✅ 代码规范（驼峰命名）  
✅ 评论评分系统  
✅ 作者创作功能  
✅ 管理员审核功能  
✅ 头像更新功能  

## 部署

```bash
# 打包
mvn clean package -DskipTests

# 运行
java -jar target/harmony-book-backend-1.0.0.jar

# 后台运行
nohup java -jar target/harmony-book-backend-1.0.0.jar > app.log 2>&1 &
```

## 开发团队

高级鸿蒙工程师

## 许可证

MIT License
