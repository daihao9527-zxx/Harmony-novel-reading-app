import router from '@ohos.router';
import picker from '@ohos.file.picker';
import { User } from '../models/User';
import { StorageUtil } from '../utils/StorageUtil';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';
import { AuthorService } from '../services/AuthorService';
import { UserService } from '../services/UserService';
import promptAction from '@ohos.promptAction';

/**
 * 我的页面 - 美化版
 */
@Component
export struct MinePage {
  @State user: User = new User();
  @State avatarScale: number = 1.0;
  @State showAvatarDialog: boolean = false;  // 显示头像更改弹窗
  @State avatarUrlInput: string = '';  // 网络头像URL输入
  @State showUrlInput: boolean = false;  // 是否显示URL输入
  @StorageLink('minePageShouldRefresh') minePageShouldRefresh: boolean = false;
  private refreshCheckInterval: number = -1;
  
  aboutToAppear() {
    console.info('[MinePage] aboutToAppear called');
    this.loadUserInfo();
    // 启动定时检查刷新标志
    console.info('[MinePage] Starting refresh check interval');
    this.refreshCheckInterval = setInterval(() => {
      const shouldRefresh = this.minePageShouldRefresh;
      if (shouldRefresh) {
        console.info('[MinePage] Refresh flag detected, reloading user info...');
        this.loadUserInfo();
        AppStorage.setOrCreate('minePageShouldRefresh', false);
      }
    }, 500);
    console.info(`[MinePage] Interval started with ID: ${this.refreshCheckInterval}`);
  }
  
  aboutToDisappear() {
    if (this.refreshCheckInterval >= 0) {
      clearInterval(this.refreshCheckInterval);
    }
  }
  
  /**
   * 加载用户信息
   */
  loadUserInfo() {
    // 从AppStorage读取用户信息（临时方案）
    const userInfoStr = AppStorage.get<string>('currentUserInfo');
    console.info(`[MinePage] Loading user info from AppStorage: ${userInfoStr ? 'found' : 'not found'}`);
    if (userInfoStr) {
      this.user = new User(JSON.parse(userInfoStr));
      console.info(`[MinePage] User loaded: ${this.user.username}`);
    } else {
      this.user = new User();
      console.info('[MinePage] No user info, reset to default');
    }
  }
  
