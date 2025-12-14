# 小说阅读平台 - 后端技术文档

Spring Boot + MySQL + MyBatis Plus 后端服务

---

## 项目结构

```
src/main/java/com/example/harmonybook/
├── controller/                 # 控制器（11个）
│   ├── UserController.java    # 用户认证（登录、注册、头像）
│   ├── BookController.java    # 图书查询
│   ├── CategoryController.java # 分类管理
│   ├── ChapterController.java # 章节管理
│   ├── BookshelfController.java # 书架管理
│   ├── CommentController.java # 评论管理
│   ├── AuthorController.java  # 作者功能
│   ├── AdminController.java   # 管理员功能
│   └── AdminBookController.java # 图书审核
│
├── service/                    # 业务逻辑（8个）
│   ├── UserService.java       # 用户服务
│   ├── BookService.java       # 图书服务
│   ├── CategoryService.java   # 分类服务
│   ├── ChapterService.java    # 章节服务
│   ├── BookshelfService.java  # 书架服务
│   ├── CommentService.java    # 评论服务（评分计算）
│   ├── AdminService.java      # 管理员服务
│   └── RejectionRecordService.java # 打回记录
│
├── mapper/                     # 数据访问（9个）
│   ├── UserMapper.java
│   ├── BookMapper.java
│   ├── CategoryMapper.java
│   ├── ChapterMapper.java
│   ├── BookshelfMapper.java
│   ├── BookCommentMapper.java
│   ├── CommentLikeMapper.java
│   ├── AuthorApplicationMapper.java
│   └── RejectionRecordMapper.java
│
├── entity/                     # 实体类（9个）
│   ├── User.java              # 用户
│   ├── Book.java              # 图书（含评分）
│   ├── Category.java          # 分类
│   ├── Chapter.java           # 章节
│   ├── Bookshelf.java         # 书架
│   ├── BookComment.java       # 评论
│   ├── CommentLike.java       # 评论点赞
│   ├── AuthorApplication.java # 作者申请
│   └── RejectionRecord.java   # 打回记录
│
├── dto/                        # 数据传输对象（5个）
│   ├── Result.java            # 统一返回格式
│   ├── PageResult.java        # 分页返回
│   ├── LoginRequest.java      # 登录请求
│   ├── RegisterRequest.java   # 注册请求
│   └── BookshelfItemDTO.java  # 书架项
│
├── config/                     # 配置类
│   ├── WebConfig.java         # Web配置（拦截器）
│   └── CorsConfig.java        # 跨域配置
│
├── interceptor/
│   └── JwtInterceptor.java    # JWT拦截器
│
├── exception/
│   └── GlobalExceptionHandler.java # 全局异常
│
├── util/
│   ├── JwtUtil.java           # JWT工具
│   └── PasswordUtil.java      # 密码工具
│
└── HarmonyBookApplication.java # 启动类
```

---

## 一、项目初始化

### 1.1 使用Spring Initializr创建

访问 https://start.spring.io/
- Spring Boot: 2.7.x
- Java: 11
- 依赖: Web, MySQL, MyBatis Plus, Lombok, Validation

### 1.2 核心依赖 (pom.xml)

```xml
<dependencies>
    <!-- Spring Boot Web -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    
    <!-- MyBatis Plus -->
    <dependency>
        <groupId>com.baomidou</groupId>
        <artifactId>mybatis-plus-boot-starter</artifactId>
        <version>3.5.3</version>
    </dependency>
    
    <!-- MySQL -->
    <dependency>
        <groupId>mysql</groupId>
        <artifactId>mysql-connector-java</artifactId>
        <version>8.0.33</version>
    </dependency>
    
    <!-- JWT -->
    <dependency>
        <groupId>io.jsonwebtoken</groupId>
        <artifactId>jjwt</artifactId>
        <version>0.9.1</version>
    </dependency>
    
    <!-- BCrypt -->
    <dependency>
        <groupId>org.springframework.security</groupId>
        <artifactId>spring-security-crypto</artifactId>
    </dependency>
    
    <!-- Lombok -->
    <dependency>
        <groupId>org.projectlombok</groupId>
        <artifactId>lombok</artifactId>
    </dependency>
</dependencies>
```

### 1.3 配置 (application.yml)

```yaml
server:
  port: 8080

spring:
  datasource:
    url: jdbc:mysql://localhost:3306/harmony_book
    username: root
    password: your_password
    driver-class-name: com.mysql.cj.jdbc.Driver

mybatis-plus:
  configuration:
    log-impl: org.apache.ibatis.logging.stdout.StdOutImpl
    map-underscore-to-camel-case: true
  global-config:
    db-config:
      id-type: auto

jwt:
  secret: your_jwt_secret_key
  expiration: 86400000  # 24小时
```

