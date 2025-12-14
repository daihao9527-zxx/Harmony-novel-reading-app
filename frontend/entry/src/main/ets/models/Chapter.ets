/**
 * 章节数据模型
 */
export class Chapter {
  chapterId: number = 0;
  bookId: number = 0;
  chapterNumber: number = 0;
  chapterTitle: string = '';
  content: string = '';
  wordCount: number = 0;
  status: string = '正常';  // 正常、审核中、已打回
  rejectReason: string = '';  // 打回原因
  createTime: string = '';
  updateTime: string = '';
  
  constructor(data?: ESObject) {
    if (data) {
      const obj = data as Record<string, Object>;
      this.chapterId = (obj.chapterId as number) || (obj.chapter_id as number) || 0;
      this.bookId = (obj.bookId as number) || (obj.book_id as number) || 0;
      this.chapterNumber = (obj.chapterNumber as number) || (obj.chapter_number as number) || 0;
      this.chapterTitle = (obj.chapterTitle as string) || (obj.chapter_title as string) || '';
      this.content = obj.content as string || '';
      this.wordCount = (obj.wordCount as number) || (obj.word_count as number) || 0;
      this.status = obj.status as string || '正常';
      this.rejectReason = (obj.rejectReason as string) || (obj.reject_reason as string) || '';
      this.createTime = (obj.createTime as string) || (obj.create_time as string) || '';
      this.updateTime = (obj.updateTime as string) || (obj.update_time as string) || '';
    }
  }
}
