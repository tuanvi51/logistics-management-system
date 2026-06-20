# BÁO CÁO ĐÁNH GIÁ HIỆU NĂNG TRUY VẤN CSDL LOGISTICS

Báo cáo này được tự động tạo ra bởi công cụ `BenchmarkApp` (Java) kết nối trực tiếp đến cơ sở dữ liệu PostgreSQL thực tế.

## 1. LÝ THUYẾT TỐI ƯU HÓA HỆ THỐNG
*   **Seq Scan (Quét tuần tự):** RDBMS phải quét qua từng dòng của bảng dữ liệu để tìm kiếm kết quả. Thích hợp cho bảng nhỏ nhưng cực kỳ chậm khi dữ liệu lớn ($O(N)$).
*   **Index Scan (Quét qua chỉ mục):** Sử dụng cấu trúc cây B-Tree để tìm kiếm bản ghi nhanh chóng, giúp giảm số lượng trang dữ liệu cần đọc từ ổ đĩa ($O(\log N)$).
*   **Chỉ mục trên khóa ngoại:** Tối ưu hóa các liên kết `JOIN` bằng việc loại bỏ Seq Scan trên bảng con, giúp hệ thống mở rộng tải ổn định khi dữ liệu lên hàng triệu bản ghi.

## 2. BẢNG THỐNG KÊ HIỆU NĂNG THỰC TẾ (LATENCY BENCHMARK)
| Tên truy vấn | Số lần chạy thử | Thời gian trung bình (ms) |
| :--- | :---: | :---: |
| Query 1: Tra cứu Timeline đơn hàng (JOIN đơn giản) | 10 | 8.303 ms |
| Query 2: Đối soát công nợ khách hàng (Sử dụng VIEW v_bao_cao_doanh_thu_khach_hang) | 10 | 1.400 ms |
| Query 3: Truy vết hành trình các chặng (Sử dụng VIEW v_hanh_trinh_chi_tiet) | 10 | 2.413 ms |
| Query 4: Thống kê hiệu suất Tài xế & Xe | 10 | 0.891 ms |
| Query 5: Báo cáo sự cố kèm trách nhiệm (Nhiều JOIN phức tạp) | 10 | 1.463 ms |

## 3. CHI TIẾT KẾ HOẠCH THỰC THI (QUERY EXECUTION PLANS)
### Query 1: Tra cứu Timeline đơn hàng (JOIN đơn giản)
```text
Sort  (cost=19.71..19.71 rows=2 width=638) (actual time=0.070..0.073 rows=4.00 loops=1)
  Sort Key: s.thoi_gian_su_kien
  Sort Method: quicksort  Memory: 25kB
  Buffers: shared hit=3
  ->  Hash Join  (cost=8.17..19.70 rows=2 width=638) (actual time=0.057..0.064 rows=4.00 loops=1)
        Hash Cond: (s.ma_van_don = v.ma_van_don)
        Buffers: shared hit=3
        ->  Seq Scan on su_kien_theo_doi s  (cost=0.00..11.20 rows=120 width=576) (actual time=0.021..0.023 rows=12.00 loops=1)
              Buffers: shared hit=1
        ->  Hash  (cost=8.16..8.16 rows=1 width=94) (actual time=0.026..0.026 rows=1.00 loops=1)
              Buckets: 1024  Batches: 1  Memory Usage: 9kB
              Buffers: shared hit=2
              ->  Index Scan using van_don_ma_theo_doi_key on van_don v  (cost=0.14..8.16 rows=1 width=94) (actual time=0.021..0.022 rows=1.00 loops=1)
                    Index Cond: ((ma_theo_doi)::text = 'VĐ-HN-HCMC-001'::text)
                    Index Searches: 1
                    Buffers: shared hit=2
Planning Time: 0.620 ms
Execution Time: 0.163 ms

```

