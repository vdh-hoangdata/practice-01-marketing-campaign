# Hướng dẫn Đọc Chỉ số & Phân tích Insight trên Dashboard Power BI (`BSC_Marketing_Campaign.pbip`)

**Nguồn dữ liệu:** `data/02_CLEANED_BY_ME.xlsx` (500 chiến dịch, giai đoạn `2023-01` – `2024-12`)  
**Mô hình báo cáo:** Balanced Scorecard (BSC) gồm 3 trang: **Financial** → **Customer & Funnel** → **Process & Ops**

---

## 1. Giải mã đơn vị viết tắt trong Power BI (`bn`, `T`, `M`, `K`)

Power BI mặc định tự rút gọn các con số lớn theo chuẩn **tiếng Anh quốc tế** (*Auto Display Units*). Cụ thể:

| Ký hiệu trên Power BI | Tên tiếng Anh | Nghĩa tiếng Việt | Quy đổi số học | Ví dụ thực tế trên dashboard của bạn |
|---|---|---|---:|---|
| **`K`** | Thousand | **Nghìn** | $10^3$ | `6.03K` = `6,032 VND` (`Weighted CPL`) |
| **`M`** | Million | **Triệu** | $10^6$ | `24.27M` = `24.27 triệu` lượt chuyển đổi (`Total Conversions`) |
| **`bn`** | **Billion** | **Tỷ** | $10^9$ | `98.78bn` = **`98.78 tỷ VND`** (`Total Spend`); `4.18bn` = **`4.18 tỷ`** lượt hiển thị |
| **`T`** | Trillion | **Nghìn tỷ** | $10^{12}$ | `59.22T` = **`59,218.8 tỷ VND`** (`Total Revenue`) |

> **Mẹo đổi đơn vị hiển thị trong Power BI (nếu muốn cố định theo Tỷ / Triệu):**  
> Chọn Card/Chart → mở biểu tượng **Format visual (cọ vẽ)** → **Callout values** (hoặc **Data labels**) → mục **Display units** → đổi từ `Auto` sang `Billions` (Tỷ), `Millions` (Triệu) hoặc `None` (hiện đủ số).

---

## 2. Giải thích toàn bộ 17 chỉ số (Measures) trên Dashboard

### 2.1. Nhóm chỉ số Quy mô (Volume)

| Tên chỉ số trên Power BI | Giá trị tổng hiện tại | Ý nghĩa & Cách hiểu đơn giản |
|---|---:|---|
| `Total Campaigns` | `500` | Tổng số chiến dịch duy nhất (`DISTINCTCOUNT` theo `Campaign_ID`). |
| `Total Budget` | `122.24bn` *(122.24 tỷ VND)* | Tổng ngân sách dự kiến được duyệt ban đầu. |
| `Total Spend` | `98.78bn` *(98.78 tỷ VND)* | Tổng tiền quảng cáo **thực tế đã chi**. |
| `Total Revenue` | `59.22T` *(59,218.8 tỷ VND)* | Tổng doanh thu ghi nhận từ các chiến dịch *(lưu ý: doanh thu ≠ lợi nhuận ròng)*. |
| `Total Impressions` | `4.18bn` *(4.18 tỷ)* | Tổng số lượt quảng cáo xuất hiện trên màn hình (1 người có thể thấy nhiều lần). |
| `Total Clicks` | `460.18M` *(460.18 triệu)* | Tổng số lượt người dùng nhấp vào quảng cáo. |
| `Total Leads` | `8.79M` *(8.79 triệu)* | Tổng số khách hàng tiềm năng / đơn đăng ký thu được. |
| `Total Conversions` | `24.27M` *(24.27 triệu)* | Tổng số hành động chuyển đổi mục tiêu (đơn hàng / cài app / hoàn tất mục tiêu). |

### 2.2. Nhóm chỉ số Hiệu quả (Weighted & Robust KPI)