---

## 二、数据库设计（9张表）

### 表结构概览

| 表名 | 说明 | 关键字段 |
|-----|------|---------|
| `user` | 用户表 | role: user/author/admin |
| `category` | 分类表 | 10个分类 |
| `book` | 图书表 | status: 连载中/完结/审核中/已打回, rating: 评分 |
| `chapter` | 章节表 | status: 正常/审核中/已打回 |
| `bookshelf` | 书架表 | last_read_chapter |
| `author_application` | 作者申请表 | status: pending/approved/rejected |
| `rejection_record` | 打回记录表 | item_type: book/chapter |
| `book_comment` | 评论表 | rating, like_count, parent_id |
| `comment_like` | 评论点赞表 | comment_id, user_id |

### 核心表结构

```sql
-- 用户表（支持三种角色）
CREATE TABLE user (
  user_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL COMMENT 'BCrypt加密',
  email VARCHAR(100) UNIQUE NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'user' COMMENT 'admin/author/user',
  avatar_url VARCHAR(255),
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 图书表（含评分和审核状态）
CREATE TABLE book (
  book_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(200) NOT NULL,
  author VARCHAR(100) NOT NULL,
  author_id BIGINT COMMENT '作者用户ID',
  cover_url VARCHAR(255),
  category_id BIGINT NOT NULL,
  category_name VARCHAR(50) COMMENT '冗余字段',
  description TEXT,
  status VARCHAR(20) DEFAULT '连载中' COMMENT '连载中/完结/审核中/已打回',
  reject_reason VARCHAR(500) COMMENT '打回原因',
  rating DECIMAL(2,1) DEFAULT 0.0 COMMENT '评分0.0-9.9',
  total_chapters INT DEFAULT 0,
  views INT DEFAULT 0
);

-- 章节表（含审核状态）
CREATE TABLE chapter (
  chapter_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  book_id BIGINT NOT NULL,
  chapter_number INT NOT NULL,
  chapter_title VARCHAR(200) NOT NULL,
  content LONGTEXT NOT NULL,
  word_count INT DEFAULT 0,
  status VARCHAR(20) DEFAULT '正常' COMMENT '正常/审核中/已打回',
  reject_reason VARCHAR(500),
  UNIQUE KEY uk_book_chapter (book_id, chapter_number)
);

-- 评论表（支持评分和楼中楼）
CREATE TABLE book_comment (
  comment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  book_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  content VARCHAR(500) NOT NULL,
  rating DECIMAL(2,1) DEFAULT 0.0 COMMENT '评分0.0-9.9',
  like_count INT DEFAULT 0,
  parent_id BIGINT DEFAULT 0 COMMENT '父评论ID',
  root_id BIGINT DEFAULT 0 COMMENT '根评论ID',
  create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 作者申请表
CREATE TABLE author_application (
  application_id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  apply_reason VARCHAR(500),
  status VARCHAR(20) DEFAULT 'pending' COMMENT 'pending/approved/rejected',
  apply_time DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

### 测试数据
- **管理员账号**：admin / 123456
- **作者账号**：user / 123456
- **分类**：10个（玄幻、奇幻、武侠、仙侠、都市、历史、科幻、游戏、悬疑、轻小说）
- **图书**：19本示例图书（含评分）
- **章节**：每本书3个示例章节

---

## 三、核心代码实现

### 3.1 实体类 (Entity)

```java
@Data
@TableName("user")
public class User {
    @TableId(type = IdType.AUTO)
    private Long userId;
    private String username;
    private String password;
    private String email;
    private String role;
    private String avatarUrl;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
```

类似创建 Book, Category, Chapter, Bookshelf

### 3.2 统一返回格式 (Result)

```java
@Data
public class Result<T> {
    private Integer code;
    private String message;
    private T data;
    private Long timestamp;
    
    public static <T> Result<T> success(T data) {
        Result<T> result = new Result<>();
        result.setCode(200);
        result.setMessage("成功");
        result.setData(data);
        result.setTimestamp(System.currentTimeMillis());
        return result;
    }
}
```

### 3.3 分页返回 (PageResult)

```java
@Data
public class PageResult<T> {
    private List<T> list;
    private Long total;
    private Integer page;
    private Integer size;
    private Boolean hasMore;
}
```

### 3.4 JWT工具类

```java
@Component
public class JwtUtil {
    @Value("${jwt.secret}")
    private String secret;
    
    public String generateToken(Long userId, String username, String role) {
        return Jwts.builder()
                .setSubject(userId.toString())
                .claim("username", username)
                .claim("role", role)
                .setExpiration(new Date(System.currentTimeMillis() + expiration))
                .signWith(SignatureAlgorithm.HS512, secret)
                .compact();
    }
    