### Query 2: Đối soát công nợ khách hàng (Sử dụng VIEW v_bao_cao_doanh_thu_khach_hang)
```text
Sort  (cost=38.69..38.76 rows=30 width=896) (actual time=0.109..0.115 rows=20.00 loops=1)
  Sort Key: v_bao_cao_doanh_thu_khach_hang.tong_doanh_thu_da_thue DESC
  Sort Method: quicksort  Memory: 26kB
  Buffers: shared hit=2
  ->  Subquery Scan on v_bao_cao_doanh_thu_khach_hang  (cost=37.28..37.95 rows=30 width=896) (actual time=0.080..0.095 rows=20.00 loops=1)
        Buffers: shared hit=2
        ->  HashAggregate  (cost=37.28..37.65 rows=30 width=984) (actual time=0.079..0.091 rows=20.00 loops=1)
              Group Key: k.ma_khach_hang
              Batches: 1  Memory Usage: 32kB
              Buffers: shared hit=2
              ->  Hash Right Join  (cost=10.68..27.65 rows=550 width=892) (actual time=0.039..0.060 rows=34.00 loops=1)
                    Hash Cond: (h.ma_khach_hang = k.ma_khach_hang)
                    Buffers: shared hit=2
                    ->  Seq Scan on hoa_don h  (cost=0.00..15.50 rows=550 width=52) (actual time=0.006..0.009 rows=31.00 loops=1)
                          Buffers: shared hit=1
                    ->  Hash  (cost=10.30..10.30 rows=30 width=856) (actual time=0.022..0.025 rows=20.00 loops=1)
                          Buckets: 1024  Batches: 1  Memory Usage: 10kB
                          Buffers: shared hit=1
                          ->  Seq Scan on khach_hang k  (cost=0.00..10.30 rows=30 width=856) (actual time=0.012..0.016 rows=20.00 loops=1)
                                Buffers: shared hit=1
Planning Time: 0.154 ms
Execution Time: 0.190 ms

```

### Query 3: Truy vết hành trình các chặng (Sử dụng VIEW v_hanh_trinh_chi_tiet)
```text
Sort  (cost=27.63..27.65 rows=8 width=634) (actual time=0.107..0.109 rows=3.00 loops=1)
  Sort Key: c.thoi_gian_khoi_hanh
  Sort Method: quicksort  Memory: 25kB
  Buffers: shared hit=32
  ->  Nested Loop Left Join  (cost=5.02..27.51 rows=8 width=634) (actual time=0.078..0.098 rows=3.00 loops=1)
        Buffers: shared hit=32
        ->  Nested Loop Left Join  (cost=4.88..25.61 rows=8 width=1004) (actual time=0.069..0.086 rows=3.00 loops=1)
              Buffers: shared hit=26
              ->  Nested Loop Left Join  (cost=4.73..23.66 rows=8 width=962) (actual time=0.062..0.075 rows=3.00 loops=1)
                    Buffers: shared hit=20
                    ->  Nested Loop Left Join  (cost=4.59..21.77 rows=8 width=560) (actual time=0.054..0.065 rows=3.00 loops=1)
                          Buffers: shared hit=14
                          ->  Nested Loop  (cost=4.45..19.88 rows=8 width=158) (actual time=0.048..0.055 rows=3.00 loops=1)
                                Buffers: shared hit=10
                                ->  Nested Loop  (cost=4.30..17.68 rows=8 width=94) (actual time=0.035..0.037 rows=3.00 loops=1)
                                      Buffers: shared hit=4
                                      ->  Index Scan using van_don_ma_theo_doi_key on van_don v  (cost=0.14..8.16 rows=1 width=94) (actual time=0.019..0.019 rows=1.00 loops=1)
                                            Index Cond: ((ma_theo_doi)::text = 'VĐ-HN-HCMC-001'::text)
                                            Index Searches: 1
                                            Buffers: shared hit=2
                                      ->  Bitmap Heap Scan on chi_tiet_chang ct  (cost=4.16..9.50 rows=2 width=32) (actual time=0.014..0.015 rows=3.00 loops=1)
                                            Recheck Cond: (v.ma_van_don = ma_van_don)
                                            Heap Blocks: exact=1
                                            Buffers: shared hit=2
                                            ->  Bitmap Index Scan on idx_chi_tiet_chang_van_don  (cost=0.00..4.16 rows=2 width=0) (actual time=0.003..0.003 rows=3.00 loops=1)
                                                  Index Cond: (ma_van_don = v.ma_van_don)
                                                  Index Searches: 1
                                                  Buffers: shared hit=1
                                ->  Index Scan using chang_van_chuyen_pkey on chang_van_chuyen c  (cost=0.15..0.27 rows=1 width=96) (actual time=0.004..0.005 rows=1.00 loops=3)
                                      Index Cond: (ma_chang = ct.ma_chang)
                                      Index Searches: 3
                                      Buffers: shared hit=6
                          ->  Index Scan using kho_pkey on kho k_di  (cost=0.14..0.24 rows=1 width=434) (actual time=0.002..0.002 rows=0.67 loops=3)
                                Index Cond: (ma_kho = c.ma_kho_xuat_phat)
                                Index Searches: 2
                                Buffers: shared hit=4
                    ->  Index Scan using kho_pkey on kho k_den  (cost=0.14..0.24 rows=1 width=434) (actual time=0.003..0.003 rows=1.00 loops=3)
                          Index Cond: (ma_kho = c.ma_kho_dich)
                          Index Searches: 3
                          Buffers: shared hit=6
              ->  Index Scan using phuong_tien_pkey on phuong_tien p  (cost=0.15..0.24 rows=1 width=74) (actual time=0.003..0.003 rows=1.00 loops=3)
                    Index Cond: (ma_phuong_tien = c.ma_phuong_tien)
                    Index Searches: 3
                    Buffers: shared hit=6
        ->  Index Scan using tai_xe_pkey on tai_xe t  (cost=0.14..0.24 rows=1 width=434) (actual time=0.003..0.003 rows=1.00 loops=3)
              Index Cond: (ma_tai_xe = c.ma_tai_xe)
              Index Searches: 3
              Buffers: shared hit=6
Planning Time: 1.351 ms
Execution Time: 0.212 ms

```

