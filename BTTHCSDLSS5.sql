/*Bản vẽ Logic (Mổ xẻ Bẫy Toán Tử)
Trong SQL, toán tử AND luôn có độ ưu tiên cao hơn OR.
Lỗi thường gặp: Nếu viết WHERE total_amount... AND status... AND note LIKE '%gấp%' OR user_id IS NULL,
 SQL sẽ hiểu là: (Điều kiện 1 AND Điều kiện 2 AND Ghi chú gấp) OR (user_id IS NULL).
Hậu quả: Tất cả các đơn hàng ảo (user_id là NULL) 
sẽ bị "lọt lưới" hiển thị ra ngoài mà không thèm kiểm tra xem nó có nằm trong khoảng 2-5 triệu hay có bị hủy hay không.
Kỹ thuật khóa bẫy: Sử dụng dấu ngoặc đơn () để bao bọc cụm điều kiện OR.
 Việc này ép SQL phải kiểm tra cụm (Ghi chú OR Đơn ảo) như một đơn vị logic duy nhất,
 sau đó mới kết hợp với các điều kiện bắt buộc về số tiền và trạng thái.
*/

CREATE database orders;
use orders;
CREATE TABLE Orders (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NULL COMMENT 'Khóa ngoại liên kết bảng Users. Cho phép NULL đối với đơn ảo do hệ thống tự sinh.',
    total_amount DECIMAL(15, 2) NOT NULL COMMENT 'Tổng giá trị thanh toán của đơn hàng.',
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING' COMMENT 'Trạng thái: PENDING, SUCCESS, CANCELLED, ...',
    note TEXT NULL COMMENT 'Ghi chú của khách hàng hoặc admin (VD: "giao gấp", "hàng dễ vỡ").',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Thời gian tạo đơn',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Thời gian cập nhật cuối'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
select 
	order_id,
    user_id,
    total_amount,
    status,
    note,
    case
    when total_amount >  4000000  then 'nguy hiểm'
    else 'bình thường'
    end as Alert_level
from orders
where total_amount between 2000000 and 5000000
and status <> 'CANCELLED'
and (note like '%gấp%' or user_id is null)
ORDER BY total_amount DESC
LIMIT 20 OFFSET 40;

