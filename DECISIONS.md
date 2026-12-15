# Qərar Jurnalı — M2026201228 (Kitabxana Domeni)

## 1. Dənəvərlik (Grain) və Ulduz Sxemi
- act_events cədvəlində bir sətir bir götürmə (götürmə) hadisəsini (event_id) göstərir.
- Cəmi 25 000 hadisə yükləndi; 	otal_amount dəyərini dim_items.price * quantity əsasında hesabladım və DECIMAL(10, 2) tipində saxladım.
- Dörd ölçü cədvəli ayırdım: dim_date (365 gün), dim_branch (3 filial: Nəsimi, Yasamal, Xətai), dim_people (oxucular) və dim_items (300 kitab).

## 2. SCD Type 2 Strategiyası (dim_people)
- Oxucuların filial (ranch) və abunə planı (standart / premium) dəyişikliklərini itirməmək üçün dim_people cədvəlində SCD Type 2 tətbiq etdim.
- Dəyişiklik baş verdikdə köhnə versiyanın alid_to tarixini changed_at - 1 gün edib is_current = FALSE qoydum, yeni versiyanı alid_from = changed_at, alid_to = 9999-12-31, is_current = TRUE kimi əlavə etdim.
- Nəticədə dim_people cədvəlində 800 əsas oxucu və 56 əlavə versiya olmaqla cəmi 856 sətir yarandı.
- Fakt cədvəlini doldurarkən hadisə tarixinin (event_date) düşdüyü alid_from <= event_date <= valid_to aralığına uyğun person_key seçdim ki, keçmiş götürmələr köhnə filial/plan versiyasına bağlı qalsın.

## 3. Alternativlər və Niyə Seçilmədi
- **SCD Type 1:** Sadəcə sətri üzərinə yazsaydım, məsələn oxucu_8-in 2026-08-31-ə qədər Yasamaldakı 1281.49 məbləğli əməliyyatları sonrakı Xətai filialına aid görünərdi; tarixi analitika pozulardı.
- **Sətir-sətir pd.read_sql / 	o_sql:** pply_scd2.py daxilində dim_branch, dim_items və dim_people məlumatlarını lüğət/siyahı kimi yaddaşda oxuyub uyğunlaşdırdım ki, hər 25 000 sətir üçün təkrar bazaya sorğu getməsin.

## 4. Təhlükəsizlik (SQL Injection)
- İstifadəçi/xarici girişin birbaşa -string ilə SQL mətninə birləşdirilməsi Nəsimi' OR '1'='1 tipli girişlə bütün 856 sətrin sayının sızmasına səbəb olur.
- SQLAlchemy 	ext(...) və :branch_name parametri istifadə etdikdə daxil olan mətn yalnız dəyər kimi ötürülür və sorğunun məntiqi dəyişmir.
