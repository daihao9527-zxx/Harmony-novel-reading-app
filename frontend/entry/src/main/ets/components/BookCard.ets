import { Book } from '../models/Book';
import { Constant } from '../utils/Constant';

/**
 * 图书卡片组件
 */
@Component
export struct BookCard {
  @Prop book: Book = new Book();
  onClickCallback?: (book: Book) => void;
  
  /**
   * 获取图片资源
   */
  getImageResource(): string | Resource {
    if (!this.book.coverUrl) {
      return 'https://via.placeholder.com/400x600';
    }
    
    // 如果是本地资源路径（base/media/xxx.png），转换为资源引用
    if (this.book.coverUrl.startsWith('base/media/')) {
      const resourceName = this.book.coverUrl.replace('base/media/', '').replace('.png', '').replace('.jpg', '');
      return $r(`app.media.${resourceName}`);
    }
    
    // 否则直接返回URL
    return this.book.coverUrl;
  }
  
  build() {
    Column() {
      // 封面图
      Image(this.getImageResource())
        .width('100%')
        .aspectRatio(2 / 3)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)
        .alt($r('app.media.img'))
      
      // 标题
      Text(this.book.title)
        .fontSize(14)
        .fontColor(Constant.TEXT_COLOR)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 8 })
      
      // 作者
      Text(this.book.author)
        .fontSize(12)
        .fontColor(Constant.TEXT_COLOR_SECONDARY)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 4 })
      
      // 浏览量
      Row() {
        Text(`${this.book.views}阅读`)
          .fontSize(11)
          .fontColor(Constant.TEXT_COLOR_DISABLED)
        
        Text(this.book.status)
          .fontSize(11)
          .fontColor(this.book.status === '完结' ? Constant.SUCCESS_COLOR : Constant.PRIMARY_COLOR)
          .margin({ left: 8 })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 4 })
    }
    .width('100%')
    .padding(8)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .onClick(() => {
      if (this.onClickCallback) {
        this.onClickCallback(this.book);
      }
    })
  }
}