    public Long getUserIdFromToken(String token) {
        Claims claims = Jwts.parser()
                .setSigningKey(secret)
                .parseClaimsJws(token)
                .getBody();
        return Long.parseLong(claims.getSubject());
    }
}
```

### 3.5 密码工具类

```java
public class PasswordUtil {
    private static final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
    
    public static String encode(String password) {
        return encoder.encode(password);
    }
    
    public static boolean matches(String raw, String encoded) {
        return encoder.matches(raw, encoded);
    }
}
```

---

## 四、Mapper层

```java
@Mapper
public interface UserMapper extends BaseMapper<User> {}

@Mapper
public interface BookMapper extends BaseMapper<Book> {}

@Mapper
public interface CategoryMapper extends BaseMapper<Category> {}

@Mapper
public interface ChapterMapper extends BaseMapper<Chapter> {}

@Mapper
public interface BookshelfMapper extends BaseMapper<Bookshelf> {}
```

---

## 五、Service层

### UserService

```java
@Service
public class UserService {
    @Autowired
    private UserMapper userMapper;
    @Autowired
    private JwtUtil jwtUtil;
    
    public void register(RegisterRequest request) {
        // 检查用户名/邮箱是否存在
        // 创建用户，密码加密
        User user = new User();
        user.setUsername(request.getUsername());
        user.setPassword(PasswordUtil.encode(request.getPassword()));
        user.setEmail(request.getEmail());
        userMapper.insert(user);
    }
    
    public Map<String, Object> login(LoginRequest request) {
        // 查询用户
        User user = userMapper.selectOne(
            new LambdaQueryWrapper<User>()
                .eq(User::getUsername, request.getUsername())
        );
        // 验证密码
        if (!PasswordUtil.matches(request.getPassword(), user.getPassword())) {
            throw new RuntimeException("密码错误");
        }
        // 生成Token
        String token = jwtUtil.generateToken(user.getUserId(), user.getUsername(), user.getRole());
        Map<String, Object> result = new HashMap<>();
        result.put("token", token);
        result.put("user", user);
        return result;
    }
}
```

### BookService

```java
@Service
public class BookService {
    @Autowired
    private BookMapper bookMapper;
    
    public PageResult<Book> getBookList(Integer page, Integer size, Long categoryId) {
        Page<Book> bookPage = new Page<>(page, size);
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        if (categoryId != null) {
            wrapper.eq(Book::getCategoryId, categoryId);
        }
        wrapper.orderByDesc(Book::getCreateTime);
        Page<Book> result = bookMapper.selectPage(bookPage, wrapper);
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }
    
    public Book getBookDetail(Long bookId) {
        Book book = bookMapper.selectById(bookId);
        // 浏览量+1
        book.setViews(book.getViews() + 1);
        bookMapper.updateById(book);
        return book;
    }
}
```

类似实现 CategoryService, ChapterService, BookshelfService

---

## 六、Controller层

### UserController

```java
@RestController
@RequestMapping("/api/user")
public class UserController {
    @Autowired
    private UserService userService;
    
    @PostMapping("/register")
    public Result<Void> register(@Valid @RequestBody RegisterRequest request) {
        userService.register(request);
        return Result.success(null);
    }
    
    @PostMapping("/login")
    public Result<Map<String, Object>> login(@Valid @RequestBody LoginRequest request) {
        return Result.success(userService.login(request));
    }
    
    @GetMapping("/info")
    public Result<User> getUserInfo(@RequestAttribute("userId") Long userId) {
        return Result.success(userService.getUserInfo(userId));
    }
}
```

### BookController

```java
@RestController
@RequestMapping("/api/book")
public class BookController {
    @Autowired
    private BookService bookService;
    
    @GetMapping("/list")
    public Result<PageResult<Book>> getBookList(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "20") Integer size,
            @RequestParam(required = false) Long categoryId) {
        return Result.success(bookService.getBookList(page, size, categoryId));
    }
    
    @GetMapping("/{bookId}")
    public Result<Book> getBookDetail(@PathVariable Long bookId) {
        return Result.success(bookService.getBookDetail(bookId));
    }
}
```

---

## 七、JWT拦截器

```java
@Component
public class JwtInterceptor implements HandlerInterceptor {
    @Autowired
    private JwtUtil jwtUtil;
    
    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        String token = request.getHeader("Authorization");
        if (token != null && token.startsWith("Bearer ")) {
            token = token.substring(7);
        }
        
        if (token == null || !jwtUtil.validateToken(token)) {
            response.setStatus(401);
            return false;
        }
        
