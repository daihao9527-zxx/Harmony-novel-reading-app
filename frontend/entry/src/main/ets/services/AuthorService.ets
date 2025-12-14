import { HttpService } from './HttpService';
import { Book } from '../models/Book';
import { Chapter } from '../models/Chapter';
import { ApiResponse } from '../models/ApiResponse';

/**
 * 被打回章节信息
 */
export interface RejectedChapter {
  chapterId: number;
  chapterNumber: number;
  chapterTitle: string;
  rejectReason: string;
  rejectTime: string;
}

/**
 * 打回记录数据模型
 */
export interface RejectionRecord {
  itemId: number;
  itemType: string; // 'book' | 'chapter'
  itemTitle: string;
  reason: string;
  rejectTime: string;
}

/**
 * 作者相关API服务
 */
export class AuthorService {
  /**
   * 获取作者的图书列表
   */
  static async getAuthorBooks(): Promise<ApiResponse<Book[]>> {
    return await HttpService.get('/author/books');
  }
  
  /**
   * 获取审核中的图书
   */
  static async getReviewingBooks(): Promise<ApiResponse<Book[]>> {
    return await HttpService.get('/author/books/reviewing');
  }
  
  /**
   * 获取已上架的图书
   */
  static async getPublishedBooks(): Promise<ApiResponse<Book[]>> {
    return await HttpService.get('/author/books/published');
  }
  
  /**
   * 获取打回记录列表
   */
  static async getRejectionRecords(): Promise<ApiResponse<RejectionRecord[]>> {
    return await HttpService.get('/author/rejection-records');
  }
  
  /**
   * 获取图书的被打回章节列表
   */
  static async getRejectedChapters(bookId: number): Promise<ApiResponse<RejectedChapter[]>> {
    return await HttpService.get(`/author/book/${bookId}/rejected-chapters`);
  }
  
  /**
   * 获取章节内容（用于编辑）
   */
  static async getChapterContent(chapterId: number): Promise<ApiResponse<Chapter>> {
    return await HttpService.get(`/author/chapter/${chapterId}`);
  }
  
  /**
   * 更新章节内容
   */
  static async updateChapter(chapterId: number, title: string, content: string): Promise<ApiResponse<void>> {
    const params: Record<string, Object> = {
      'title': title,
      'content': content
    };
    return await HttpService.put(`/author/chapter/${chapterId}`, params);
  }
  
  /**
   * 更新图书信息
   */
  static async updateBook(
    bookId: number,
    title: string,
    description: string,
    categoryId: number,
    coverUrl?: string
  ): Promise<ApiResponse<void>> {
    const params: Record<string, Object> = {
      'title': title,
      'description': description,
      'categoryId': categoryId
    };
    if (coverUrl) {
      params['coverUrl'] = coverUrl;
    }
    return await HttpService.put(`/author/book/${bookId}`, params);
  }
  
  /**
   * 删除章节
   */
  static async deleteChapter(chapterId: number): Promise<ApiResponse<void>> {
    return await HttpService.delete(`/author/chapter/${chapterId}`);
  }
  
  /**
   * 删除图书
   */
  static async deleteBook(bookId: number): Promise<ApiResponse<void>> {
    return await HttpService.delete(`/author/book/${bookId}`);
  }
  
  /**
   * 创建新图书
   */
  static async createBook(
    title: string,
    description: string,
    categoryId: number,
    coverUrl?: string
  ): Promise<ApiResponse<number>> {
    const params: Record<string, Object> = {
      'title': title,
      'description': description,
      'categoryId': categoryId
    };
    if (coverUrl) {
      params['coverUrl'] = coverUrl;
    }
    return await HttpService.post('/author/book', params);
  }
  
  /**
   * 添加新章节
   */
  static async addChapter(
    bookId: number,
    chapterNumber: number,
    title: string,
    content: string
  ): Promise<ApiResponse<void>> {
    const params: Record<string, Object> = {
      'bookId': bookId,
      'chapterNumber': chapterNumber,
      'title': title,
      'content': content
    };
    return await HttpService.post('/author/chapter', params);
  }
  
  /**
   * 申请成为作者
   */
  static async applyAuthor(): Promise<ApiResponse<void>> {
    return await HttpService.post('/user/apply-author');
  }
}