> **Tại sao dashboard dùng `Weighted` (tỷ số có trọng số) thay vì kéo cột sẵn rồi lấy `Average`?**  
> Ví dụ 1 chiến dịch chi `5 triệu` đạt ROAS `16,000x` và 1 chiến dịch chi `300 triệu` đạt ROAS `5x` — nếu lấy trung bình cộng (`AVG`) sẽ bị chiến dịch nhỏ kéo lệch lên `8,002x`. Còn **Weighted** lấy `Tổng tử số / Tổng mẫu số` (`SUM / SUM`) nên phản ánh đúng hiệu quả của từng đồng tiền bỏ ra, đồng thời tự động lọc tập giao có đủ dữ liệu hợp lệ (tránh lệch vì 11 dòng thiếu dữ liệu tài chính).

| Tên chỉ số trên Power BI | Giá trị hiện tại | Công thức chuẩn & Ý nghĩa |
|---|---:|---|
| `Budget Util %` | `81.2%` | `Spend / Budget` trên các dòng có đủ cả 2 cột. Đo mức độ giải ngân ngân sách (`>100%` là vượt ngân sách). |
| `Weighted ROAS` | `596.31x` | `SUM(Revenue) / SUM(Spend)` trên tập giao có đủ số liệu. Chi 1 đồng quảng cáo thu về ~596 đồng doanh thu *(bị kéo cao bởi kênh Email/SMS)*. |
| `Median ROAS` | `18.40x` | **Trung vị ROAS** của 500 chiến dịch (50% chiến dịch có ROAS ≤ 18.40x). Đặt cạnh `Weighted ROAS` để nhìn thấy ngay sự lệch mạnh do outlier. |
| `Weighted ROI %` | *(Dùng khi phân tích sâu)* | `(Revenue - Spend) / Spend` (tính theo tỷ suất sinh lời trên chi phí quảng cáo). |
| `Weighted CTR %` | `11.00%` | `Total Clicks / Total Impressions` — tỷ lệ người nhìn thấy quảng cáo rồi bấm vào. |
| `Weighted Conv Rate %` | `5.28%` | `SUM(Conversions) / SUM(Clicks)` — tỷ lệ người bấm quảng cáo rồi thực hiện chuyển đổi. |
| `Weighted CPC` | `222 VND` | `SUM(Spend) / SUM(Clicks)` — chi phí trung bình cho **1 lượt nhấp**. |
| `Weighted CPL` | `6,032 VND` | `SUM(Spend) / SUM(Leads)` **chỉ tính trên 253 chiến dịch có `Leads > 0`** — chi phí trung bình cho **1 khách hàng tiềm năng**. |
| `Weighted CPA` | `4,223 VND` | `SUM(Spend) / SUM(Conversions)` — chi phí trung bình cho **1 lượt chuyển đổi**. |

> **Câu hỏi hay gặp: Tại sao `Weighted CPA (4,223 VND)` lại rẻ hơn `Weighted CPL (6,032 VND)`?**  
> Vì trong bộ dữ liệu này có **247 / 500 chiến dịch có `Leads = 0`** (chạy thẳng tới mua hàng/cài app mà không qua bước thu Lead), đặc biệt kênh `Email` & `SMS` tạo tới **23.52M Conversions** so với chỉ **7.93M Leads**. Khi tính tổng, mẫu số `Conversions` (`24.27M`) lớn gần gấp 3 lần `Leads` (`8.79M`), làm chi phí bình quân mỗi Conversion thấp hơn chi phí bình quân mỗi Lead.

---

## 3. Phân tích từng trang & Insight rút ra từ các biểu đồ

### Trang 1: `BSC1 · Financial Overview` *(Góc nhìn Tài chính)*
**Câu hỏi cốt lõi:** *Tiền chi ra có tạo được doanh thu và hiệu quả tài chính ổn định không?*

