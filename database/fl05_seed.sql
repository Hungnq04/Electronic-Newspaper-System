-- =====================================================================
-- FL-05 – Thêm 2 bài đang CHỜ TRƯỞNG PHÒNG DUYỆT (DEPARTMENT_REVIEW), đã nộp nhiều lần:
--   Bài 1 (Topic 10 "Ngày hội việc làm sinh viên 2026"): 2 phiên bản (v1.0 bị trả về -> v1.1 đang chờ duyệt)
--   Bài 2 (Topic 1  "AI trong giáo dục phổ thông")     : 3 phiên bản (v1.0, v1.1 bị trả về -> v1.2 đang chờ duyệt)
--   Lead: Vũ Thanh Mai (7) – Trưởng phòng: Trần Văn Hùng (3)
-- Mỗi lần bị trả về đều có nhận xét chung + góp ý chung (không gắn vị trí).
-- Phiên bản mới nhất CHƯA có lượt duyệt: lượt duyệt tự tạo khi Trưởng phòng mở bài.
-- Mỗi bài có 1 ảnh (có chú thích) + 1 ghi chú phỏng vấn để qua kiểm tra FR-07 (rule R19).
-- Chỉ INSERT khi bài cùng tít chưa tồn tại, nên chạy lại nhiều lần không bị trùng.
-- Chạy SAU cms_core_sqlserver_v2.sql (SSMS: mở file rồi F5), hoặc:
--   sqlcmd -S localhost,1433 -E -C -f 65001 -i database/fl05_seed.sql
--
-- Đăng nhập để thử: hung.tran@cmscore.example (Trưởng phòng), mai.vu@cmscore.example (Lead)
-- =====================================================================
USE cms_core;
GO
SET XACT_ABORT ON;        -- lỗi giữa chừng thì hủy toàn bộ transaction
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON; -- bắt buộc khi INSERT vào bảng có filtered index

DECLARE @lead_id INT = 7;        -- Vũ Thanh Mai
DECLARE @dept_head_id INT = 3;   -- Trần Văn Hùng
DECLARE @now DATETIMEOFFSET(0) = SWITCHOFFSET(SYSDATETIMEOFFSET(), '+07:00');
DECLARE @topic_id INT, @article_id INT, @v1 INT, @v2 INT, @review_id INT, @image_id INT, @note_id INT;
DECLARE @title NVARCHAR(255), @subtitle NVARCHAR(255), @sapo NVARCHAR(MAX), @content NVARCHAR(MAX);

BEGIN TRANSACTION;

-- =====================================================================
-- BÀI 1: 2 phiên bản
-- =====================================================================
SET @topic_id = 10;
SET @title    = N'Ngày hội việc làm 2026: Sinh viên cần chuẩn bị gì trước khi gặp nhà tuyển dụng?';
SET @subtitle = N'Hơn 60 doanh nghiệp tham gia, nhiều vị trí phỏng vấn ngay tại chỗ';
SET @sapo     = N'Theo ban tổ chức, ngày hội năm nay có hơn 60 doanh nghiệp tham gia. Nhà tuyển dụng cho biết hồ sơ rõ ràng và sự chuẩn bị kỹ là điều giúp sinh viên tạo thiện cảm ngay từ những phút đầu.';
SET @content  =
      N'<p>Sáng sớm, hàng dài sinh viên đã xếp hàng trước cổng hội trường để nhận bản đồ gian hàng. Theo ban tổ chức, ngày hội năm nay có hơn 60 doanh nghiệp tham gia, tập trung ở ba nhóm ngành công nghệ, tài chính và giáo dục.</p>'
    + N'<h2>Hồ sơ ngắn gọn, đúng vị trí</h2>'
    + N'<p>Một chuyên viên tuyển dụng cho biết mỗi hồ sơ thường chỉ được xem trong khoảng một phút ở vòng đầu. Vì vậy, sinh viên nên trình bày trong một trang và nêu rõ vị trí muốn ứng tuyển.</p>'
    + N'<p>Nguyễn Minh Anh, sinh viên năm cuối, kể rằng bạn đã in ba bản hồ sơ khác nhau cho ba vị trí. “Nhờ vậy em trả lời được ngay câu hỏi vì sao chọn công ty”, Minh Anh nói.</p>'
    + N'<h2>Đừng bỏ qua phỏng vấn thử</h2>'
    + N'<p>Khu vực phỏng vấn thử mở cửa suốt hai ngày. Sau mỗi lượt, sinh viên nhận được phiếu nhận xét để biết mình cần cải thiện điều gì.</p>';

