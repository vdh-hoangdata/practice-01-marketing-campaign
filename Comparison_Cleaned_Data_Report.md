# Báo cáo Đánh giá Chất lượng Dữ liệu (Data Quality Audit)
**Đối chiếu:** `data/02_CLEANED_BY_ME.xlsx` (**ME**) vs `data/03_CLEANED_DATA.xlsx` (**REF**)  
**Phạm vi:** 500 chiến dịch (`Campaign_ID`: `MKT-00001` – `MKT-00500`), 41 trường dữ liệu  
**Notebook kiểm chứng:** `Compare_Cleaned_Data.ipynb` (6 bước đối chiếu tự động)

---

## 1. Kết luận điều hành (Executive Summary)

**Khuyến nghị: Chọn `02_CLEANED_BY_ME.xlsx` làm nguồn chuẩn duy nhất (Single Source of Truth)** cho các bước phân tích *Descriptive* và *Diagnostic*.  

File tham chiếu `03_CLEANED_DATA.xlsx` đạt `0 NaN` bằng cách **ép điền cơ học** (`0` và `median`), vô tình phá vỡ tính nhất quán công thức ở 3 KPI lớn và làm biến dạng nghiêm trọng các chỉ số kinh doanh cốt lõi (`CPL`, `Revenue`, `Budget_Util_%`). Ngược lại, `02_CLEANED_BY_ME.xlsx` giữ `NaN` đúng ngữ nghĩa khi thiếu cơ sở hoặc mẫu số bằng `0`, đảm bảo 100% tính toàn vẹn toán học từ dữ liệu gốc.

| Tiêu chí đánh giá | `02_CLEANED_BY_ME.xlsx` (ME) | `03_CLEANED_DATA.xlsx` (REF) | Nhận định Senior DA |
|---|---|---|---|
| **Cấu trúc & Khóa chính** | 500 dòng × 41 cột, 0 trùng ID | 500 dòng × 41 cột, 0 trùng ID | **Hòa** — Khớp 100% tập `Campaign_ID` & ngày tháng |
| **Chuẩn hóa phân loại** | `Campaign_Manager`: 8; `Agency`: 9 (`Unknown`) | `Campaign_Manager`: 20; `Agency`: tách `In-house`/`In-House` | **ME thắng** — Không bị gãy nhóm khi `GROUP BY` |
| **Xử lý Missing (`NaN`)** | Suy ngược từ công thức; không đủ cơ sở giữ `NaN` (13 cột) | Ép điền 0 hoặc `median` toàn bộ (`0 NaN`) | **ME thắng** — Trung thực, không bóp méo phân phối |
| **Nhất quán 12 công thức KPI** | **0 lỗi** (chỉ sai số làm tròn nguyên `≤ 0.5 VND`) | Lệch **62** dòng `Frequency`, **60** `Revenue`, **20** `CPL` | **ME thắng** — REF vi phạm liên kết giữa các cột |
| **Rủi ro sai lệch báo cáo** | Thấp (cần lọc tập giao & soi outlier) | Cao (mất 2,585 tỷ doanh thu, `CPL` tụt 50%) | **Không dùng REF** để tính KPI tài chính |

---

## 2. Tác động thực tế lên chỉ số kinh doanh (Business Impact)

Việc điền ép thay vì kiểm tra logic công thức ở bản **REF** tạo ra sai lệch trực tiếp trên các chỉ số báo cáo cho lãnh đạo:

