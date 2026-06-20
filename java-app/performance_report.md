# BÁO CÁO ĐÁNH GIÁ HIỆU NĂNG TRUY VẤN CSDL LOGISTICS

Báo cáo này được tự động tạo ra bởi công cụ `BenchmarkApp` (Java) kết nối trực tiếp đến cơ sở dữ liệu PostgreSQL thực tế.

## 1. LÝ THUYẾT TỐI ƯU HÓA HỆ THỐNG
*   **Seq Scan (Quét tuần tự):** RDBMS phải quét qua từng dòng của bảng dữ liệu để tìm kiếm kết quả. Thích hợp cho bảng nhỏ nhưng cực kỳ chậm khi dữ liệu lớn ($O(N)$).
*   **Index Scan (Quét qua chỉ mục):** Sử dụng cấu trúc cây B-Tree để tìm kiếm bản ghi nhanh chóng, giúp giảm số lượng trang dữ liệu cần đọc từ ổ đĩa ($O(\log N)$).
*   **Chỉ mục trên khóa ngoại:** Tối ưu hóa các liên kết `JOIN` bằng việc loại bỏ Seq Scan trên bảng con, giúp hệ thống mở rộng tải ổn định khi dữ liệu lên hàng triệu bản ghi.

## 2. BẢNG THỐNG KÊ HIỆU NĂNG THỰC TẾ (LATENCY BENCHMARK)
| Tên truy vấn | Số lần chạy thử | Thời gian trung bình (ms) |
| :--- | :---: | :---: |
| Query 1: Tra cứu Timeline đơn hàng (JOIN đơn giản) | 10 | 1.316 ms |
| Query 2: Đối soát công nợ khách hàng (Sử dụng VIEW v_bao_cao_doanh_thu_khach_hang) | 10 | 0.654 ms |
| Query 3: Truy vết hành trình các chặng (Sử dụng VIEW v_hanh_trinh_chi_tiet) | 10 | 1.407 ms |
| Query 4: Thống kê hiệu suất Tài xế & Xe | 10 | 0.578 ms |
| Query 5: Báo cáo sự cố kèm trách nhiệm (Nhiều JOIN phức tạp) | 10 | 0.866 ms |

## 3. CHI TIẾT KẾ HOẠCH THỰC THI (QUERY EXECUTION PLANS)
### Query 1: Tra cứu Timeline đơn hàng (JOIN đơn giản)
```text
Sort  (cost=19.71..19.71 rows=2 width=638) (actual time=0.027..0.028 rows=5 loops=1)
  Sort Key: s.thoi_gian_su_kien
  Sort Method: quicksort  Memory: 25kB
  ->  Hash Join  (cost=8.17..19.70 rows=2 width=638) (actual time=0.020..0.023 rows=5 loops=1)
        Hash Cond: (s.ma_van_don = v.ma_van_don)
        ->  Seq Scan on su_kien_theo_doi s  (cost=0.00..11.20 rows=120 width=576) (actual time=0.004..0.005 rows=14 loops=1)
        ->  Hash  (cost=8.16..8.16 rows=1 width=94) (actual time=0.011..0.011 rows=1 loops=1)
              Buckets: 1024  Batches: 1  Memory Usage: 9kB
              ->  Index Scan using van_don_ma_theo_doi_key on van_don v  (cost=0.14..8.16 rows=1 width=94) (actual time=0.010..0.010 rows=1 loops=1)
                    Index Cond: ((ma_theo_doi)::text = 'VĐ-HN-DN-003'::text)
Planning Time: 0.075 ms
Execution Time: 0.041 ms

```

### Query 2: Đối soát công nợ khách hàng (Sử dụng VIEW v_bao_cao_doanh_thu_khach_hang)
```text
Sort  (cost=38.69..38.76 rows=30 width=896) (actual time=0.060..0.061 rows=20 loops=1)
  Sort Key: v_bao_cao_doanh_thu_khach_hang.tong_doanh_thu_da_thue DESC
  Sort Method: quicksort  Memory: 26kB
  ->  Subquery Scan on v_bao_cao_doanh_thu_khach_hang  (cost=37.28..37.95 rows=30 width=896) (actual time=0.044..0.050 rows=20 loops=1)
        ->  HashAggregate  (cost=37.28..37.65 rows=30 width=984) (actual time=0.043..0.049 rows=20 loops=1)
              Group Key: k.ma_khach_hang
              Batches: 1  Memory Usage: 32kB
              ->  Hash Right Join  (cost=10.68..27.65 rows=550 width=892) (actual time=0.021..0.031 rows=33 loops=1)
                    Hash Cond: (h.ma_khach_hang = k.ma_khach_hang)
                    ->  Seq Scan on hoa_don h  (cost=0.00..15.50 rows=550 width=52) (actual time=0.003..0.004 rows=30 loops=1)
                    ->  Hash  (cost=10.30..10.30 rows=30 width=856) (actual time=0.013..0.013 rows=20 loops=1)
                          Buckets: 1024  Batches: 1  Memory Usage: 10kB
                          ->  Seq Scan on khach_hang k  (cost=0.00..10.30 rows=30 width=856) (actual time=0.006..0.008 rows=20 loops=1)
Planning Time: 0.145 ms
Execution Time: 0.109 ms

```

