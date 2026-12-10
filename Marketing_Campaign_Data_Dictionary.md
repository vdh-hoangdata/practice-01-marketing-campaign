# DATA DICTIONARY — MARKETING CAMPAIGN PERFORMANCE

**Tài liệu học Data Analyst | Python + SQL + Business Thinking**  
**Nguồn:** `01_Marketing_Campaign_Performance.xlsx` — sheet `1_RAW_DATA (Preparation)`  
**Quy mô theo `df.info()` cung cấp:** 505 dòng, 41 cột.  
**Mục đích:** Hiểu ý nghĩa từng cột trước khi làm sạch dữ liệu, xây KPI và phân tích.

> **Quy ước quan trọng:** Đây là cách diễn giải theo tên cột và thông lệ marketing, **không phải định nghĩa được xác nhận từ hệ thống tracking của doanh nghiệp**. Các mục ghi **[Cần xác minh]** phải đối chiếu với chủ dataset, công thức, ví dụ thực tế hoặc data lineage trước khi dùng đưa ra quyết định. `object` trong pandas có thể là text, mixed values hoặc ngày tháng chưa parse; `float64` không có nghĩa chỉ số thực sự cho phép số lẻ.

## 1. Thông tin định danh và phân loại chiến dịch (7 trường)

| Trường | Ý nghĩa | Dùng khi phân tích / lưu ý |
|---|---|---|
| `Campaign_ID` | Mã định danh chiến dịch marketing. | Khóa ứng viên (candidate key); **kiểm tra** `nunique()`, duplicate và grain trước khi coi là unique. |
| `Campaign_Name` | Tên chiến dịch, thường mô tả sản phẩm, chương trình hoặc mục tiêu. | Dùng hiển thị và đối chiếu tên, **không mặc nhiên là khóa duy nhất**. |
| `Brand` | Thương hiệu mà chiến dịch quảng bá. | Nhóm chiến dịch theo thương hiệu để so sánh hiệu quả. |
| `Vertical` | Ngành hàng / lĩnh vực kinh doanh, ví dụ retail, finance, education. | So sánh trong cùng ngành hàng; hành vi khách hàng giữa các vertical có thể khác nhau. |
| `Platform` | Nền tảng/kênh quảng cáo, như Google, Facebook, YouTube, Email. | Phân tích theo kênh; phải chuẩn hóa giá trị khác cách viết. |
| `Ad_Format` | Định dạng nội dung quảng cáo, như video, banner, search, carousel. | Xem định dạng nào phù hợp từng mục tiêu; không so sánh CTR giữa các format thiếu bối cảnh. |
| `Objective` | Mục tiêu chiến dịch: reach, traffic, lead generation, conversions… | **Rất quan trọng:** KPI thành công khác nhau theo objective; không ép mọi campaign tối ưu ROAS. |

## 2. Nhắm mục tiêu và vận hành (4 trường)

| Trường | Ý nghĩa | Dùng khi phân tích / lưu ý |
|---|---|---|
| `Target_Audience` | Nhóm đối tượng mục tiêu mà chiến dịch muốn tiếp cận. | Phân khúc khách hàng; đây là **targeting**, không nhất thiết là đặc điểm người thực sự chuyển đổi. |
| `Target_City` | Thành phố/khu vực địa lý được nhắm mục tiêu. | So sánh hiệu quả theo địa bàn; cần chuẩn hóa tên địa phương. |
| `Campaign_Manager` | Người phụ trách triển khai/giám sát chiến dịch. | Phân tích vận hành; không quy kết hiệu quả cá nhân nếu chưa kiểm soát ngân sách, objective, thời gian, sản phẩm. |
| `Agency` | Đơn vị/đại lý bên ngoài tham gia chạy quảng cáo. | Thiếu giá trị có thể là in-house, chưa khai báo hoặc lỗi nhập liệu — **không tự điền 'No agency' nếu chưa xác minh**. |

## 3. Thời gian và bối cảnh (9 trường)