IF NOT EXISTS (SELECT 1 FROM dbo.article WHERE title = @title)
BEGIN
    -- 1) Bài: bảng article giữ bản đang soạn (trùng nội dung phiên bản mới nhất vì vừa nộp xong)
    INSERT INTO dbo.article (topic_id, lead_id, title, subtitle, sapo, content, category, status, created_at, updated_at, submitted_at)
    VALUES (@topic_id, @lead_id, @title, @subtitle, @sapo, @content, N'Giáo dục', 'DEPARTMENT_REVIEW',
            DATEADD(DAY, -6, @now), DATEADD(HOUR, -3, @now), DATEADD(HOUR, -3, @now));
    SET @article_id = SCOPE_IDENTITY();

    -- 2) Tư liệu: thêm vào Topic rồi đính vào bài
    INSERT INTO dbo.source (added_by, title, source_type, file_url, description, uploaded_at)
    VALUES (@lead_id, N'Ảnh sinh viên tại ngày hội việc làm', 'IMAGE', N'https://res.cloudinary.com/demo/image/upload/sample.jpg', N'Ảnh minh họa', DATEADD(DAY, -6, @now));
    SET @image_id = SCOPE_IDENTITY();
    INSERT INTO dbo.source (added_by, title, source_type, file_url, description, uploaded_at)
    VALUES (@lead_id, N'Ghi chú phỏng vấn chuyên viên tuyển dụng', 'INTERVIEW', NULL, N'Phỏng vấn tại gian hàng', DATEADD(DAY, -6, @now));
    SET @note_id = SCOPE_IDENTITY();
    INSERT INTO dbo.topic_source (topic_id, source_id, attached_at)
    VALUES (@topic_id, @image_id, DATEADD(DAY, -6, @now)), (@topic_id, @note_id, DATEADD(DAY, -6, @now));
    INSERT INTO dbo.article_source (article_id, source_id, attached_at, caption, is_featured, display_order)
    VALUES (@article_id, @image_id, DATEADD(DAY, -6, @now), N'Sinh viên tìm hiểu thông tin tại ngày hội việc làm (ảnh minh họa).', 1, 1),
           (@article_id, @note_id,  DATEADD(DAY, -6, @now), NULL, 0, 2);

    -- 3) v1.0: nộp lần đầu
    INSERT INTO dbo.article_version (article_id, created_by, version_number, title, subtitle, sapo, content, change_summary, created_at)
    VALUES (@article_id, @lead_id, 1, N'Sinh viên đổ xô đến ngày hội việc làm', NULL,
            N'Ngày hội việc làm thu hút rất đông sinh viên.',
            N'<p>Sáng sớm, hàng dài sinh viên đã xếp hàng trước cổng hội trường. Ngày hội năm nay có rất nhiều doanh nghiệp tham gia.</p>'
          + N'<p>Một chuyên viên tuyển dụng cho biết mỗi hồ sơ thường chỉ được xem trong khoảng một phút ở vòng đầu.</p>'
          + N'<p>Nhiều sinh viên tỏ ra lúng túng khi gặp nhà tuyển dụng.</p>',
            N'Nộp lần đầu', DATEADD(DAY, -4, @now));
    SET @v1 = SCOPE_IDENTITY();

    -- 4) Trưởng phòng trả v1.0 về, kèm 2 góp ý chung
    INSERT INTO dbo.article_review (version_id, reviewer_id, review_stage, review_kind, decision, feedback, reviewed_at)
    VALUES (@v1, @dept_head_id, 'DEPARTMENT', 'REVIEW', 'REQUEST_REVISION',
            N'Bài còn chung chung, cần có số liệu cụ thể và ý kiến của sinh viên.', DATEADD(DAY, -3, @now));
    SET @review_id = SCOPE_IDENTITY();
    INSERT INTO dbo.comment (review_id, created_by, content, status, created_at)
    VALUES (@review_id, @dept_head_id, N'“Rất nhiều doanh nghiệp” là bao nhiêu? Hãy ghi số liệu của ban tổ chức.', 'OPEN', DATEADD(MINUTE, -20, DATEADD(DAY, -3, @now))),
           (@review_id, @dept_head_id, N'Tít chưa nói được bài có ích gì cho sinh viên, nên viết lại.', 'OPEN', DATEADD(MINUTE, -10, DATEADD(DAY, -3, @now)));

    -- 5) v1.1: nộp lại, đang chờ duyệt (chưa có lượt duyệt)
    INSERT INTO dbo.article_version (article_id, created_by, version_number, title, subtitle, sapo, content, change_summary, created_at)
    VALUES (@article_id, @lead_id, 2, @title, @subtitle, @sapo, @content,
            N'Viết lại tít và sapo, thêm số liệu của ban tổ chức và ý kiến của sinh viên.', DATEADD(HOUR, -3, @now));