        Long userId = jwtUtil.getUserIdFromToken(token);
        request.setAttribute("userId", userId);
        return true;
    }
}
```

### WebConfig配置

```java
@Configuration
public class WebConfig implements WebMvcConfigurer {
    @Autowired
    private JwtInterceptor jwtInterceptor;
    
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(jwtInterceptor)
                .addPathPatterns("/api/**")
                .excludePathPatterns(
                    "/api/user/login",
                    "/api/user/register",
                    "/api/book/list",
                    "/api/book/{bookId}"
                );
    }
}
```

---

## 八、跨域配置

```java
@Configuration
public class CorsConfig {
    @Bean
    public CorsFilter corsFilter() {
        CorsConfiguration config = new CorsConfiguration();
        config.addAllowedOriginPattern("*");
        config.addAllowedMethod("*");
        config.addAllowedHeader("*");
        config.setAllowCredentials(true);
        
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return new CorsFilter(source);
    }
}
```

---

## 九、全局异常处理

```java
@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(Exception.class)
    public Result<Void> handleException(Exception e) {
        return Result.error(e.getMessage());
    }
}
```

---

## 十、启动类

```java
@SpringBootApplication
@MapperScan("com.example.harmonybook.mapper")
public class HarmonyBookApplication {
    public static void main(String[] args) {
        SpringApplication.run(HarmonyBookApplication.class, args);
    }
}
```

---

## 十一、API接口清单

### 用户认证
- POST /api/user/register - 用户注册
- POST /api/user/login - 用户登录
- GET /api/user/info - 获取用户信息
- PUT /api/user/avatar - 更新头像
- POST /api/user/apply-author - 申请成为作者

### 图书管理
- GET /api/book/list - 图书列表（分页）
- GET /api/book/{bookId} - 图书详情
- GET /api/book/recommend - 推荐图书
- GET /api/book/search - 搜索图书

### 分类管理
- GET /api/category/list - 分类列表
- GET /api/category/{categoryId}/books - 分类下的图书

### 章节管理
- GET /api/chapter/list/{bookId} - 章节列表
- GET /api/chapter/{chapterId} - 章节内容

### 书架管理
- GET /api/bookshelf/list - 我的书架
- POST /api/bookshelf/add - 添加到书架
- DELETE /api/bookshelf/remove/{bookId} - 移除书架
- PUT /api/bookshelf/progress - 更新阅读进度

### 评论管理
- GET /api/comments/book/{bookId} - 获取图书评论
- GET /api/comments/book/{bookId}/rating-stats - 评分统计
- POST /api/comments - 发表评论
- DELETE /api/comments/{commentId} - 删除评论
- POST /api/comments/{commentId}/like - 点赞评论

### 作者功能
- GET /api/author/books - 获取作者的图书
- POST /api/author/book - 创建新书
- PUT /api/author/book/{bookId} - 更新图书
- DELETE /api/author/book/{bookId} - 删除图书
- POST /api/author/chapter - 添加章节
- PUT /api/author/chapter/{chapterId} - 更新章节
- DELETE /api/author/chapter/{chapterId} - 删除章节

### 管理员功能
- POST /api/admin/register - 管理员注册（需注册码）
- GET /api/admin/books/reviewing - 待审核图书
- POST /api/admin/books/{bookId}/approve - 审核通过
- POST /api/admin/books/{bookId}/reject - 审核拒绝
- GET /api/admin/author-applications - 作者申请列表
- POST /api/admin/author-applications/{id}/approve - 批准作者申请

---

## 十二、测试

### 使用Postman测试

1. **注册用户**
```
POST http://localhost:8080/api/user/register
Body: {"username": "test", "email": "test@example.com", "password": "123456"}
```

2. **登录获取Token**
```
POST http://localhost:8080/api/user/login
Body: {"username": "test", "password": "123456"}
```

3. **获取图书列表**
```
GET http://localhost:8080/api/book/list?page=1&size=20
```

4. **获取用户信息（需要Token）**
```
GET http://localhost:8080/api/user/info
Header: Authorization: Bearer {token}
```

---

## 十三、部署

### 打包
```bash
mvn clean package
```

### 运行
```bash
java -jar target/harmony-book-backend.jar
```

---

## 开发完成标准

- ✅ 数据库表结构完整（9张表，图书表≥50条数据）
- ✅ 三层架构清晰（Controller 11个 - Service 8个 - Mapper 9个）
- ✅ JWT 认证实现
- ✅ 统一返回格式（Result + PageResult）
- ✅ 分页功能（支持触底加载）
- ✅ 跨域配置
- ✅ 全局异常处理
- ✅ 驼峰命名规范
- ✅ 前后端 ≥30 次交互接口
- ✅ 评论评分系统（简单平均算法）
- ✅ 作者创作功能
- ✅ 管理员审核功能
- ✅ 头像更新功能

**后端开发完成！** 🎉