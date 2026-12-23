package com.knowhub.dao;

import com.knowhub.entity.Document;
import java.util.List;

public interface DocumentDAO {
    List<Document> findAll();
    Document findById(Integer id);
    boolean insert(Document doc);
    boolean delete(Integer id);
    boolean update(Document doc);
    /** 按关键词在标题/正文中模糊匹配，最多返回 limit 条（ES 不可用时的兜底）。 */
    List<Document> findByKeyword(String keyword, int limit);
}
