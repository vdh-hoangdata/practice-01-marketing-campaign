# Marketing Campaign Performance Analysis (Python · SQL Server · Power BI BSC)

Dự án phân tích hiệu suất **500 chiến dịch Marketing** (giai đoạn `01/2023 – 12/2024`, `41` trường dữ liệu) xuyên suốt quy trình Data Analyst: từ **EDA & Làm sạch dữ liệu** bằng Python, **Kiểm chứng chất lượng (Data Quality Audit)**, **Truy vấn chẩn đoán T-SQL trên SSMS**, đến thiết kế **Power BI Dashboard theo mô hình Balanced Scorecard (BSC)** và xuất báo cáo quản trị.

- **Công cụ sử dụng:** Python (`pandas`, `numpy`, `matplotlib`, `python-docx`), Microsoft SQL Server (SSMS / T-SQL), Power BI Desktop (`BSC_Marketing_Campaign.pbix`, `17` DAX measures).
- **Báo cáo tổng hợp Word:** [Marketing_Campaign_Performance_Report.docx](Marketing_Campaign_Performance_Report.docx)

---

## 1. Quy trình thực hiện (Workflow)

1. **EDA & Data Cleaning ([EDA_analyze.ipynb](EDA_analyze.ipynb)):**
   - Khám phá 505 dòng thô từ [data/02_RAW_DATA.xlsx](data/02_RAW_DATA.xlsx) dựa trên từ điển dữ liệu [Marketing_Campaign_Data_Dictionary.md](Marketing_Campaign_Data_Dictionary.md).
   - Loại bỏ `5` dòng trùng `Campaign_ID` (`505 → 500`), chuẩn hóa biến phân loại (`Platform`, `Status`, `Objective`, `Campaign_Manager`), parse ngày tháng (`Start_Date`, `End_Date`), xử lý outlier (`CTR > 50%`, `ROI_%` ngược dấu/vô lý) và suy ngược chính xác giá trị thiếu từ công thức gốc → xuất [data/02_CLEANED_BY_ME.xlsx](data/02_CLEANED_BY_ME.xlsx).
2. **Data Quality Audit ([Compare_Cleaned_Data.ipynb](Compare_Cleaned_Data.ipynb) · [Comparison_Cleaned_Data_Report.md](Comparison_Cleaned_Data_Report.md)):**
   - Đối chiếu 6 bước giữa bản tự làm sạch (`02_CLEANED_BY_ME.xlsx`) và bản tham chiếu (`03_CLEANED_DATA.xlsx`).
   - Chứng minh bản tham chiếu bị **over-imputation** (ép điền `0` và `median`), gây thất thoát `2,585.2 tỷ VND` doanh thu và làm lệch `135 lần` giá trị `Median CPL` (`60,656đ` → `448đ`), từ đó chốt `02_CLEANED_BY_ME.xlsx` làm nguồn chuẩn (*Single Source of Truth*).
3. **Diagnostic & Ad-hoc Analysis ([marketing_campaign_analysis.sql](marketing_campaign_analysis.sql)):**
   - Tổng hợp `20` truy vấn T-SQL (`Q1–Q20`) chạy trực tiếp trên **SSMS (SQL Server 2016+)** bao quát KPI tổng thể, tần suất (`Campaign_Manager`, `Target_City`, `Brand`), hiệu suất theo kênh/định dạng (`RANK() OVER`), xu hướng tháng MoM% (`LAG() OVER`), và danh sách rủi ro.
4. **Power BI BSC Dashboard ([BSC_Marketing_Campaign.pbix](BSC_Marketing_Campaign.pbix) · [PowerBI_Dashboard_Guide_And_Insights.md](PowerBI_Dashboard_Guide_And_Insights.md)):**
   - Xây dựng mô hình dữ liệu (`43` cột, `17` DAX measures dùng `DIVIDE` lọc tập giao non-blank) và 3 trang báo cáo chuẩn Balanced Scorecard, đóng gói sẵn dữ liệu trong file `.pbix`.

---

## 2. Kết quả & Insight nổi bật (Key Findings)

| Chỉ số toàn hệ thống | Giá trị | Ghi chú phân tích |
|---|---:|---|
| **Tổng chiến dịch (`Campaigns`)** | `500` | `0` trùng lặp `Campaign_ID` |
| **Tổng chi phí thực tế (`Spend`)** | `98.78 tỷ VND` | Giải ngân `81.2%` trên `122.24 tỷ` Budget |
| **Tổng doanh thu (`Revenue`)** | `59.22 nghìn tỷ VND` | Đỉnh `2024-11` (`9.07T`), đáy `2024-02` (`46.3 tỷ`) |
| **Weighted ROAS (All / Paid)** | `596.31x` / `23.97x` | `Median ROAS` toàn bộ chỉ `18.40x` |
| **Weighted CTR / Conv Rate** | `11.00%` / `5.28%` | `4.18 tỷ` Impressions · `24.27 triệu` Conversions |
| **Weighted CPC / CPL / CPA** | `222đ` / `6,032đ` / `4,223đ` | `CPL` chỉ tính trên `253` chiến dịch có `Leads > 0` |