| Trường | Ý nghĩa | Dùng khi phân tích / lưu ý |
|---|---|---|
| `Start_Date` | Ngày bắt đầu chiến dịch. | Hiện pandas đọc kiểu `object`: cần kiểm tra format, parse với `pd.to_datetime`, xử lý giá trị lỗi. |
| `End_Date` | Ngày kết thúc chiến dịch. | Kiểm tra `End_Date >= Start_Date`; campaign đang chạy có thể dùng ngày dự kiến. |
| `Duration_Days` | Số ngày chạy chiến dịch. | **[Cần xác minh]** quy ước tính: `End - Start` hay `End - Start + 1` ngày (tính cả hai đầu). |
| `Month` | Tháng gắn cho chiến dịch, thường 1–12. | **[Cần xác minh]** là tháng bắt đầu, tháng kết thúc hay tháng reporting; cần kèm **năm** mới phân tích xu hướng. |
| `Quarter` | Quý trong năm, thường Q1–Q4. | Kiểm tra nhất quán với ngày và `Month`. |
| `Season` | Mùa/giai đoạn kinh doanh của chiến dịch. | **[Cần xác minh]** quy tắc gán nhãn season; phụ thuộc địa lý/ngành và không nhất thiết là mùa thời tiết. |
| `Competitor_Activity` | Thông tin/mức độ hoạt động của đối thủ trong cùng giai đoạn. | Biến bối cảnh để tìm giả thuyết, **không đủ chứng minh** đối thủ gây thay đổi performance. |
| `Is_Holiday_Campaign` | Cờ cho biết chiến dịch có liên quan dịp lễ hay không. | Kiểm tra nhãn Yes/No, True/False; dịp lễ có thể làm thay đổi spend và demand. |
| `Status` | Trạng thái chiến dịch, như Draft, Active, Paused, Completed. | Chuẩn hóa chính tả/viết hoa; tránh so sánh campaign đang chạy với campaign đã hoàn tất thiếu điều chỉnh. |

## 4. Ngân sách và mức độ phân phối quảng cáo (6 trường)

| Trường | Ý nghĩa | Dùng khi phân tích / lưu ý |
|---|---|---|
| `Budget_VND` | Ngân sách dự kiến/được duyệt cho chiến dịch, đơn vị VND. | Không phải số tiền đã chi. Missing có thể là chưa nhập hoặc không có budget cố định. |
| `Spend_VND` | Tổng tiền thực tế đã chi cho quảng cáo, đơn vị VND. | Mẫu số của ROAS, CPC, CPL, CPA; hỏi xem đã bao gồm thuế, phí agency hay chưa. |
| `Budget_Util_%` | Tỷ lệ ngân sách đã sử dụng. | Thường `Spend / Budget × 100`; vượt 100% = chi quá ngân sách. Cần kiểm tra khi Budget = 0 hoặc null. |
| `Impressions` | Tổng **số lượt hiển thị** quảng cáo, kể cả một người thấy nhiều lần. | Đo khối lượng phân phối, **không phải số người duy nhất**. |
| `Reach` | Số người/tài khoản duy nhất đã tiếp cận được theo định nghĩa nền tảng. | Thường ≤ impressions; độ trùng lặp cross-platform và cách đếm cần xác minh. |
| `Frequency` | Số lần trung bình một người/tài khoản được tiếp cận thấy quảng cáo. | Thường `Impressions / Reach`; cao có thể gợi ý lặp lại nhiều nhưng không tự động là xấu. |

## 5. Click và xem nội dung (6 trường)

| Trường | Ý nghĩa | Dùng khi phân tích / lưu ý |
|---|---|---|
| `Clicks` | Tổng số lượt nhấp vào quảng cáo. | **[Cần xác minh]** là mọi click hay chỉ link clicks; click không đồng nghĩa user/session. |
| `CTR_%` | Click-Through Rate — tỷ lệ nhấp so với lượt hiển thị. | Thường `Clicks / Impressions × 100`. CTR cao chưa chắc có sales tốt. |
| `CPC_VND` | Cost Per Click — chi phí quảng cáo trung bình cho mỗi click (VND). | Thường `Spend / Clicks`. Thấp chưa chắc tốt nếu click không có chất lượng. |
| `Video_Views` | Số lượt xem video, theo định nghĩa của platform. | **[Cần xác minh]** lượt xem 2s/3s/ThruPlay/hoàn tất? Khác nền tảng khó so sánh. |
| `View_Rate_%` | Tỷ lệ xem video theo một mẫu số quy định. | **[Cần xác minh]** có thể `Video_Views / Impressions × 100` hoặc cách tính khác; không suy đoán mà ghi thành công thức chắc chắn. |
| `Leads` | Số khách hàng tiềm năng/đơn đăng ký/đầu mối được ghi nhận. | Lead không nhất thiết là khách mua; có thể trùng và có mức độ chất lượng khác nhau. |