### Query 4: Thống kê hiệu suất Tài xế & Xe
```text
Sort  (cost=90.08..91.60 rows=610 width=618) (actual time=0.087..0.089 rows=12.00 loops=1)
  Sort Key: (count(CASE WHEN (c.trang_thai = 'hoan_thanh'::dm_trang_thai_chang) THEN 1 ELSE NULL::integer END)) DESC
  Sort Method: quicksort  Memory: 26kB
  Buffers: shared hit=3
  ->  HashAggregate  (cost=55.75..61.85 rows=610 width=618) (actual time=0.069..0.075 rows=12.00 loops=1)
        Group Key: t.bang_lai, p.bien_so
        Batches: 1  Memory Usage: 49kB
        Buffers: shared hit=3
        ->  Hash Right Join  (cost=29.44..49.66 rows=610 width=614) (actual time=0.049..0.060 rows=16.00 loops=1)
              Hash Cond: (c.ma_tai_xe = t.ma_tai_xe)
              Buffers: shared hit=3
              ->  Seq Scan on chang_van_chuyen c  (cost=0.00..16.10 rows=610 width=20) (actual time=0.003..0.004 rows=16.00 loops=1)
                    Buffers: shared hit=1
              ->  Hash  (cost=28.69..28.69 rows=60 width=610) (actual time=0.037..0.038 rows=12.00 loops=1)
                    Buckets: 1024  Batches: 1  Memory Usage: 10kB
                    Buffers: shared hit=2
                    ->  Hash Right Join  (cost=11.35..28.69 rows=60 width=610) (actual time=0.026..0.034 rows=12.00 loops=1)
                          Hash Cond: (p.ma_phuong_tien = t.ma_phuong_tien)
                          Buffers: shared hit=2
                          ->  Seq Scan on phuong_tien p  (cost=0.00..14.90 rows=490 width=74) (actual time=0.003..0.004 rows=12.00 loops=1)
                                Buffers: shared hit=1
                          ->  Hash  (cost=10.60..10.60 rows=60 width=568) (actual time=0.014..0.015 rows=12.00 loops=1)
                                Buckets: 1024  Batches: 1  Memory Usage: 10kB
                                Buffers: shared hit=1
                                ->  Seq Scan on tai_xe t  (cost=0.00..10.60 rows=60 width=568) (actual time=0.007..0.010 rows=12.00 loops=1)
                                      Buffers: shared hit=1
Planning Time: 0.139 ms
Execution Time: 0.134 ms

```

