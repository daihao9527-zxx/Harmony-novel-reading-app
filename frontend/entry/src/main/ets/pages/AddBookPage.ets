import router from '@ohos.router';
import picker from '@ohos.file.picker';
import { Constant } from '../utils/Constant';
import { ToastUtil } from '../utils/ToastUtil';
import { AuthorService } from '../services/AuthorService';

/**
 * 添加新书页面 - 简化版
 * 参考起点中文网、番茄小说：先创建书籍基本信息，审核通过后再添加章节
 */
@Entry
@Component
struct AddBookPage {
  @State bookTitle: string = '';
  @State bookDescription: string = '';
  @State selectedCategory: string = '玄幻';
  @State coverImageUri: string = '';
  @State coverUrlInput: string = '';  // 网络图片URL输入
  @State showUrlInput: boolean = false;  // 是否显示URL输入框
  @State isSubmitting: boolean = false;
  @State btnScale: number = 1.0;
  
  private categories: string[] = ['玄幻', '奇幻', '武侠', '仙侠', '都市', '历史', '科幻', '游戏', '悬疑', '轻小说'];
  
  /**
   * 选择封面图片
   */
  async selectCoverImage() {
    try {
      const photoPicker = new picker.PhotoViewPicker();
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });
      
      if (result.photoUris && result.photoUris.length > 0) {
        this.coverImageUri = result.photoUris[0];
        ToastUtil.success('封面选择成功');
      }
    } catch (error) {
      console.error('Select cover image failed:', error);
      ToastUtil.error('选择图片失败');
    }
  }
  
  /**
   * 提交新书
   */
  async submitBook() {
    // 表单验证
    if (!this.bookTitle.trim()) {
      ToastUtil.warning('请输入书名');
      return;
    }
    
    if (this.bookTitle.length < 2 || this.bookTitle.length > 30) {
      ToastUtil.warning('书名长度应为2-30个字符');
      return;
    }
    
    if (!this.bookDescription.trim()) {
      ToastUtil.warning('请输入书籍简介');
      return;
    }
    
    if (this.bookDescription.length < 20) {
      ToastUtil.warning('简介至少20个字');
      return;
    }
    
    this.isSubmitting = true;
    
    try {
      // 获取分类ID
      const categoryId = this.categories.indexOf(this.selectedCategory) + 1;
      
      // 创建图书
      const response = await AuthorService.createBook(
        this.bookTitle.trim(),
        this.bookDescription.trim(),
        categoryId,
        this.coverImageUri || undefined
      );
      
      if (response.isSuccess()) {
        
        ToastUtil.success('图书创建成功，等待审核');
        router.back();
      } else {
        ToastUtil.error(response.message || '创建失败');
      }
    } catch (error) {
      console.error('Submit book failed:', error);
      ToastUtil.error('创建失败，请重试');
    } finally {
      this.isSubmitting = false;
    }
  }
  
  build() {
    Stack() {
      // 渐变头部背景
      Column()
        .width('100%')
        .height(180)
        .linearGradient({
          angle: 135,
          colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
        })
      
      // 装饰圆形
      Column()
        .width(100)
        .height(100)
        .borderRadius(50)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: '80%', y: 20 })
      
      Column() {
        // 标题栏
        Row() {
          Text('←')
            .fontSize(22)
            .fontColor(Color.Black)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(18)
            .backgroundColor('rgba(255, 255, 255, 0.2)')
            .onClick(() => {
              router.back();
            })
          
          Text('创建新书')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)
            .margin({ left: 12 })
          
          Blank()
        }
        .width('100%')
        .height(60)
        .padding({ left: 16, right: 16 })
        
        // 表单内容
        Scroll() {
          Column({ space: 16 }) {
            // 封面上传区域
            Column() {
              Text('📚 图书封面')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              if (this.coverImageUri) {
                // 已选择封面
                Stack({ alignContent: Alignment.TopEnd }) {
                  Image(this.coverImageUri)
                    .width(120)
                    .height(160)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(12)
                    .shadow({
                      radius: 12,
                      color: 'rgba(0, 0, 0, 0.15)',
                      offsetY: 6
                    })
                  
                  // 重新选择按钮
                  Text('✕')
                    .fontSize(14)
                    .fontColor(Color.White)
                    .width(24)
                    .height(24)
                    .textAlign(TextAlign.Center)
                    .borderRadius(12)
                    .backgroundColor('rgba(0, 0, 0, 0.5)')
                    .margin({ top: -8, right: -8 })
                    .onClick(() => {
                      this.coverImageUri = '';
                      this.coverUrlInput = '';
                    })
                }
              } else {
                // 上传占位
                Column() {
                  Text('🖼️')
                    .fontSize(40)
                  Text('点击上传封面')
                    .fontSize(14)
                    .fontColor(Constant.TEXT_COLOR_SECONDARY)
                    .margin({ top: 8 })
                  Text('建议尺寸 400×600')
                    .fontSize(12)
                    .fontColor(Constant.TEXT_COLOR_DISABLED)
                    .margin({ top: 4 })
                }
                .width(120)
                .height(160)
                .borderRadius(12)
                .backgroundColor('#F5F5F5')
                .border({ width: 2, color: '#E0E0E0', style: BorderStyle.Dashed })
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.selectCoverImage();
                })
              }
              
              // 封面来源切换
              Row({ space: 16 }) {
                Text('本地图片')
                  .fontSize(13)
                  .fontColor(!this.showUrlInput ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor(!this.showUrlInput ? '#FFF0F0' : '#F5F5F5')
                  .borderRadius(12)
                  .onClick(() => {
                    this.showUrlInput = false;
                  })
                
                Text('网络图片')
                  .fontSize(13)
                  .fontColor(this.showUrlInput ? Constant.PRIMARY_COLOR : Constant.TEXT_COLOR_SECONDARY)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor(this.showUrlInput ? '#FFF0F0' : '#F5F5F5')
                  .borderRadius(12)
                  .onClick(() => {
                    this.showUrlInput = true;
                  })
              }
              .margin({ top: 16 })
              
              // 网络图片URL输入框
              if (this.showUrlInput) {
                Column({ space: 8 }) {
                  TextInput({ placeholder: '请输入图片URL（http://或https://）', text: this.coverUrlInput })
                    .width('100%')
                    .height(44)
                    .fontSize(14)
                    .backgroundColor('#F7F7F7')
                    .borderRadius(8)
                    .padding({ left: 12, right: 12 })
                    .onChange((value: string) => {
                      this.coverUrlInput = value;
                    })
                  
                  Button('确认使用')
                    .width(100)
                    .height(36)
                    .fontSize(14)
                    .fontColor(Color.White)
                    .backgroundColor(Constant.PRIMARY_COLOR)
                    .borderRadius(18)
                    .onClick(() => {
                      if (this.coverUrlInput.trim().startsWith('http://') || 
                          this.coverUrlInput.trim().startsWith('https://')) {
                        this.coverImageUri = this.coverUrlInput.trim();
                        ToastUtil.success('封面设置成功');
                      } else {
                        ToastUtil.warning('请输入有效的图片URL');
                      }
                    })
                }
                .width('100%')
                .margin({ top: 12 })
                .alignItems(HorizontalAlign.End)
              }
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Center)
            
            // 书名输入
            Column() {
              Text('📖 书名')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              Row() {
                TextInput({ placeholder: '请输入书名（2-30字）', text: this.bookTitle })
                  .layoutWeight(1)
                  .height(50)
                  .fontSize(15)
                  .backgroundColor(Color.Transparent)
                  .onChange((value: string) => {
                    this.bookTitle = value;
                  })
              }
              .width('100%')
              .height(54)
              .backgroundColor('#F7F7F7')
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Start)
            
            // 分类选择
            Column() {
              Text('📁 分类')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              // 分类网格
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.categories, (category: string) => {
                  Text(category)
                    .fontSize(14)
                    .fontColor(this.selectedCategory === category ? Color.White : Constant.TEXT_COLOR)
                    .backgroundColor(this.selectedCategory === category ? Constant.PRIMARY_COLOR : '#F5F5F5')
                    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                    .borderRadius(16)
                    .margin({ right: 10, bottom: 10 })
                    .onClick(() => {
                      this.selectedCategory = category;
                    })
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Start)
            
            // 简介输入
            Column() {
              Text('📝 简介')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(Constant.TEXT_COLOR)
                .width('100%')
                .margin({ bottom: 12 })
              
              TextArea({ placeholder: '请输入书籍简介（20-500字）', text: this.bookDescription })
                .width('100%')
                .height(120)
                .fontSize(15)
                .backgroundColor('#F7F7F7')
                .borderRadius(12)
                .padding(12)
                .onChange((value: string) => {
                  this.bookDescription = value;
                })
              
              Text(`${this.bookDescription.length}/500`)
                .fontSize(12)
                .fontColor(Constant.TEXT_COLOR_DISABLED)
                .width('100%')
                .textAlign(TextAlign.End)
                .margin({ top: 8 })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .borderRadius(16)
            .shadow({
              radius: 8,
              color: 'rgba(0, 0, 0, 0.04)',
              offsetY: 2
            })
            .alignItems(HorizontalAlign.Start)
            
            // 提示信息
            Column() {
              Row() {
                Text('💡')
                  .fontSize(16)
                Text('创建流程说明')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Constant.TEXT_COLOR)
                  .margin({ left: 8 })
              }
              .width('100%')
              .margin({ bottom: 12 })
              
              Text('1. 填写书籍基本信息后提交审核')
                .fontSize(14)
                .fontColor(Constant.TEXT_COLOR_SECONDARY)
                .margin({ bottom: 6 })
              Text('2. 审核通过后，书籍状态变为"连载中"')
                .fontSize(14)
                .fontColor(Constant.TEXT_COLOR_SECONDARY)
                .margin({ bottom: 6 })
              Text('3. 在"创作中心"中管理章节，添加新章节')
                .fontSize(14)
                .fontColor(Constant.TEXT_COLOR_SECONDARY)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFF8E1')
            .borderRadius(16)
            .alignItems(HorizontalAlign.Start)
            
            // 提交按钮
            Button(this.isSubmitting ? '提交中...' : '提交审核')
              .width('100%')
              .height(54)
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .linearGradient({
                angle: 90,
                colors: [[Constant.GRADIENT_START, 0], [Constant.GRADIENT_END, 1]]
              })
              .borderRadius(27)
              .shadow({
                radius: 12,
                color: Constant.SHADOW_COLOR,
                offsetY: 6
              })
              .scale({ x: this.btnScale, y: this.btnScale })
              .enabled(!this.isSubmitting)
              .margin({ top: 8, bottom: 30 })
              .onClick(() => {
                this.submitBook();
              })
              .onTouch((event: TouchEvent) => {
                if (event.type === TouchType.Down) {
                  animateTo({ duration: 100 }, (): void => { this.btnScale = 0.95; });
                } else {
                  animateTo({ duration: 150 }, (): void => { this.btnScale = 1.0; });
                }
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(Constant.BACKGROUND_COLOR)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constant.BACKGROUND_COLOR)
  }
}