1. **Thanh KPI Cards (`98.78bn` Spend · `59.22T` Revenue · `596.31x` Weighted ROAS · `18.40x` Median ROAS · `81.2%` Budget Util %):**
   - **Insight 1 — Khoảng cách khổng lồ giữa `Weighted ROAS (596.31x)` và `Median ROAS (18.40x)`:** Khoảng cách gấp **32 lần** chứng tỏ doanh thu đang tập trung cực mạnh vào một nhóm chiến dịch siêu hiệu quả (`82` chiến dịch `ROAS > 500x`, 100% thuộc `Email` và `SMS`).
   - **Insight 2 — Giải ngân thận trọng:** Toàn hệ thống tiêu `81.2%` ngân sách được duyệt (`98.78bn / 122.24bn`), vẫn còn dư địa ~`23bn` ngân sách chưa dùng hết (nhưng vẫn có `27` chiến dịch đơn lẻ chi vượt 100%).
2. **Biểu đồ `Total Revenue by Month` (Line Chart):**
   - Doanh thu biến động rất mạnh theo tháng, không đi ngang: lập đỉnh kỷ lục vào **`2024-11` (`9.07T` — mùa Black Friday / cuối năm)**, theo sau là `2024-08` (`6.12T`) và `2024-03` (`5.97T`), trong khi chạm đáy ở **`2024-02` (`46.3bn`)** và `2024-06` (`201.9bn`).
3. **Biểu đồ `Budget vs Spend by Month` (Clustered Column Chart):**
   - Chi tiêu phân bổ đều hơn nhiều so với doanh thu (dao động quanh `2.9bn – 5.7bn`/tháng; cao nhất `2023-07` `5.73bn` và `2024-11` `5.65bn`). Điều này cho thấy **doanh thu tăng vọt ở một số tháng không đến từ việc tăng mạnh tiền chi, mà do rơi vào đợt chiến dịch CRM/khuyến mãi có tỷ suất sinh lời cao**.
4. **Biểu đồ `Total Revenue by Brand` (Clustered Bar Chart):**
   - 2 thương hiệu dẫn đầu áp đảo doanh thu là **`HealthPlus` (`9.85T`)** và **`MotorVN` (`9.33T`)** — chỉ riêng 2 brand này chiếm gần **1/3** tổng doanh thu 10 thương hiệu; nhóm cuối là `UrbanHome` và `TechNova` (cùng `3.61T`).

---

### Trang 2: `BSC2 · Customer & Funnel` *(Góc nhìn Khách hàng & Phễu chuyển đổi)*
**Câu hỏi cốt lõi:** *Kênh và tệp khách hàng nào kéo tương tác và chuyển đổi tốt nhất?*

1. **Thanh KPI Cards (`4.18bn` Impressions · `11.00%` CTR · `8.79M` Leads · `24.27M` Conversions · `5.28%` Conv Rate):**
   - Con số tổng bị kéo cao bởi `Email` & `SMS` (`CTR = 22.58%` và `12.22%`). Nếu chỉ nhìn các kênh quảng cáo trả phí (Paid Media), mặt bằng CTR thực tế dao động từ `0.49%` đến `4.63%`.
2. **Biểu đồ `Weighted CTR % by Platform` (Bar Chart):**
   - Rõ ràng **3 phân tầng hiệu suất**:
     - **Tầng 1 — Owned / CRM:** `Email` (`22.58%`), `SMS` (`12.22%`) — tương tác cực cao với tệp khách có sẵn.
     - **Tầng 2 — Paid Intent & Social ngắn:** `Google Search` (`4.63%`), `TikTok` (`3.13%`), `Zalo` (`2.98%`), `Instagram` (`2.57%`), `Facebook` (`2.36%`).
     - **Tầng 3 — Display & Video dài:** `YouTube` (`1.24%`), `Google Display` (`0.61%`), `Programmatic` (`0.49%`).
3. **Biểu đồ `Conversions by Target Audience` (Bar Chart):**
   - 2 tệp đóng góp chuyển đổi cao nhất là **`Premium Subscribers` (`3.85M`)** và **`Luxury Shoppers` (`3.80M`)**, bỏ xa nhóm đứng sau (`25-34 Millennials`: `2.26M`) và gấp **>6 lần** nhóm thấp nhất (`SME Business Owners`: `0.58M`).