END;

-- =====================================================================
-- BÀI 2: 3 phiên bản
-- =====================================================================
SET @topic_id = 1;
SET @title    = N'Dạy học sinh kiểm chứng câu trả lời của AI: Bắt đầu từ đâu?';
SET @subtitle = N'Nhiều giáo viên biến lỗi sai của AI thành bài tập trên lớp';
SET @sapo     = N'Thay vì cấm, một số giáo viên cho học sinh tìm lỗi trong câu trả lời của AI. Cách làm này giúp các em hiểu rằng mọi thông tin đều cần được kiểm tra lại bằng nguồn đáng tin cậy.';
SET @content  =
      N'<p>Trong tiết Ngữ văn, cô giáo chiếu lên bảng một đoạn văn do AI viết và yêu cầu cả lớp tìm ba chi tiết sai. Chỉ sau mười phút, các nhóm đã chỉ ra năm lỗi về tên tác phẩm và năm xuất bản.</p>'
    + N'<h2>Ba bước kiểm chứng</h2>'
    + N'<p>Học sinh được hướng dẫn ba bước: tìm nguồn gốc thông tin, so sánh với sách giáo khoa và hỏi lại giáo viên khi chưa chắc chắn.</p>'
    + N'<p>Một học sinh lớp 10 cho biết trước đây em thường chép nguyên câu trả lời. “Bây giờ em luôn mở sách ra so lại”, em nói.</p>'
    + N'<h2>Giáo viên cũng cần được hỗ trợ</h2>'
    + N'<p>Theo một tổ trưởng chuyên môn, khó khăn lớn nhất là thời gian soạn bài. Nhà trường đang xây dựng kho ví dụ dùng chung để các giáo viên cùng sử dụng.</p>'
    + N'<p>Phụ huynh được mời dự một buổi trao đổi để biết cách nhắc con kiểm tra thông tin khi học ở nhà.</p>';