### Query 3: Truy vết hành trình các chặng (Sử dụng VIEW v_hanh_trinh_chi_tiet)
```text
Sort  (cost=27.63..27.65 rows=8 width=634) (actual time=0.046..0.046 rows=3 loops=1)
  Sort Key: c.thoi_gian_khoi_hanh
  Sort Method: quicksort  Memory: 25kB
  ->  Nested Loop Left Join  (cost=5.02..27.51 rows=8 width=634) (actual time=0.033..0.043 rows=3 loops=1)
        ->  Nested Loop Left Join  (cost=4.88..25.61 rows=8 width=1004) (actual time=0.030..0.038 rows=3 loops=1)
              ->  Nested Loop Left Join  (cost=4.73..23.66 rows=8 width=962) (actual time=0.027..0.034 rows=3 loops=1)
                    ->  Nested Loop Left Join  (cost=4.59..21.77 rows=8 width=560) (actual time=0.025..0.030 rows=3 loops=1)
                          ->  Nested Loop  (cost=4.45..19.88 rows=8 width=158) (actual time=0.021..0.024 rows=3 loops=1)
                                ->  Nested Loop  (cost=4.30..17.68 rows=8 width=94) (actual time=0.017..0.018 rows=3 loops=1)
                                      ->  Index Scan using van_don_ma_theo_doi_key on van_don v  (cost=0.14..8.16 rows=1 width=94) (actual time=0.009..0.010 rows=1 loops=1)
                                            Index Cond: ((ma_theo_doi)::text = 'VĐ-HN-DN-003'::text)
                                      ->  Bitmap Heap Scan on chi_tiet_chang ct  (cost=4.16..9.50 rows=2 width=32) (actual time=0.006..0.006 rows=3 loops=1)
                                            Recheck Cond: (v.ma_van_don = ma_van_don)
                                            Heap Blocks: exact=1
                                            ->  Bitmap Index Scan on idx_chi_tiet_chang_van_don  (cost=0.00..4.16 rows=2 width=0) (actual time=0.001..0.001 rows=3 loops=1)
                                                  Index Cond: (ma_van_don = v.ma_van_don)
                                ->  Index Scan using chang_van_chuyen_pkey on chang_van_chuyen c  (cost=0.15..0.27 rows=1 width=96) (actual time=0.001..0.001 rows=1 loops=3)
                                      Index Cond: (ma_chang = ct.ma_chang)
                          ->  Index Scan using kho_pkey on kho k_di  (cost=0.14..0.24 rows=1 width=434) (actual time=0.001..0.001 rows=1 loops=3)
                                Index Cond: (ma_kho = c.ma_kho_xuat_phat)
                    ->  Index Scan using kho_pkey on kho k_den  (cost=0.14..0.24 rows=1 width=434) (actual time=0.001..0.001 rows=1 loops=3)
                          Index Cond: (ma_kho = c.ma_kho_dich)
              ->  Index Scan using phuong_tien_pkey on phuong_tien p  (cost=0.15..0.24 rows=1 width=74) (actual time=0.001..0.001 rows=1 loops=3)
                    Index Cond: (ma_phuong_tien = c.ma_phuong_tien)
        ->  Index Scan using tai_xe_pkey on tai_xe t  (cost=0.14..0.24 rows=1 width=434) (actual time=0.001..0.001 rows=1 loops=3)
              Index Cond: (ma_tai_xe = c.ma_tai_xe)
Planning Time: 0.693 ms
Execution Time: 0.100 ms

```