4. **Biểu đồ `CPC vs Conv Rate % by Platform` (Scatter Chart — bong bóng = `Total Spend`):**
   - **Góc "Ngon – Bổ – Rẻ" (trên cùng bên trái — CPC thấp, Conv Rate cao):** `Email` (`35đ`, `6.27%`) và `SMS` (`87đ`, `3.48%`).
   - **Ngôi sao nhóm Paid Media:** **`Google Search`** (`CPC 2,281đ`, `Conv Rate 4.24%`, `ROAS 46.53x`), tiếp theo là **`TikTok`** (`1,298đ`, `2.27%`, `ROAS 42.52x`) và **`Zalo`** (`1,236đ`, `1.91%`, `ROAS 35.31x`).
   - **Vùng cảnh báo (góc dưới bên phải — CPC đắt, Conv Rate thấp):** **`YouTube`** là kênh đang nhận **ngân sách chi lớn nhất hệ thống (`11.13bn`)** nhưng có `CPC = 4,419đ` và `Conv Rate = 1.64%` (`ROAS = 8.39x`); tương tự là **`Google Display`** (`4,471đ`, `1.32%`) và **`Programmatic`** (`4,409đ`, `0.85%`, `ROAS = 5.54x`).

---

### Trang 3: `BSC3 · Process & Operations` *(Góc nhìn Quy trình & Vận hành)*
**Câu hỏi cốt lõi:** *Chi phí đơn vị và hiệu suất vận hành theo Kênh, Agency, Quản lý có điểm nghẽn ở đâu?*

1. **Thanh KPI Cards (`500` Campaigns · `222 VND` CPC · `6,032 VND` CPL · `4,223 VND` CPA):**
   - Mức `CPC 222 VND` trung bình toàn công ty trông rất rẻ là nhờ `Email`/`SMS` kéo xuống; trên thực tế các kênh Paid Media có CPC từ `1,236 VND` (`Zalo`) đến `4,471 VND` (`Google Display`).
2. **Biểu đồ `Weighted CPL (VND) by Platform` (Bar Chart):**
   - Chi phí kiếm 1 Lead chênh lệch rất lớn giữa các kênh trả phí: **`Programmatic` (`112,068đ`)** và **`YouTube` (`107,408đ`)** đắt gấp **~4–5 lần** so với **`Zalo` (`23,045đ`)** và **`TikTok` (`27,883đ`)**.
