import { HttpService } from './HttpService';
import { ApiResponse } from '../models/ApiResponse';

/**
 * 作者申请数据模型
 */
export interface AuthorApplicationData {
  applicationId: number;
  userId: number;
  username: string;
  email: string;
  applyReason: string;
  applyTime: string;
  status: string;
}

/**
 * 管理员相关API服务
 */
export class AdminService {
  /**
   * 获取作者申请列表
   */
  static async getAuthorApplications(): Promise<ApiResponse<AuthorApplicationData[]>> {
    return await HttpService.get('/admin/author-applications');
  }
  
  /**
   * 批准作者申请
   */
  static async approveAuthorApplication(applicationId: number): Promise<ApiResponse<void>> {
    return await HttpService.post(`/admin/author-applications/${applicationId}/approve`);
  }
  
  /**
   * 拒绝作者申请
   */
  static async rejectAuthorApplication(applicationId: number): Promise<ApiResponse<void>> {
    return await HttpService.post(`/admin/author-applications/${applicationId}/reject`);
  }
  
  /**
   * 删除图书
   */
  static async deleteBook(bookId: number): Promise<ApiResponse<void>> {
    return await HttpService.delete(`/admin/book/${bookId}`);
  }
  
  /**
   * 打回图书
   */
  static async rejectBook(bookId: number, reason: string): Promise<ApiResponse<void>> {
    const params: Record<string, Object> = {
      'reason': reason
    };
    return await HttpService.post(`/admin/book/${bookId}/reject`, params);
  }
  
  /**
   * 通过图书审核
   */
  static async approveBook(bookId: number): Promise<ApiResponse<void>> {
    return await HttpService.post(`/admin/book/${bookId}/approve`);
  }
  
  /**
   * 打回章节（违规下架）
   */
  static async rejectChapter(chapterId: number, reason: string): Promise<ApiResponse<void>> {
    const params: Record<string, Object> = {
      'reason': reason
    };
    return await HttpService.post(`/admin/chapter/${chapterId}/reject`, params);
  }

  /**
   * 通过章节审核（恢复被打回的章节）
   */
  static async approveChapter(chapterId: number): Promise<ApiResponse<void>> {
    return await HttpService.post(`/admin/chapter/${chapterId}/approve`);
  }
}