## 6. Từ lead đến conversion (5 trường)

| Trường | Ý nghĩa | Dùng khi phân tích / lưu ý |
|---|---|---|
| `Lead_Rate_%` | Tỷ lệ tạo lead. | **[Cần xác minh]** mẫu số: clicks, sessions, impressions hay người tiếp cận; giả thuyết thường là `Leads / Clicks × 100`. |
| `CPL_VND` | Cost Per Lead — chi phí trung bình để tạo 1 lead, đơn vị VND. | Thường `Spend / Leads`. Phải phân biệt lead thô và lead đủ chất lượng (qualified lead). |
| `Conversions` | Số hành động mục tiêu được ghi nhận, ví dụ mua hàng/đăng ký. | **[Cần xác minh]** conversion event cụ thể và cửa sổ attribution; không phải lúc nào cũng là đơn mua hàng. |
| `Conv_Rate_%` | Conversion Rate — tỷ lệ chuyển đổi. | **[Cần xác minh]** mẫu số: click, lead, session, user…; không được tự coi luôn là `Conversions / Clicks`. |
| `CPA_VND` | Cost Per Acquisition/Action — chi phí trung bình cho 1 conversion/hành động mục tiêu (VND). | Với dữ liệu này, giả thuyết `Spend / Conversions`. **[Cần xác minh]** conversion có phải acquisition thực tế không. |

## 7. Giá trị đơn hàng, doanh thu, hiệu quả tài chính (4 trường)

| Trường | Ý nghĩa | Dùng khi phân tích / lưu ý |
|---|---|---|
| `Avg_Order_Value_VND` | Average Order Value (AOV) — giá trị trung bình mỗi đơn hàng (VND). | Thường `Doanh thu từ đơn / Số đơn`; chỉ áp dụng trực tiếp nếu conversions là đơn hàng. |
| `Revenue_VND` | Doanh thu được ghi nhận/quy gán cho chiến dịch (VND). | **[Cần xác minh]** gross/net, hoàn trả, hủy đơn, attribution, thuế. Doanh thu ≠ lợi nhuận. |
| `ROAS` | Return On Ad Spend — doanh thu trên một đồng chi quảng cáo. | Thường `Revenue / Spend`, biểu thị dưới dạng **lần (x)**. ROAS 4 nghĩa là 4 đồng revenue / 1 đồng ad spend. |
| `ROI_%` | Return On Investment — tỷ suất lợi nhuận trên chi phí đầu tư theo định nghĩa nguồn dữ liệu. | **[Cần xác minh]** có tính giá vốn và chi phí khác hay chỉ lấy `(Revenue − Spend)/Spend × 100`? Công thức thứ hai chỉ là proxy, **không phải ROI lợi nhuận toàn diện**. |

---

## 8. Công thức KPI cốt lõi — ví dụ minh họa

> Giả sử một campaign có: `Budget=12.000.000`, `Spend=10.000.000`, `Impressions=200.000`, `Reach=100.000`, `Clicks=4.000`, `Video_Views=50.000`, `Leads=200`, `Conversions=40`, `Revenue=50.000.000` (các số tiền theo VND). Các công thức tỷ lệ bên dưới là **giả định thông dụng**, cần đối chiếu định nghĩa dữ liệu.