3. **Biểu đồ `Weighted ROAS by Agency` (Bar Chart):**
   - Nhìn thô thì **`Publicis Vietnam`** đứng đầu (`ROAS 1,094.94x`), cao gấp >3 lần nhóm cuối (`TBWA Vietnam 312.97x`, `Wunderman Thompson 337.61x`, `Leo Burnett 349.09x`), còn nhóm `Unknown` đạt `754.05x` và `In-house` đạt `617.04x`.
   - **Cảnh báo tư duy DA (Simpson's Paradox):** `Publicis Vietnam` có ROAS cao đột biến một phần vì có **13/48 chiến dịch (`27%`) chạy `Email`/`SMS`**, trong khi `TBWA` chỉ có `11/56` (`19.6%`). Muốn đánh giá công bằng năng lực Agency, **bắt buộc phải bấm bỏ `Email` & `SMS` ở Slicer `Platform`**.
4. **Biểu đồ `Total Spend by Campaign Manager` (Bar Chart):**
   - Khối lượng vận hành đang dồn nhiều nhất vào **`Lê Quốc Tuấn`** (`83` chiến dịch, `15.78bn` Spend) và **`Trần Thu Hà`** (`70` chiến dịch, `14.51bn` Spend), trong khi **`Bùi Thanh Mai`** (`54` chiến dịch, `9.49bn`) và **`Nguyễn Minh Anh`** (`51` chiến dịch, `10.80bn`) phụ trách ít ngân sách hơn.
   - Đáng chú ý: `Vũ Thị Lan` (`11.30bn`, `ROAS 903.14x`) và `Hoàng Đức Thắng` (`12.38bn`, `ROAS 824.40x`) đạt hiệu quả doanh thu/chi phí cao hơn nhiều so với `Nguyễn Minh Anh` (`289.96x`) và `Trần Thu Hà` (`339.72x`) — cần kiểm tra lại cơ cấu kênh (`Email`/`SMS` vs `Paid`) mà từng người phụ trách trước khi đánh giá KPI cá nhân.

---

## 4. Hướng dẫn bấm Slicer trên Power BI để kiểm chứng thêm (4 thao tác nên thử ngay)

1. **Kiểm tra độ sạch trạng thái (`Status` Slicer ở cả 3 trang):**
   - Tick chọn riêng `Completed` + `Active` + `Paused` (bỏ `Draft`, `Pending`, `Cancelled`) để xem con số vận hành thực tế thay đổi bao nhiêu (vì `Draft`/`Pending`/`Cancelled` vẫn đang chứa ~`11.6bn` chi phí).
2. **Tách riêng Paid Media (`Platform` Slicer ở Trang 3):**
   - Bấm chọn 8 kênh trả phí (bỏ `Email` và `SMS`). Khi đó bạn sẽ thấy **bức tranh thật của Paid Ads**: `Weighted ROAS` thực tế không còn là `596x` mà rơi về khoảng **`~24x`**, đồng thời thứ hạng các `Agency` sẽ đảo chiều rất đáng kể.
3. **Đánh giá đúng theo Mục tiêu (`Objective` Slicer ở Trang 2):**
   - Chọn `Lead Generation` rồi nhìn vào `Total Leads` & `CPL`; chuyển sang `Conversions` rồi nhìn `Conv Rate` & `ROAS` — tránh dùng 1 thước đo chung cho chiến dịch `Brand Awareness` hoặc `Reach`.
4. **Drill chéo theo Thương hiệu / Quản lý:**
   - Click vào thanh `HealthPlus` (Trang 1) hoặc `Lê Quốc Tuấn` (Trang 3) để xem riêng phân bổ tháng, kênh và hiệu quả của đối tượng đó.

---

## 5. Tóm tắt 5 Insight cốt lõi (dùng để báo cáo / đưa vào Portfolio)

1. **Bẫy trung bình & phân tầng kênh rõ rệt:** `Weighted ROAS` toàn hệ thống đạt `596.31x` nhưng `Median ROAS` chỉ `18.40x` vì `Email` (`4,423.58x`) và `SMS` (`1,102.79x`) tạo ra **96.8% tổng doanh thu** (`57.32T / 59.22T`) với chỉ ~`20.7%` tổng chi phí (`20.4bn / 98.78bn`).
2. **Cơ hội tái phân bổ ngân sách Paid Media:** `YouTube` (`11.13bn`), `Google Display` (`10.24bn`) và `Programmatic` (`8.33bn`) đang ngốn gần **30bn** nhưng mang lại `ROAS` rất thấp (`5.54x – 8.39x`) và `CPL` cao (`78K – 112Kđ`). Chuyển bớt ngân sách hiệu suất thấp sang **`Google Search` (`46.53x`)**, **`TikTok` (`42.52x`)**, **`Zalo` (`35.31x`)** sẽ tối ưu hiệu quả trực tiếp.
3. **Tệp khách hàng trọng tâm:** `Premium Subscribers` (`3.85M`) và `Luxury Shoppers` (`3.80M`) là hai tệp tạo chuyển đổi cao nhất.
4. **Kiểm soát ngân sách & dữ liệu vận hành:** Cần rà soát `27` chiến dịch vượt ngân sách (`max 128.84%`) và làm rõ quy trình ghi nhận chi phí cho `55` chiến dịch đang ở trạng thái `Draft` / `Pending` / `Cancelled`.
5. **Đánh giá Agency / Manager phải kiểm soát cơ cấu kênh:** Luôn tách `Email`/`SMS` khỏi `Paid Media` khi xếp hạng hiệu quả vận hành để tránh ngộ nhận nhân quả (*Simpson's Paradox*).
