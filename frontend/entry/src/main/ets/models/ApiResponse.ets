/**
 * API统一响应格式
 */
export class ApiResponse<T> {
  code: number = 200;
  message: string = '';
  data: T | null = null;
  timestamp: number = 0;
  
  constructor(data?: ESObject) {
    if (data) {
      const obj = data as Record<string, Object>;
      this.code = obj.code as number || 200;
      this.message = obj.message as string || '';
      this.data = obj.data as T || null;
      this.timestamp = obj.timestamp as number || 0;
    }
  }
  
  /**
   * 判断请求是否成功
   */
  isSuccess(): boolean {
    return this.code === 200;
  }
}

/**
 * 分页数据响应
 */
export class PageData<T> {
  list: T[] = [];
  total: number = 0;
  page: number = 1;
  size: number = 20;
  hasMore: boolean = false;
  
  constructor(data?: ESObject) {
    if (data) {
      const obj = data as Record<string, Object>;
      this.list = obj.list as T[] || [];
      this.total = obj.total as number || 0;
      this.page = obj.page as number || 1;
      this.size = obj.size as number || 20;
      this.hasMore = obj.hasMore as boolean || false;
    }
  }
}