| KPI | Công thức thường dùng | Kết quả ví dụ | Cách hiểu |
|---|---|---:|---|
| Budget utilization | `Spend / Budget × 100` | 83,33% | Đã dùng 83,33% ngân sách |
| Frequency | `Impressions / Reach` | 2 lần | Bình quân một người thấy 2 lần |
| CTR | `Clicks / Impressions × 100` | 2% | 2 clicks trên 100 impressions |
| CPC | `Spend / Clicks` | 2.500 VND | Mỗi click tốn 2.500đ |
| View rate (giả định) | `Video_Views / Impressions × 100` | 25% | Chỉ hợp lệ nếu mẫu số đúng là impressions |
| Lead rate (giả định) | `Leads / Clicks × 100` | 5% | 5 leads trên 100 clicks |
| CPL | `Spend / Leads` | 50.000 VND | Một lead tốn 50.000đ |
| Conv. rate (giả định) | `Conversions / Clicks × 100` | 1% | 1 conversion trên 100 clicks |
| CPA | `Spend / Conversions` | 250.000 VND | Một conversion tốn 250.000đ |
| ROAS | `Revenue / Spend` | 5x | Chi 1đ quảng cáo, ghi nhận 5đ doanh thu |
| Ad-spend-only return (proxy) | `(Revenue − Spend) / Spend × 100` | 400% | **Không gọi là lợi nhuận ròng** nếu chưa trừ các chi phí khác |

**Tại sao ROAS 5x không có nghĩa ROI thực là 400%?** Ví dụ 50 triệu revenue có giá vốn 35 triệu, chi quảng cáo 10 triệu và chi phí vận hành 8 triệu: lợi nhuận theo các khoản này là **−3 triệu** dù ROAS vẫn là 5x. Để tính ROI đúng cần xác định đầu tư/cost base đầy đủ.

**Xử lý mẫu số bằng 0:** Không chia bừa hay gán kết quả 0 cho mọi tình huống. Quy ước `NaN`/`NULL` khi KPI không xác định (ví dụ `Spend=0` thì ROAS không xác định dù revenue > 0); cần phân biệt với trường hợp KPI xác định và bằng 0.

**Cách lưu phần trăm:** `CTR_% = 2` có thể có nghĩa **2%** chứ không phải **0,02%**. Kiểm tra vài hàng theo `Clicks / Impressions × 100` trước khi tính lại hoặc format. Tương tự ROI và các tỷ lệ khác.

## 9. Những lỗi tư duy Data Analyst cần tránh

1. **Chưa rõ grain đã cộng tổng.** Nếu một row đại diện cho *campaign*, thì cộng spend có thể hợp lý **sau khi xử lý duplicate**; nếu là campaign × platform × period thì phải kiểm tra phân bổ spend và attribution trước.
2. **Không so sánh campaign khác objective bằng một KPI duy nhất.** Awareness tập trung reach/frequency, traffic xem CTR/CPC, lead gen xem CPL và lead quality, sales xem CPA/ROAS/margin.
3. **Không lấy trung bình cộng các tỷ lệ làm tỷ lệ toàn hệ thống.** CTR tổng = `SUM(Clicks) / SUM(Impressions) × 100`, không mặc định `AVG(CTR_%)`. ROAS tổng = `SUM(Revenue) / SUM(Spend)` trong tập hợp record có doanh thu và spend hợp lệ, không phải `AVG(ROAS)`.
4. **Không tự điền missing thành 0.** Missing revenue khác với xác nhận không có revenue; missing agency khác với chạy nội bộ.
5. **Không xóa duplicate vô điều kiện.** Xem bản ghi hoàn toàn trùng hay một ID có nhiều nền tảng/giai đoạn/bản cập nhật.
6. **Không áp công thức conversion giống nhau cho mọi nền tảng.** Attribution window, event, click definition và view definition có thể khác.
7. **Không kết luận quan hệ nhân quả từ tương quan.** Campaign trong holiday có ROAS cao chưa chứng minh holiday là nguyên nhân.
8. **Không tính xu hướng chỉ từ `Month`.** Phải gắn năm và xác định tháng báo cáo, nhất là campaign kéo dài nhiều tháng.
9. **Không suy ra doanh thu = AOV × Conversions** khi chưa xác nhận conversion là đơn hàng, AOV dùng cùng scope và revenue cùng phương thức attribution.
10. **Không tin dữ liệu cleaned là ground truth.** Dùng cleaned để kiểm tra hướng xử lý, nhưng mọi quyết định cleaning phải giải thích được.