### Query 4: Thống kê hiệu suất Tài xế & Xe
```text
Sort  (cost=90.08..91.60 rows=610 width=618) (actual time=0.053..0.054 rows=12 loops=1)
  Sort Key: (count(CASE WHEN (c.trang_thai = 'hoan_thanh'::dm_trang_thai_chang) THEN 1 ELSE NULL::integer END)) DESC
  Sort Method: quicksort  Memory: 26kB
  ->  HashAggregate  (cost=55.75..61.85 rows=610 width=618) (actual time=0.046..0.049 rows=12 loops=1)
        Group Key: t.ma_tai_xe, p.bien_so
        Batches: 1  Memory Usage: 49kB
        ->  Hash Right Join  (cost=29.44..49.66 rows=610 width=614) (actual time=0.034..0.040 rows=17 loops=1)
              Hash Cond: (c.ma_tai_xe = t.ma_tai_xe)
              ->  Seq Scan on chang_van_chuyen c  (cost=0.00..16.10 rows=610 width=20) (actual time=0.002..0.003 rows=17 loops=1)
              ->  Hash  (cost=28.69..28.69 rows=60 width=610) (actual time=0.028..0.028 rows=12 loops=1)
                    Buckets: 1024  Batches: 1  Memory Usage: 10kB
                    ->  Hash Right Join  (cost=11.35..28.69 rows=60 width=610) (actual time=0.017..0.022 rows=12 loops=1)
                          Hash Cond: (p.ma_phuong_tien = t.ma_phuong_tien)
                          ->  Seq Scan on phuong_tien p  (cost=0.00..14.90 rows=490 width=74) (actual time=0.002..0.003 rows=12 loops=1)
                          ->  Hash  (cost=10.60..10.60 rows=60 width=568) (actual time=0.009..0.010 rows=12 loops=1)
                                Buckets: 1024  Batches: 1  Memory Usage: 10kB
                                ->  Seq Scan on tai_xe t  (cost=0.00..10.60 rows=60 width=568) (actual time=0.005..0.006 rows=12 loops=1)
Planning Time: 0.104 ms
Execution Time: 0.087 ms

```

### Query 5: Báo cáo sự cố kèm trách nhiệm (Nhiều JOIN phức tạp)
```text
Sort  (cost=129.89..131.39 rows=600 width=1004) (actual time=0.076..0.077 rows=5 loops=1)
  Sort Key: s.muc_do DESC, s.thoi_gian_bao_cao DESC
  Sort Method: quicksort  Memory: 25kB
  ->  Hash Left Join  (cost=78.12..102.20 rows=600 width=1004) (actual time=0.067..0.071 rows=5 loops=1)
        Hash Cond: (c.ma_phuong_tien = p.ma_phuong_tien)
        ->  Hash Left Join  (cost=57.10..79.59 rows=600 width=962) (actual time=0.052..0.056 rows=5 loops=1)
              Hash Cond: (c.ma_tai_xe = t.ma_tai_xe)
              ->  Hash Left Join  (cost=45.75..66.63 rows=600 width=560) (actual time=0.040..0.044 rows=5 loops=1)
                    Hash Cond: (s.ma_chang = c.ma_chang)
                    ->  Hash Join  (cost=22.02..41.32 rows=600 width=544) (actual time=0.030..0.032 rows=5 loops=1)
                          Hash Cond: (v.ma_khach_hang = kh.ma_khach_hang)
                          ->  Hash Join  (cost=11.35..28.96 rows=600 width=142) (actual time=0.015..0.017 rows=5 loops=1)
                                Hash Cond: (s.ma_van_don = v.ma_van_don)
                                ->  Seq Scan on su_co s  (cost=0.00..16.00 rows=600 width=64) (actual time=0.003..0.003 rows=5 loops=1)
                                ->  Hash  (cost=10.60..10.60 rows=60 width=110) (actual time=0.008..0.008 rows=30 loops=1)
                                      Buckets: 1024  Batches: 1  Memory Usage: 11kB
                                      ->  Seq Scan on van_don v  (cost=0.00..10.60 rows=60 width=110) (actual time=0.002..0.004 rows=30 loops=1)
                          ->  Hash  (cost=10.30..10.30 rows=30 width=434) (actual time=0.010..0.010 rows=20 loops=1)
                                Buckets: 1024  Batches: 1  Memory Usage: 10kB
                                ->  Seq Scan on khach_hang kh  (cost=0.00..10.30 rows=30 width=434) (actual time=0.005..0.006 rows=20 loops=1)
                    ->  Hash  (cost=16.10..16.10 rows=610 width=48) (actual time=0.006..0.006 rows=17 loops=1)
                          Buckets: 1024  Batches: 1  Memory Usage: 10kB
                          ->  Seq Scan on chang_van_chuyen c  (cost=0.00..16.10 rows=610 width=48) (actual time=0.003..0.004 rows=17 loops=1)
              ->  Hash  (cost=10.60..10.60 rows=60 width=434) (actual time=0.008..0.008 rows=12 loops=1)
                    Buckets: 1024  Batches: 1  Memory Usage: 9kB
                    ->  Seq Scan on tai_xe t  (cost=0.00..10.60 rows=60 width=434) (actual time=0.002..0.003 rows=12 loops=1)
        ->  Hash  (cost=14.90..14.90 rows=490 width=74) (actual time=0.007..0.007 rows=12 loops=1)
              Buckets: 1024  Batches: 1  Memory Usage: 9kB
              ->  Seq Scan on phuong_tien p  (cost=0.00..14.90 rows=490 width=74) (actual time=0.004..0.005 rows=12 loops=1)
Planning Time: 0.253 ms
Execution Time: 0.126 ms

```

