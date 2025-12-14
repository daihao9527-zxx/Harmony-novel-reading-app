/**
 * 图书数据模型
 */
export class Book {
  bookId: number = 0;
  title: string = '';
  author: string = '';
  coverUrl: string = '';
  categoryId: number = 0;
  categoryName: string = '';
  description: string = '';
  status: string = '';
  rejectReason: string = '';  // 驳回原因
  totalChapters: number = 0;
  views: number = 0;
  rating: number = 0;  // 评分（0.0-9.9）
  lastReadChapter: number = 0;  // 最后阅读章节号，0表示未读
  createTime: string = '';
  updateTime: string = '';
  
  constructor(data?: ESObject) {
    if (data) {
      const obj = data as Record<string, Object>;
      this.bookId = (obj.bookId as number) || (obj.book_id as number) || 0;
      this.title = obj.title as string || '';
      this.author = obj.author as string || '';
      this.coverUrl = (obj.coverUrl as string) || (obj.cover_url as string) || '';
      this.categoryId = (obj.categoryId as number) || (obj.category_id as number) || 0;
      this.categoryName = (obj.categoryName as string) || (obj.category_name as string) || '';
      this.description = obj.description as string || '';
      this.status = obj.status as string || '';
      this.rejectReason = (obj.rejectReason as string) || (obj.reject_reason as string) || '';
      this.totalChapters = (obj.totalChapters as number) || (obj.total_chapters as number) || 0;
      this.views = obj.views as number || 0;
      this.rating = (obj.rating as number) || 0;
      this.lastReadChapter = (obj.lastReadChapter as number) || (obj.last_read_chapter as number) || 0;
      this.createTime = (obj.createTime as string) || (obj.create_time as string) || '';
      this.updateTime = (obj.updateTime as string) || (obj.update_time as string) || '';
    }
  }
  
  /**
   * 获取阅读进度显示文本
   */
  getReadProgressText(): string {
    if (this.lastReadChapter === 0) {
      return '未读过';
    } else if (this.lastReadChapter >= this.totalChapters) {
      return '已读完';
    } else {
      return `${this.lastReadChapter}/${this.totalChapters}章`;
    }
  }
  
  /**
   * 是否已读完
   */
  isFinishedReading(): boolean {
    return this.lastReadChapter > 0 && this.lastReadChapter >= this.totalChapters;
  }
}
