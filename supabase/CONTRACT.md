# Kontrak Database NOCVLA

Daftar tabel, view, dan RPC yang boleh dipakai `nocvla_admin` dan `nocvla_web`. Aplikasi memanggil Supabase langsung dengan publishable key.

Kondisi per 2026-11-04.

## Status lingkungan

| Bagian | Staging (`MyConfig.prod = false`) | Production (`MyConfig.prod = true`) |
|---|---|---|
| Tabel utama dan storage | Ada | Ada |
| RLS baru, `is_admin()`, dan login admin | Aktif | **Belum** |
| Tabel dan RPC order WhatsApp | Ada | **Belum** |

Migrasi ada di `supabase/migrations/`. Aturan akses dan RPC order di dokumen ini baru berlaku di staging, sampai migrasinya dinaikkan ke production.

## Admin

Admin masuk lewat Supabase Auth. Akun admin punya `app_metadata.role = 'admin'`, dan `public.is_admin()` memeriksanya dari token login.

## Tabel

Semua tabel punya `id uuid`. Kolom `created_at` dan `updated_at` tidak ditulis ulang di bawah. `m_product_color` dan `t_athlete` memakai nama `update_at`.

### Data katalog: publik baca, admin tulis

| Tabel | Kolom |
|---|---|
| `m_products` | `name`, `description`, `shopee_url`, `tiktok_url`, `tokopedia_url`, `product_type_id`, `is_featured`, `featured_sort_order` (urutan featured, NULL bila tidak featured, maksimal 4 diatur admin), `badge`, `subtitle`, `material`, `care_text`, `size_chart_url` (path di bucket `products`) |
| `m_product_color` | `product_id`, `name`, `hex`, `description` |
| `m_product_features` | `product_id`, `icon` (`layers`, `shirt`, `drop`, `collar`, `bolt`, `shield`, `stitch`, `feather`), `title`, `description`, `sort_order` |
| `m_product_images` | `product_color_id`, `image_url`, `sort_order` (terkecil = foto utama) |
| `m_product_stock` | `product_color_id`, `size`, `qty`, `price`, `sort_order` |
| `m_product_type` | `name`, `value`, `is_active`, `sort_order` |
| `m_banners` | `image_url`, `title`, `description`, `eyebrow`, `cta_product_id`, `start_date`, `end_date`, `sort_order`, `is_active` |
| `m_series` | `label`, `title`, `description`, `image_url`, `product_id`, `sort_order`, `is_active` |
| `m_training_focus` | `name`, `sort_order`, `is_active` |
| `m_faq` | `question`, `answer`, `sort_order`, `is_active` |
| `m_contact_topic` | `name`, `sort_order`, `is_active` |
| `m_athlete` | `picture`, `code`, `name`, `is_active` |
| `t_athlete` | `athlete_id`, `product_id`, `link_aff_shopee`, `link_aff_tktkshop`, `link_aff_tokped` |
| `m_early_access_images` | `image_url`, `sort_order` |
| `m_configurations` | `name`, `value` |

Kunci `m_configurations`: `LINK_DISCORD`, `WA_NUMBER`, `WA_TEMPLATE`, `INSTAGRAM`, `TIKTOK`, `CONTACT_EMAIL`, `DEFAULT_MARKETPLACE_URL`, `SHOPEE_URL`, `TIKTOK_SHOP_URL`, `TOKOPEDIA_URL`, `ABOUT_EYEBROW`, `ABOUT_TITLE`, `ABOUT_DESCRIPTION`, `ABOUT_IMAGE` (path di bucket `banners`, hero halaman Tentang), `ABOUT_STORY_EYEBROW`, `ABOUT_STORY_TITLE`, `ABOUT_STORY_BODY` (paragraf dipisah baris kosong), `ABOUT_STORY_IMAGE_1`, `ABOUT_STORY_IMAGE_2`, `ABOUT_MISSION`, `ABOUT_VISION`, `ABOUT_VALUES`, `ABOUT_CRAFT_EYEBROW`, `ABOUT_CRAFT_TITLE`, `ABOUT_CRAFT_1_TITLE` sampai `ABOUT_CRAFT_4_TITLE` dan `ABOUT_CRAFT_1_DESC` sampai `ABOUT_CRAFT_4_DESC`, `ABOUT_CTA_TITLE`, `ORDER_GUIDE` (accordion Cara order di detail produk, satu baris satu poin), `CONTACT_EYEBROW`, `CONTACT_TITLE`, `CONTACT_DESCRIPTION` (judul halaman Kontak), `EARLY_ACCESS_EYEBROW`, `EARLY_ACCESS_TITLE`, `EARLY_ACCESS_DESCRIPTION`, `EARLY_ACCESS_IMAGE` (path di bucket `banners`, latar halaman gate `/drop`). Baru `LINK_DISCORD` yang berisi nilai. Semua kunci ini bisa dibaca publik, jadi jangan menyimpan data rahasia di sini.

