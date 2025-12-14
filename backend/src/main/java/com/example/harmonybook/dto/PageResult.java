package com.example.harmonybook.dto;

import lombok.Data;
import java.util.List;

/**
 * 分页返回结果
 */
@Data
public class PageResult<T> {
    private List<T> list;
    private Long total;
    private Integer page;
    private Integer size;
    private Boolean hasMore;
    
    public PageResult(List<T> list, Long total, Integer page, Integer size) {
        this.list = list;
        this.total = total;
        this.page = page;
        this.size = size;
        this.hasMore = (long) page * size < total;
    }
}