- **Phân tầng kênh & bẫy trung bình:** `Email` (`4,423.58x`) và `SMS` (`1,102.79x`) tạo ra **`96.8%` tổng doanh thu** (`57.32T`) với chỉ **`20.7%` chi phí** (`20.4 tỷ`). Nếu tách riêng `8` kênh **Paid Media**, mặt bằng `Weighted ROAS` thực tế là **`23.97x`**.
- **Tối ưu phân bổ Paid Media:** Nhóm `YouTube` (`11.13 tỷ`, `8.39x`), `Google Display` (`10.24 tỷ`, `8.38x`) và `Programmatic` (`8.33 tỷ`, `5.54x`) đang chi **`29.7 tỷ`** nhưng hiệu suất thấp và `CPL` cao (`78K–112Kđ`). Ngược lại, `Google Search` (`46.53x`), `TikTok` (`42.52x`) và `Zalo` (`35.31x`, `CPL 23Kđ`) vượt trội rõ rệt.
- **Simpson's Paradox ở `Agency`:** Xếp hạng gộp đưa `Publicis Vietnam` lên #1 (`1,094.94x`), nhưng khi tách `Email/SMS` thì **`Leo Burnett`** mới là agency dẫn đầu kênh Paid Media (`41.24x`, `CPA 83,031đ`), còn `Dentsu Vietnam` thấp nhất (`12.54x`).
- **Địa bàn & Tệp khách hàng:** `Hải Phòng` chạy nhiều chiến dịch nhất (`103`, `20.6%`), `Hà Nội` mang lại doanh thu cao nhất (`13.01T`); `Premium Subscribers` (`3.85M`) và `Luxury Shoppers` (`3.80M`) dẫn đầu chuyển đổi.
- **Rủi ro vận hành:** Phát hiện `18` chiến dịch lỗ (`ROAS < 1`), `27` chiến dịch vượt ngân sách (tối đa `128.84%`), và `55` chiến dịch trạng thái `Draft`/`Pending`/`Cancelled` vẫn ghi nhận `11.60 tỷ` Spend.

---

## 3. Dashboard Preview (Power BI · Balanced Scorecard)

### Trang 1: `BSC1 · Financial Overview`
![BSC1 Financial Overview](img_dashboard/BSC1-finance.png)

### Trang 2: `BSC2 · Customer & Funnel`
![BSC2 Customer and Funnel](img_dashboard/BSC2-customer_funnel.png)

### Trang 3: `BSC3 · Process & Operations`
![BSC3 Process and Operations](img_dashboard/BSC3-process_ops.png)

---

## 4. Cấu trúc thư mục dự án

```text
01_Marketing_Campaign_Performance/
├── data/
│   ├── 01_GUIDE.xlsx                             # Hướng dẫn gốc của bộ dữ liệu
│   ├── 02_RAW_DATA.xlsx                          # Dữ liệu thô (505 dòng × 41 cột)
│   ├── 02_CLEANED_BY_ME.xlsx                     # Dữ liệu chuẩn sau khi tự làm sạch (500 dòng)
│   └── 03_CLEANED_DATA.xlsx                      # Dữ liệu làm sạch tham chiếu
├── img_dashboard/
│   ├── BSC1-finance.png                          # Ảnh chụp trang BSC1 - Financial
│   ├── BSC2-customer_funnel.png                  # Ảnh chụp trang BSC2 - Customer & Funnel
│   └── BSC3-process_ops.png                      # Ảnh chụp trang BSC3 - Process & Ops
├── BSC_Marketing_Campaign.pbix                   # Power BI Dashboard hoàn chỉnh (đã đóng gói dữ liệu & 17 DAX measures)
├── EDA_analyze.ipynb                             # Notebook EDA & Data Cleaning
├── Compare_Cleaned_Data.ipynb                    # Notebook đối chiếu 02_CLEANED_BY_ME vs 03_CLEANED_DATA
├── marketing_campaign_analysis.sql               # 20 truy vấn T-SQL cho SQL Server (SSMS)
├── Marketing_Campaign_Data_Dictionary.md         # Từ điển dữ liệu & lưu ý nghiệp vụ
├── Comparison_Cleaned_Data_Report.md             # Báo cáo Data Quality Audit
├── PowerBI_Dashboard_Guide_And_Insights.md       # Giải thích chi tiết chỉ số & insight Power BI
├── Marketing_Campaign_Performance_Report.docx    # Báo cáo tổng hợp kết quả (Word)
└── README.md
```

---

## 5. Hướng dẫn sử dụng nhanh

- **Python / Jupyter:** Mở [EDA_analyze.ipynb](EDA_analyze.ipynb) hoặc [Compare_Cleaned_Data.ipynb](Compare_Cleaned_Data.ipynb) và chạy tuần tự từng cell trên dữ liệu trong `data/`.
- **SQL Server (SSMS):** Import [data/02_CLEANED_BY_ME.xlsx](data/02_CLEANED_BY_ME.xlsx) thành bảng `dbo.marketing_campaigns` (hoặc `Ctrl+H` đổi tên bảng trong file), mở [marketing_campaign_analysis.sql](marketing_campaign_analysis.sql) và nhấn `F5` để chạy toàn bộ hoặc từng câu `Q1–Q20`.
- **Power BI Desktop:** Tải/clone repo về máy và double-click mở trực tiếp [BSC_Marketing_Campaign.pbix](BSC_Marketing_Campaign.pbix) bằng Power BI Desktop để tương tác ngay với cả 3 trang Balanced Scorecard (dữ liệu đã được đóng gói sẵn bên trong, không cần kết nối lại nguồn Excel).