### Akses terbatas

| Tabel | Kolom | Akses |
|---|---|---|
| `m_athlete_application` | `name`, `email`, `phone`, `instagram_username`, `tiktok_username`, `youtube_username`, `city`, `training_focus`, `reason`, `photo_path`, `status` | `email` tidak lagi diisi form Katalog. `tiktok_username` dan `youtube_username` opsional. `photo_path` menunjuk bucket privat `applications` (publik hanya unggah, admin baca lewat signed URL). Publik hanya bisa kirim dengan status `pending`. Baca dan ubah khusus admin |
| `m_athlete_profile` | `athlete_id` (PK, FK `m_athlete`, cascade), `application_id`, `phone`, `city`, `instagram_username`, `tiktok_username`, `youtube_username`, `training_focus` | Khusus admin. Dipisah dari `m_athlete` karena `m_athlete` dibaca publik. Diisi otomatis saat Approve pendaftaran, bisa diedit di Admin → Atlet |
| `t_contact_messages` | `name`, `contact`, `topic`, `message`, `status` (`unread`, `read`) | Publik hanya bisa kirim dengan status `unread` (maks 3 per kontak per 24 jam, 30 per jam). Baca dan ubah khusus admin |
| `m_app_settings` | `is_early_access`, `early_access_end_at`, `early_access_password` (hash bcrypt) | Khusus admin |
| `t_wa_orders` | `code`, `customer_name`, `customer_phone`, `address`, `athlete_id`, `subtotal`, `discount`, `shipping_fee`, `courier`, `awb`, `status`, `stock_deducted`, `paid_at` | Baca khusus admin, tulis lewat RPC |
| `t_wa_order_items` | `order_id`, `product_id`, `color_id`, `product_name`, `color_name`, `size`, `qty`, `unit_price` | Baca khusus admin, tulis lewat RPC |

Status order: `new`, `awaiting_payment`, `paid`, `shipped`, `done`, `cancelled`.

Simpan produk membuat ulang baris warna, jadi ID warna bisa berubah. Karena itu item order menyimpan salinan nama produk, warna, ukuran, dan harga.

## View

| View | Kolom | Akses |
|---|---|---|
| `v_early_access_status` | `is_early_access`, `early_access_end_at` | Publik |

## RPC

| RPC | Parameter | Balikan | Akses |
|---|---|---|---|
| `check_early_access_password` | `input_password text` | `boolean` | Publik |
| `application_limit_ok` | `p_phone text` | `boolean` (batas 3 kiriman per nomor per 24 jam, 30 per jam untuk seluruh form; juga dipaksakan trigger saat insert) | Publik |
| `set_early_access_password` | `new_password text` | - | Admin |
| `create_wa_order` | `p_items jsonb`, `p_athlete_code text`, `p_customer_name text`, `p_customer_phone text`, `p_address text` | `{ code, wa_text }` | Publik |
| `update_wa_order` | `p_id uuid`, `p_shipping_fee numeric`, `p_courier text`, `p_awb text`, `p_status text` | - | Admin |
| `mark_order_paid` | `p_id uuid` | - | Admin, stok berkurang |
| `cancel_order` | `p_id uuid` | - | Admin, stok kembali bila sudah dibayar |
| `is_admin` | - | `boolean` | Dipakai policy |

`p_items` berbentuk `[{ "color_id": uuid, "size": text, "qty": int }]`. Hanya `p_items` yang wajib. Harga dihitung di server, dan kode atlet yang valid memberi diskon 8% untuk produk yang di-assign ke atlet itu. RPC menolak pesanan bila stok tidak cukup.

`update_wa_order` tidak menerima status `paid` dan `cancelled`, karena keduanya punya RPC sendiri.

## Storage

Bucket `products`, `athletes`, `banners`, dan `early_access`. Baca publik, tulis khusus admin.

URL gambar: `{API_URL}/{API_STORAGE}/{image_url}`. Nilai `image_url` sudah berisi nama bucket, misalnya `products/nama-file.png`.

## Belum ada

Rencana di `_docs` yang belum dibuat. Jangan memakainya sebelum dokumen ini diperbarui.

| Area | Yang belum ada |
|---|---|
| Produk | `v_catalog`, `m_product_size`, `slug`, `status`, `archived_at`, `series_label`, dan `kind` |
| Fitur dan featured | `m_features`, `m_featured` (sekarang memakai `m_products.is_featured`) |
| Atlet | `validate_athlete_code`, `submit_athlete_application`, `approve_athlete_application`, `reject_athlete_application`, `instagram`, `archived_at`, `review_note`, dan `reviewed_at` |
| Order | `v_product_sold` |
| Banner | `image_mobile_url`, `cta_type`, `cta_ref` |
| Early access | `v_early_access_public`, `verify_early_access` (sekarang memakai `v_early_access_status` dan `check_early_access_password`), rate limit |
| Storage | Bucket `size-charts` (size chart memakai bucket `products`) |