  /**
   * 选择本地头像图片
   */
  async selectLocalAvatar() {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });
      
      if (result.photoUris && result.photoUris.length > 0) {
        await this.updateAvatar(result.photoUris[0]);
      }
    } catch (error) {
      console.error('Select avatar failed:', error);
      ToastUtil.error('选择图片失败');
    }
  }
  
  /**
   * 使用网络图片URL更新头像
   */
  async useNetworkAvatar() {
    const url = this.avatarUrlInput.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      ToastUtil.warning('请输入有效的图片URL');
      return;
    }
    await this.updateAvatar(url);
  }
  
  /**
   * 更新头像
   */
  async updateAvatar(avatarUrl: string) {
    try {
      const response = await UserService.updateAvatar(avatarUrl);
      if (response.isSuccess()) {
        // 更新本地用户信息
        this.user.avatarUrl = avatarUrl;
        // 更新 AppStorage
        AppStorage.setOrCreate('currentUserInfo', JSON.stringify(this.user));
        ToastUtil.success('头像更新成功');
        this.showAvatarDialog = false;
        this.avatarUrlInput = '';
      } else {
        ToastUtil.error(response.message || '更新失败');
      }
    } catch (error) {
      console.error('Update avatar failed:', error);
      ToastUtil.error('更新失败');
    }
  }
  
  /**
   * 退出登录
   */
  handleLogout() {
    promptAction.showDialog({
      title: '提示',
      message: '确定要退出登录吗？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确定', color: '#FF4D4F' }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        // 清除AppStorage中的用户信息
        AppStorage.setOrCreate('currentUserInfo', '');
        AppStorage.setOrCreate('currentToken', '');
        console.info('[MinePage] Logged out, user info cleared');
        ToastUtil.success('已退出登录');
        router.replaceUrl({ url: 'pages/LoginPage' });
      }
    });
  }
  
  /**
   * 通用菜单项点击处理
   */
  handleMenuClick(title: string) {
    ToastUtil.success(`${title}功能待开发`);
  }
  
  /**
   * 申请成为作者
   */
  applyForAuthor() {
    promptAction.showDialog({
      title: '申请成为作者',
      message: '申请成为作者后，您将可以发布和管理自己的作品。是否确认申请？',
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '确认申请', color: Constant.PRIMARY_COLOR }
      ]
    }, (err, data) => {
      if (data.index === 1) {
        this.submitAuthorApplication();
      }
    });
  }
  
  /**
   * 提交作者申请
   */
  async submitAuthorApplication() {
    try {
      const response = await AuthorService.applyAuthor();
      if (response.isSuccess()) {
        ToastUtil.success('申请已提交，等待管理员审核');
      } else {
        ToastUtil.error(response.message || '申请失败');
      }
    } catch (error) {
      console.error('Submit author application failed:', error);
      ToastUtil.error('申请失败');
    }
  }
  
  /**
   * 进入创作中心
   */
  manageMyBooks() {
    router.pushUrl({
      url: 'pages/AuthorWorkspacePage'
    });
  }
  
  /**
   * 菜单项构建器 - 美化版
   */
  @Builder MenuItemBuilder(icon: string, title: string, showArrow: boolean = true) {
    Row() {
      // 图标容器
      Column() {
        Text(icon)
          .fontSize(20)
      }
      .width(40)
      .height(40)
      .borderRadius(12)
      .backgroundColor('rgba(255, 107, 107, 0.08)')
      .justifyContent(FlexAlign.Center)
      .margin({ right: 14 })
      
      Text(title)
        .fontSize(15)
        .fontColor(Constant.TEXT_COLOR)
      
      Blank()
      
      if (showArrow) {
        Text('›')
          .fontSize(22)
          .fontColor(Constant.TEXT_COLOR_DISABLED)
      }
    }
    .width('100%')
    .height(64)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      this.handleMenuClick(title);
    })
  }
  
  build() {
    Stack() {
      Scroll() {
        Column() {
          // 用户信息卡片 - 渐变背景
        Stack({ alignContent: Alignment.TopEnd }) {
          Column() {
            // 头像（可点击更换）
            Stack() {
              // 头像外圈
              Column()
                .width(90)
                .height(90)
                .borderRadius(45)
                .border({ width: 3, color: 'rgba(255, 255, 255, 0.5)' })
              
              // 头像内容
              if (this.user.avatarUrl) {
                Image(this.user.avatarUrl)
                  .width(80)
                  .height(80)
                  .borderRadius(40)
                  .objectFit(ImageFit.Cover)
              } else {
                Column() {
                  Text('👤')
                    .fontSize(45)
                }
                .width(80)
                .height(80)
                .borderRadius(40)
                .backgroundColor('rgba(255, 255, 255, 0.3)')
                .justifyContent(FlexAlign.Center)
              }
              
              // 编辑提示
              Column() {
                Text('📷')
                  .fontSize(14)
              }
              .width(28)
              .height(28)
              .borderRadius(14)
              .backgroundColor('rgba(0, 0, 0, 0.5)')
              .justifyContent(FlexAlign.Center)
              .position({ x: 56, y: 56 })
            }
            .margin({ top: 20 })
            .scale({ x: this.avatarScale, y: this.avatarScale })
            .onClick(() => {
              animateTo({ duration: 100 }, (): void => { this.avatarScale = 0.9; });
              setTimeout((): void => {
                animateTo({ duration: 150 }, (): void => { this.avatarScale = 1.0; });
                this.showAvatarDialog = true;
              }, 100);
            })
            
            // 用户名
            Text(this.user.username || '未登录')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .margin({ top: 16 })
            
            // 邮箱
            Text(this.user.email || '')
              .fontSize(13)
              .fontColor('rgba(255, 255, 255, 0.8)')
              .margin({ top: 6 })
            
            // 成为作者按钮（非作者显示）
            if (!this.user.isAuthor()) {
              Button('✨ 申请成为作者')
                .fontSize(13)
                .fontColor(Constant.PRIMARY_COLOR)
                .backgroundColor('rgba(255, 255, 255, 0.95)')
                .borderRadius(18)
                .height(36)
                .padding({ left: 20, right: 20 })
                .margin({ top: 16 })
                .shadow({
                  radius: 8,
                  color: 'rgba(0, 0, 0, 0.1)',
                  offsetY: 4
                })
                .onClick(() => {
                  this.applyForAuthor();
                })
            }
            
            // 作者标识（作者显示）
            if (this.user.isAuthor()) {
              Row() {
                Text('✍️')
                  .fontSize(14)
                Text(' 认证作者')
                  .fontSize(13)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Medium)
              }
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .backgroundColor('rgba(255, 255, 255, 0.2)')
              .borderRadius(14)
              .margin({ top: 14 })
            }
          }
          .width('100%')
          .padding({ bottom: 24 })
          
          // 装饰圆形
          Column()
            .width(100)
            .height(100)
            .borderRadius(50)
            .backgroundColor('rgba(255, 255, 255, 0.1)')
            .position({ x: '80%', y: -30 })
        }
        .width('100%')
        .linearGradient({
          angle: 135,
          colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 0.7], ['#FEB47B', 1]]
        })
        .borderRadius({ bottomLeft: 24, bottomRight: 24 })
        
        // 功能列表
        Column() {
          // 作者功能组（仅作者可见）
          if (this.user.isAuthor()) {
            Column() {
              Row() {
                Column() {
                  Text('✍️')
                    .fontSize(20)
                }
                .width(40)
                .height(40)
                .borderRadius(12)
                .backgroundColor('rgba(102, 126, 234, 0.1)')
                .justifyContent(FlexAlign.Center)
                .margin({ right: 14 })
                
                Text('创作中心')
                  .fontSize(15)
                  .fontColor(Constant.TEXT_COLOR)
                
                Blank()
                
                Text('›')
                  .fontSize(22)
                  .fontColor(Constant.TEXT_COLOR_DISABLED)
              }
              .width('100%')
              .height(64)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                this.manageMyBooks();
              })
            }
            .width('100%')
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .margin({ bottom: 12 })
          }
          
          // 个人中心功能组
          Column() {
            this.MenuItemBuilder('📖', '阅读历史')
            Divider().height(1).color('#F5F5F5').margin({ left: 70 })
            this.MenuItemBuilder('📥', '下载管理')
            Divider().height(1).color('#F5F5F5').margin({ left: 70 })
            this.MenuItemBuilder('💬', '我的评论')
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.04)',
            offsetY: 2
          })
          .margin({ bottom: 12 })
          
          // 系统设置功能组
          Column() {
            this.MenuItemBuilder('🔔', '消息通知')
            Divider().height(1).color('#F5F5F5').margin({ left: 70 })
            this.MenuItemBuilder('⚙️', '设置中心')
            Divider().height(1).color('#F5F5F5').margin({ left: 70 })
            this.MenuItemBuilder('🗑️', '清除缓存')
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.04)',
            offsetY: 2
          })
          .margin({ bottom: 12 })
          
          // 其他功能组
          Column() {
            this.MenuItemBuilder('💡', '帮助与反馈')
            Divider().height(1).color('#F5F5F5').margin({ left: 70 })
            this.MenuItemBuilder('ℹ️', '关于我们')
          }
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.04)',
            offsetY: 2
          })
          .margin({ bottom: 12 })
          
          // 退出登录
          Row() {
            Column() {
              Text('🚪')
                .fontSize(18)
            }
            .width(40)
            .height(40)
            .borderRadius(12)
            .backgroundColor('rgba(255, 77, 79, 0.08)')
            .justifyContent(FlexAlign.Center)
            .margin({ right: 14 })
            
            Text('退出登录')
              .fontSize(15)
              .fontColor(Constant.ERROR_COLOR)
            
            Blank()
            
            Text('›')
              .fontSize(22)
              .fontColor(Constant.TEXT_COLOR_DISABLED)
          }
          .width('100%')
          .height(64)
          .padding({ left: 16, right: 16 })
          .backgroundColor(Color.White)
          .borderRadius(16)
          .shadow({
            radius: 8,
            color: 'rgba(0, 0, 0, 0.04)',
            offsetY: 2
          })
          .onClick(() => {
            this.handleLogout();
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })
        
        // 版本信息
        Column() {
          Text('小说阅读平台')
            .fontSize(13)
            .fontColor(Constant.TEXT_COLOR_DISABLED)
          Text('Version 1.0.0')
            .fontSize(11)
            .fontColor('#CCCCCC')
            .margin({ top: 4 })
        }
        .margin({ top: 30, bottom: 30 })
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Constant.BACKGROUND_COLOR)
      
      // 头像更改弹窗
      if (this.showAvatarDialog) {
        Column() {
          // 遮罩层
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .onClick(() => {
              this.showAvatarDialog = false;
              this.avatarUrlInput = '';
              this.showUrlInput = false;
            })
        }
        .width('100%')
        .height('100%')
        
        // 弹窗内容
        Column({ space: 16 }) {
          Text('更换头像')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constant.TEXT_COLOR)
          
          // 来源切换
          Row({ space: 16 }) {
            Text('本地图片')
              .fontSize(14)
              .fontColor(!this.showUrlInput ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(!this.showUrlInput ? '#FFF0F0' : '#F5F5F5')
              .borderRadius(16)
              .onClick(() => {
                this.showUrlInput = false;
              })
            
            Text('网络图片')
              .fontSize(14)
              .fontColor(this.showUrlInput ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(this.showUrlInput ? '#FFF0F0' : '#F5F5F5')
              .borderRadius(16)
              .onClick(() => {
                this.showUrlInput = true;
              })
          }
          
          if (this.showUrlInput) {
            // 网络图片URL输入
            Column({ space: 12 }) {
              TextInput({ placeholder: '请输入图片URL', text: this.avatarUrlInput })
                .width('100%')
                .height(44)
                .fontSize(14)
                .backgroundColor('#F7F7F7')
                .borderRadius(8)
                .padding({ left: 12, right: 12 })
                .onChange((value: string) => {
                  this.avatarUrlInput = value;
                })
              
              Button('确认使用')
                .width('100%')
                .height(44)
                .fontSize(15)
                .fontColor(Color.White)
                .backgroundColor(Constant.PRIMARY_COLOR)
                .borderRadius(22)
                .onClick(() => {
                  this.useNetworkAvatar();
                })
            }
            .width('100%')
          } else {
            // 本地图片选择
            Button('从相册选择')
              .width('100%')
              .height(44)
              .fontSize(15)
              .fontColor(Color.White)
              .backgroundColor(Constant.PRIMARY_COLOR)
              .borderRadius(22)
              .onClick(() => {
                this.showAvatarDialog = false;
                this.selectLocalAvatar();
              })
          }
          
          // 取消按钮
          Text('取消')
            .fontSize(15)
            .fontColor(Constant.TEXT_COLOR_SECONDARY)
            .margin({ top: 8 })
            .onClick(() => {
              this.showAvatarDialog = false;
              this.avatarUrlInput = '';
              this.showUrlInput = false;
            })
        }
        .width('80%')
        .padding(24)
        .backgroundColor(Color.White)
        .borderRadius(20)
        .shadow({
          radius: 20,
          color: 'rgba(0, 0, 0, 0.15)',
          offsetY: 10
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