| Chỉ số toàn hệ thống | `02_CLEANED_BY_ME` | `03_CLEANED_DATA` | Chênh lệch & Nguyên nhân gốc |
|---|---:|---:|---|
| **Tổng `Revenue_VND`** | `59,218.8 tỷ` *(n=497)* | `56,633.6 tỷ` *(n=500)* | **ME cao hơn +2,585.2 tỷ (+4.56%)** — REF điền `0` cho 34 dòng thiếu `Revenue` dù có `Conversions × AOV` (vd `MKT-00001` từ ROAS `17.92x` bị biến thành `0x`, `ROI = -100%`). |
| **Tổng `Conversions`** | `24,273,562` *(n=497)* | `21,205,475` *(n=500)* | **ME cao hơn +3.07 triệu** — REF điền `0` cho 32 dòng thiếu thay vì suy ngược từ `Revenue / AOV`. |
| **Tổng `Spend_VND`** | `98.78 tỷ` *(n=494)* | `100.00 tỷ` *(n=500)* | **REF cao hơn +1.23 tỷ** — REF điền hằng số `199,130,317 VND` cho 30 dòng; làm `Weighted ROAS` giảm từ `599.53x` xuống `566.33x`. |
| **Tổng `Budget_VND`** | `122.24 tỷ` *(n=496)* | `123.06 tỷ` *(n=500)* | **REF cao hơn +0.82 tỷ** — REF điền hằng số `250,964,288.5 VND` cho 32 dòng (vd `MKT-00054` ngân sách thực `17.5M` bị thổi lên `251.0M`). |
| **`Mean(CPL_VND)`** | `116,305 VND` *(n=252)* | `57,279 VND` *(n=500)* | **REF thấp hơn giả tạo -50.75%** — REF gán `CPL = 0` cho 248 chiến dịch `Leads = 0`. *(Nếu lọc `Leads > 0`, `Mean CPL` của REF là `113,199 VND`.)* |
| **`Median(CPL_VND)`** | `60,656 VND` | `448 VND` | **Lệch 135 lần** — Hậu quả trực tiếp của việc trộn 248 số `0` vào phân phối đơn giá Lead. |
| **`Max(Budget_Util_%)`** | `128.84%` | `664.40%` | REF thay `Budget` thực bằng `median`, làm tỷ lệ sử dụng ngân sách vọt bất hợp lý lên >660%. |

---

## 3. Bốn khác biệt kỹ thuật chính (Root-Cause Breakdown)

1. **Chiến lược xử lý Null (`13` cột số khác biệt):**
   - **ME** khôi phục giá trị thiếu khi có cặp công thức xác định (giải quyết hết phần lớn trong 29–34 ô trống của raw data), chỉ giữ `NaN` ở 15 dòng không đủ cơ sở (và `248` dòng `CPL_VND` khi `Leads = 0`).
   - Do pandas không hỗ trợ `NaN` trong kiểu `int64`, các cột như `Spend_VND`, `CPL_VND`, `Conversions`, `Revenue_VND` ở **ME** có kiểu `float64` (hoàn toàn bình thường khi tính toán, chỉ format bỏ thập phân khi xuất báo cáo).
2. **Chất lượng chuẩn hóa cột phân loại (`3 / 14` cột khác biệt):**
   - **`Campaign_Manager` (`21` dòng lệch):** ME gom chuẩn về **8** quản lý; REF còn **20** giá trị do sót khoảng trắng cuối chuỗi (`'Lê Quốc Tuấn  '`) và chữ thường (`'nguyễn minh anh'`).
   - **`Agency` (`70` dòng lệch):** ME tách bạch thành `'Unknown'`; REF đoán toàn bộ 70 dòng thiếu thành `'In-House'`, lại viết hoa khác `'In-house'` có sẵn → tạo 2 nhóm trùng nghĩa.
   - **`Platform` (`11` dòng lệch):** Nhãn gốc `'DSP'` (gắn với `Ad_Format` là `CTV`, `Native`, `Display Banner`, `Pre-roll Video`) được ME quy về `'Programmatic'`, còn REF quy về `'Google Display'`.
   - **11 cột chữ còn lại + `Start_Date`, `End_Date`:** Khớp **100%** (`0` dòng lệch, `0 NaT`).
3. **Tính nhất quán công thức KPI nội bộ:**
   - **ME:** `0` lỗi thiếu cơ sở (`No_Basis`) và `0` lỗi sai công thức (`Mismatch`) trên toàn bộ 12 phép kiểm tra.
   - **REF:** Lệch **62** dòng `Frequency` (do điền `Reach = 2,439,777.5` nhưng không tính lại `Frequency`), **60** dòng `Revenue_VND`, và **20** dòng `CPL_VND`.
4. **Quy tắc bất thường nghiệp vụ (`CTR_% > 50%`, `ROI_% < -100%`, `ROAS > 1 & ROI_% < 0`):**
   - Cả 2 file đều đã xử lý sạch (`0` dòng vi phạm).

---

## 4. Năm điểm Senior DA bắt buộc lưu ý khi dùng `02_CLEANED_BY_ME.xlsx`

Dù `02_CLEANED_BY_ME.xlsx` vượt trội về độ sạch, dữ liệu vẫn mang những đặc tính nghiệp vụ có thể gây **nhận định sai (false insights)** nếu đưa thẳng vào biểu đồ hoặc mô hình:

