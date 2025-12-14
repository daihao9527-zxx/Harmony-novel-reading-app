/**
 * 分类数据模型
 */
export class Category {
  categoryId: number = 0;
  categoryName: string = '';
  iconUrl: string = '';
  sortOrder: number = 0;
  bookCount: number = 0;
  createTime: string = '';
  
  constructor(data?: ESObject) {
    if (data) {
      const obj = data as Record<string, Object>;
      this.categoryId = (obj.categoryId as number) || (obj.category_id as number) || 0;
      this.categoryName = (obj.categoryName as string) || (obj.category_name as string) || '';
      this.iconUrl = (obj.iconUrl as string) || (obj.icon_url as string) || '';
      this.sortOrder = (obj.sortOrder as number) || (obj.sort_order as number) || 0;
      this.bookCount = (obj.bookCount as number) || (obj.book_count as number) || 0;
      this.createTime = (obj.createTime as string) || (obj.create_time as string) || '';
    }
  }
}