IF NOT EXISTS (SELECT 1 FROM dbo.article WHERE title = @title)
BEGIN
    INSERT INTO dbo.article (topic_id, lead_id, title, subtitle, sapo, content, category, status, created_at, updated_at, submitted_at)
    VALUES (@topic_id, @lead_id, @title, @subtitle, @sapo, @content, N'Giáo dục', 'DEPARTMENT_REVIEW',
            DATEADD(DAY, -9, @now), DATEADD(HOUR, -1, @now), DATEADD(HOUR, -1, @now));
    SET @article_id = SCOPE_IDENTITY();

    INSERT INTO dbo.source (added_by, title, source_type, file_url, description, uploaded_at)
    VALUES (@lead_id, N'Ảnh học sinh thảo luận nhóm trong tiết Ngữ văn', 'IMAGE', N'https://res.cloudinary.com/demo/image/upload/sample.jpg', N'Ảnh minh họa', DATEADD(DAY, -9, @now));
    SET @image_id = SCOPE_IDENTITY();
    INSERT INTO dbo.source (added_by, title, source_type, file_url, description, uploaded_at)
    VALUES (@lead_id, N'Ghi chú phỏng vấn tổ trưởng chuyên môn', 'INTERVIEW', NULL, N'Phỏng vấn tại trường', DATEADD(DAY, -9, @now));
    SET @note_id = SCOPE_IDENTITY();
    INSERT INTO dbo.topic_source (topic_id, source_id, attached_at)
    VALUES (@topic_id, @image_id, DATEADD(DAY, -9, @now)), (@topic_id, @note_id, DATEADD(DAY, -9, @now));
    INSERT INTO dbo.article_source (article_id, source_id, attached_at, caption, is_featured, display_order)
    VALUES (@article_id, @image_id, DATEADD(DAY, -9, @now), N'Học sinh thảo luận nhóm trong tiết Ngữ văn (ảnh minh họa).', 1, 1),
           (@article_id, @note_id,  DATEADD(DAY, -9, @now), NULL, 0, 2);

    -- v1.0: nộp lần đầu -> bị trả về
    INSERT INTO dbo.article_version (article_id, created_by, version_number, title, subtitle, sapo, content, change_summary, created_at)
    VALUES (@article_id, @lead_id, 1, N'Học sinh và câu trả lời của AI', NULL,
            N'Học sinh ngày càng hay dùng AI để làm bài.',
            N'<p>Trong tiết Ngữ văn, cô giáo chiếu lên bảng một đoạn văn do AI viết và yêu cầu cả lớp tìm chi tiết sai.</p>'
          + N'<p>Ai cũng thấy AI đang làm học sinh lười suy nghĩ.</p>',
            N'Nộp lần đầu', DATEADD(DAY, -7, @now));
    SET @v1 = SCOPE_IDENTITY();
    INSERT INTO dbo.article_review (version_id, reviewer_id, review_stage, review_kind, decision, feedback, reviewed_at)
    VALUES (@v1, @dept_head_id, 'DEPARTMENT', 'REVIEW', 'REQUEST_REVISION',
            N'Bài quá ngắn và có nhận định chủ quan, cần bổ sung cách làm cụ thể.', DATEADD(DAY, -6, @now));
    SET @review_id = SCOPE_IDENTITY();
    INSERT INTO dbo.comment (review_id, created_by, content, status, created_at)
    VALUES (@review_id, @dept_head_id, N'“Ai cũng thấy” là nhận định cá nhân, hãy bỏ hoặc dẫn nguồn.', 'OPEN', DATEADD(MINUTE, -15, DATEADD(DAY, -6, @now)));

    -- v1.1: nộp lại -> bị trả về lần 2
    INSERT INTO dbo.article_version (article_id, created_by, version_number, title, subtitle, sapo, content, change_summary, created_at)
    VALUES (@article_id, @lead_id, 2, N'Dạy học sinh kiểm chứng câu trả lời của AI', NULL,
            N'Thay vì cấm, một số giáo viên cho học sinh tìm lỗi trong câu trả lời của AI.',
            N'<p>Trong tiết Ngữ văn, cô giáo chiếu lên bảng một đoạn văn do AI viết và yêu cầu cả lớp tìm ba chi tiết sai.</p>'
          + N'<h2>Ba bước kiểm chứng</h2>'
          + N'<p>Học sinh được hướng dẫn ba bước: tìm nguồn gốc thông tin, so sánh với sách giáo khoa và hỏi lại giáo viên khi chưa chắc chắn.</p>',
            N'Bỏ nhận định chủ quan, thêm phần ba bước kiểm chứng.', DATEADD(DAY, -4, @now));
    SET @v2 = SCOPE_IDENTITY();
    INSERT INTO dbo.article_review (version_id, reviewer_id, review_stage, review_kind, decision, feedback, reviewed_at)
    VALUES (@v2, @dept_head_id, 'DEPARTMENT', 'REVIEW', 'REQUEST_REVISION',
            N'Đã tốt hơn. Cần thêm ý kiến học sinh và giáo viên.', DATEADD(DAY, -2, @now));
    SET @review_id = SCOPE_IDENTITY();
    INSERT INTO dbo.comment (review_id, created_by, content, status, created_at)
    VALUES (@review_id, @dept_head_id, N'Bổ sung ít nhất một ý kiến của học sinh.', 'OPEN', DATEADD(MINUTE, -20, DATEADD(DAY, -2, @now))),
           (@review_id, @dept_head_id, N'Nêu thêm khó khăn của giáo viên khi áp dụng.', 'OPEN', DATEADD(MINUTE, -10, DATEADD(DAY, -2, @now)));

    -- v1.2: nộp lại lần 2, đang chờ duyệt
    INSERT INTO dbo.article_version (article_id, created_by, version_number, title, subtitle, sapo, content, change_summary, created_at)
    VALUES (@article_id, @lead_id, 3, @title, @subtitle, @sapo, @content,
            N'Thêm ý kiến học sinh, khó khăn của giáo viên và phần dành cho phụ huynh.', DATEADD(HOUR, -1, @now));
END;

COMMIT TRANSACTION;
GO

-- Xem lại 2 bài vừa thêm
SELECT a.article_id, a.status, a.title, COUNT(v.version_id) AS so_phien_ban, MAX(v.version_label) AS ban_moi_nhat
FROM dbo.article a JOIN dbo.article_version v ON v.article_id = a.article_id
WHERE a.title IN (N'Ngày hội việc làm 2026: Sinh viên cần chuẩn bị gì trước khi gặp nhà tuyển dụng?',
                  N'Dạy học sinh kiểm chứng câu trả lời của AI: Bắt đầu từ đâu?')
GROUP BY a.article_id, a.status, a.title;

-- Kiểm tra quy tắc nghiệp vụ: 2 bài mới không được xuất hiện ở đây
SELECT * FROM dbo.v_rule_violations;
GO