1. **Phân phối `ROAS` và `Revenue` lệch phải cực mạnh (Extreme Right-Skew):**
   - `Mean(ROAS) = 671.36x` nhưng `Median(ROAS) = 18.40x`; có tới **82 chiến dịch** đạt `ROAS > 500x`.
   - **Hành động:** Tuyệt đối **không** dùng `AVG(ROAS)` để so sánh kênh/thương hiệu. Bắt buộc dùng **Weighted ROAS** (`SUM(Revenue) / SUM(Spend)`) đi kèm `Median` & `IQR`, đồng thời tách riêng nhóm siêu outlier để kiểm tra xem dữ liệu synthetic/tracking có bị phóng đại ở các kênh chi phí thấp (`Email`, `SMS`) không.
2. **Bất thường ngữ nghĩa ở cột `Status`:**
   - Dữ liệu cho thấy chiến dịch ở trạng thái **`Draft`** (21 dòng, chi `4.53 tỷ`), **`Pending`** (9 dòng, chi `2.52 tỷ`) và **`Cancelled`** (25 dòng, chi `4.55 tỷ`) đều phát sinh chi phí và doanh thu lớn.
   - **Hành động:** Không mặc định lọc bỏ `Draft`/`Cancelled` khi chưa hỏi người phụ trách dữ liệu; nếu làm báo cáo hiệu quả vận hành, cần đối chiếu riêng nhóm `Completed` (272 dòng) + `Active` (105 dòng) + `Paused` (68 dòng) với toàn bộ 500 dòng.
3. **Đồng bộ tử số – mẫu số cho 11 dòng thiếu dữ liệu tài chính:**
   - Có 11 chiến dịch vẫn còn `NaN` ở `Budget_VND`, `Spend_VND`, `Conversions` hoặc `Revenue_VND`: `MKT-00016`, `MKT-00048`, `MKT-00052`, `MKT-00104`, `MKT-00112`, `MKT-00214`, `MKT-00244`, `MKT-00246`, `MKT-00335`, `MKT-00345`, `MKT-00401`.
   - **Hành động:** Khi tính các KPI tổng hợp cấp tập hợp (Weighted ROAS, CPA, Budget Utilization), phải lọc trên **tập giao cùng có giá trị** (`Spend_VND.notna() & Revenue_VND.notna()`), tránh lấy `SUM(Revenue)` của 497 dòng chia cho `SUM(Spend)` của 494 dòng.
4. **Thống nhất quy ước `'DSP'` (11 dòng) và `'Agency = Unknown'` (70 dòng):**
   - Xác nhận với team Marketing xem `'DSP'` hạch toán vào `'Programmatic'` (theo góc độ công nghệ đấu giá) hay `'Google Display'` (nếu doanh nghiệp dùng Google DV360 dưới tên Display).
   - Khi đánh giá hiệu quả `Agency` vs `In-house`, bắt buộc tách riêng nhóm `'Unknown'` (70 dòng) thành 1 nhóm độc lập.
5. **Sai số làm tròn đơn giá VND (`≤ 0.5 VND`):**
   - Các cột `CPC_VND`, `CPL_VND`, `CPA_VND` đang làm tròn số nguyên cho gọn khi hiển thị. Khi tính tổng hợp theo nhóm (`Platform`, `Brand`, `Month`), luôn tính lại từ công thức gốc `SUM(Spend_VND) / SUM(Clicks | Leads | Conversions)`.

---

## 5. Checklist trước khi chuyển sang bước Descriptive / Diagnostic

- [ ] Khóa `02_CLEANED_BY_ME.xlsx` làm input chính cho notebook phân tích tiếp theo.
- [ ] Chuẩn bị 2 hàm KPI chuẩn dùng chung: Weighted Metric (`SUM(num) / SUM(denom)`) và Robust Metric (`Median`, `P25`, `P75`).
- [ ] Xác nhận hoặc chạy phân tích nhạy cảm (sensitivity check) có/không bao gồm `Draft`, `Pending`, `Cancelled`.
- [ ] Kiểm tra 82 chiến dịch `ROAS > 500x` theo từng `Platform` và `Objective` trước khi chốt insight.
- [ ] Chỉ format `NaN` → `"N/A"` ở lớp trình bày (Power BI / bảng báo cáo), không biến đổi `NaN` thành `0` trong bảng dữ liệu nguồn.