### Query 5: Báo cáo sự cố kèm trách nhiệm (Nhiều JOIN phức tạp)
```text
Sort  (cost=129.89..131.39 rows=600 width=1004) (actual time=0.117..0.120 rows=5.00 loops=1)
  Sort Key: s.muc_do DESC, s.thoi_gian_bao_cao DESC
  Sort Method: quicksort  Memory: 25kB
  Buffers: shared hit=6
  ->  Hash Left Join  (cost=78.12..102.20 rows=600 width=1004) (actual time=0.099..0.111 rows=5.00 loops=1)
        Hash Cond: (c.ma_phuong_tien = p.ma_phuong_tien)
        Buffers: shared hit=6
        ->  Hash Left Join  (cost=57.10..79.59 rows=600 width=962) (actual time=0.085..0.094 rows=5.00 loops=1)
              Hash Cond: (c.ma_tai_xe = t.ma_tai_xe)
              Buffers: shared hit=5
              ->  Hash Left Join  (cost=45.75..66.63 rows=600 width=560) (actual time=0.069..0.077 rows=5.00 loops=1)
                    Hash Cond: (s.ma_chang = c.ma_chang)
                    Buffers: shared hit=4
                    ->  Hash Join  (cost=22.02..41.32 rows=600 width=544) (actual time=0.052..0.058 rows=5.00 loops=1)
                          Hash Cond: (v.ma_khach_hang = kh.ma_khach_hang)
                          Buffers: shared hit=3
                          ->  Hash Join  (cost=11.35..28.96 rows=600 width=142) (actual time=0.027..0.031 rows=5.00 loops=1)
                                Hash Cond: (s.ma_van_don = v.ma_van_don)
                                Buffers: shared hit=2
                                ->  Seq Scan on su_co s  (cost=0.00..16.00 rows=600 width=64) (actual time=0.003..0.004 rows=5.00 loops=1)
                                      Buffers: shared hit=1
                                ->  Hash  (cost=10.60..10.60 rows=60 width=110) (actual time=0.015..0.015 rows=31.00 loops=1)
                                      Buckets: 1024  Batches: 1  Memory Usage: 11kB
                                      Buffers: shared hit=1
                                      ->  Seq Scan on van_don v  (cost=0.00..10.60 rows=60 width=110) (actual time=0.004..0.008 rows=31.00 loops=1)
                                            Buffers: shared hit=1
                          ->  Hash  (cost=10.30..10.30 rows=30 width=434) (actual time=0.017..0.017 rows=20.00 loops=1)
                                Buckets: 1024  Batches: 1  Memory Usage: 10kB
                                Buffers: shared hit=1
                                ->  Seq Scan on khach_hang kh  (cost=0.00..10.30 rows=30 width=434) (actual time=0.008..0.011 rows=20.00 loops=1)
                                      Buffers: shared hit=1
                    ->  Hash  (cost=16.10..16.10 rows=610 width=48) (actual time=0.009..0.010 rows=16.00 loops=1)
                          Buckets: 1024  Batches: 1  Memory Usage: 10kB
                          Buffers: shared hit=1
                          ->  Seq Scan on chang_van_chuyen c  (cost=0.00..16.10 rows=610 width=48) (actual time=0.003..0.005 rows=16.00 loops=1)
                                Buffers: shared hit=1
              ->  Hash  (cost=10.60..10.60 rows=60 width=434) (actual time=0.008..0.008 rows=12.00 loops=1)
                    Buckets: 1024  Batches: 1  Memory Usage: 9kB
                    Buffers: shared hit=1
                    ->  Seq Scan on tai_xe t  (cost=0.00..10.60 rows=60 width=434) (actual time=0.003..0.005 rows=12.00 loops=1)
                          Buffers: shared hit=1
        ->  Hash  (cost=14.90..14.90 rows=490 width=74) (actual time=0.007..0.007 rows=12.00 loops=1)
              Buckets: 1024  Batches: 1  Memory Usage: 9kB
              Buffers: shared hit=1
              ->  Seq Scan on phuong_tien p  (cost=0.00..14.90 rows=490 width=74) (actual time=0.003..0.005 rows=12.00 loops=1)
                    Buffers: shared hit=1
Planning Time: 0.505 ms
Execution Time: 0.198 ms

```