## 10. Nhóm KPI nên chọn theo câu hỏi của sếp

| Câu hỏi nghiệp vụ | KPI chính | Cần kiểm tra thêm |
|---|---|---|
| Campaign có thu hút được chú ý không? | Impressions, Reach, Frequency | Objective, thời gian, target, platform |
| Quảng cáo có kéo được tương tác không? | CTR, Clicks, CPC | Format, chất lượng click, invalid traffic |
| Có tạo khách hàng tiềm năng tốt không? | Leads, CPL, Lead Rate | Lead qualification, duplicate leads, follow-up |
| Có tạo conversion hiệu quả không? | Conversions, CPA, Conv. Rate | Conversion event, attribution, funnel |
| Chi phí quảng cáo có tạo doanh thu không? | Revenue, ROAS | Giá vốn, margin, hoàn/hủy, incremental revenue |
| Có chi quá ngân sách không? | Budget Utilization | Status, ngày chạy, ngân sách điều chỉnh |

## 11. Checklist thực hành cho raw data này

- [ ] Kiểm tra 505 dòng có thật sự cùng grain (campaign / campaign × platform / snapshot) không.
- [ ] Kiểm tra `Campaign_ID` trùng và đối chiếu nội dung các dòng trùng.
- [ ] Chuẩn hóa `Platform`, `Status`, `Objective`, `Is_Holiday_Campaign`.
- [ ] Chuyển `Start_Date`, `End_Date` thành datetime; xác định trường hợp ngày lỗi.
- [ ] Kiểm tra `Duration_Days`, `Month`, `Quarter`, `Season` với ngày.
- [ ] Thống kê null từng cột, chia theo business meaning (missing, not applicable, chưa đo được).
- [ ] Đối chiếu `Budget_Util_%`, `Frequency`, `CTR_%`, `CPC_VND`, `CPL_VND`, `CPA_VND`, `ROAS` với công thức và sai số làm tròn.
- [ ] Xác minh mẫu số của `View_Rate_%`, `Lead_Rate_%`, `Conv_Rate_%`.
- [ ] Đánh dấu outlier thay vì tự động xóa: CTR > 100%, spend âm, reach > impressions, ROAS bất thường.
- [ ] Xác định `Revenue_VND` và `ROI_%` là metric theo định nghĩa nào trước khi viết insight.

## 12. Gợi ý code Python và SQL để kiểm tra công thức

**Python (pandas):**

```python
import numpy as np

# Với dữ liệu gốc đã được đọc vào DataFrame df
# Dùng np.nan nếu mẫu số bằng 0 hoặc bị thiếu.
df['ctr_recalculated_pct'] = (
    df['Clicks'] / df['Impressions'].replace(0, np.nan) * 100
)
df['roas_recalculated'] = (
    df['Revenue_VND'] / df['Spend_VND'].replace(0, np.nan)
)

# Kiểm tra mức chênh so với số liệu được cung cấp,
# chưa kết luận chênh lệch là lỗi khi chưa biết cách làm tròn.
print((df['CTR_%'] - df['ctr_recalculated_pct']).abs().describe())
```

**SQL (PostgreSQL):**

```sql
SELECT
    campaign_id,
    100.0 * clicks / NULLIF(impressions, 0) AS ctr_recalculated_pct,
    revenue_vnd / NULLIF(spend_vnd, 0) AS roas_recalculated
FROM marketing_campaigns;
```

> **Lưu ý:** Đoạn SQL giả định bạn đã import dữ liệu và chuẩn hóa tên cột thành chữ thường. `NULLIF` giúp tránh lỗi chia cho 0. Nếu nhập dữ liệu mà vẫn dùng tên cột có chữ hoa hoặc ký tự `%`, tên phải được quote đúng cách.

---

**Bài luyện tư duy ngắn:** Hai campaign cùng doanh thu 100 triệu, campaign A chi 20 triệu và campaign B chi 40 triệu. A có ROAS tốt hơn, nhưng bạn có đủ bằng chứng để chuyển hết ngân sách từ B sang A không? Tại sao?
