import 'package:flutter/material.dart';

/// Kategori ikon seçenekleri için tekil bir seçenek.
class CategoryIconOption {
  const CategoryIconOption({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Kategori oluşturma/düzenleme sırasında kullanıcıya sunulan
/// sabit ikon havuzu.
///
/// Değerler literal [IconData] sabitleridir; bu, Flutter'ın icon
/// tree-shaking mekanizmasıyla uyumluluk için zorunludur.
const List<CategoryIconOption> categoryIconOptions = [
  CategoryIconOption(icon: Icons.chair_outlined, label: 'Mobilya'),
  CategoryIconOption(icon: Icons.kitchen_outlined, label: 'Mutfak'),
  CategoryIconOption(
    icon: Icons.local_laundry_service_outlined,
    label: 'Beyaz Eşya',
  ),
  CategoryIconOption(icon: Icons.tv_outlined, label: 'Elektronik'),
  CategoryIconOption(icon: Icons.checkroom_outlined, label: 'Tekstil'),
  CategoryIconOption(icon: Icons.bathtub_outlined, label: 'Banyo'),
  CategoryIconOption(icon: Icons.local_florist_outlined, label: 'Dekorasyon'),
  CategoryIconOption(icon: Icons.lightbulb_outline, label: 'Aydınlatma'),
  CategoryIconOption(icon: Icons.cleaning_services_outlined, label: 'Temizlik'),
  CategoryIconOption(
    icon: Icons.dinner_dining_outlined,
    label: 'Yemek Takımları',
  ),
  CategoryIconOption(
    icon: Icons.soup_kitchen_outlined,
    label: 'Pişirme Gereçleri',
  ),
  CategoryIconOption(icon: Icons.blender_outlined, label: 'Küçük Ev Aletleri'),
  CategoryIconOption(icon: Icons.local_bar_outlined, label: 'Cam Ürünler'),
  CategoryIconOption(
    icon: Icons.restaurant_outlined,
    label: 'Çatal Kaşık Bıçak',
  ),
  CategoryIconOption(
    icon: Icons.inventory_2_outlined,
    label: 'Saklama Ürünleri',
  ),
  CategoryIconOption(icon: Icons.dry_cleaning_outlined, label: 'Ev Tekstili'),
  CategoryIconOption(icon: Icons.bed_outlined, label: 'Yatak Odası'),
  CategoryIconOption(icon: Icons.weekend_outlined, label: 'Oturma Odası'),
  CategoryIconOption(
    icon: Icons.table_restaurant_outlined,
    label: 'Yemek Odası',
  ),
  CategoryIconOption(icon: Icons.door_front_door_outlined, label: 'Antre'),
  CategoryIconOption(icon: Icons.balcony_outlined, label: 'Balkon & Bahçe'),
  CategoryIconOption(icon: Icons.soap_outlined, label: 'Banyo Aksesuarları'),
  CategoryIconOption(
    icon: Icons.countertops_outlined,
    label: 'Mutfak Aksesuarları',
  ),
  CategoryIconOption(icon: Icons.table_bar_outlined, label: 'Sofra Düzeni'),
  CategoryIconOption(icon: Icons.checklist_outlined, label: 'Organizasyon'),
  CategoryIconOption(icon: Icons.warehouse_outlined, label: 'Depolama'),
  CategoryIconOption(icon: Icons.dry_outlined, label: 'Beyaz Eşyalar'),
  CategoryIconOption(icon: Icons.iron_outlined, label: 'Ütü'),
  CategoryIconOption(icon: Icons.spa_outlined, label: 'Kişisel Bakım'),
  CategoryIconOption(icon: Icons.security_outlined, label: 'Güvenlik'),
  CategoryIconOption(icon: Icons.hub_outlined, label: 'Akıllı Ev'),
  CategoryIconOption(icon: Icons.palette_outlined, label: 'Hobi'),
  CategoryIconOption(icon: Icons.desk_outlined, label: 'Ofis'),
  CategoryIconOption(icon: Icons.hotel_outlined, label: 'Misafir Odası'),
  CategoryIconOption(icon: Icons.child_friendly_outlined, label: 'Bebek Odası'),
  CategoryIconOption(icon: Icons.pets_outlined, label: 'Evcil Hayvan'),
  CategoryIconOption(icon: Icons.category_outlined, label: 'Diğer'),
  CategoryIconOption(
    icon: Icons.local_fire_department_outlined,
    label: 'Ocak / Tava',
  ),
  CategoryIconOption(
    icon: Icons.microwave_outlined,
    label: 'Fırın / Tost Makinesi',
  ),
  CategoryIconOption(icon: Icons.egg_outlined, label: 'Pişirme Malzemesi'),
  CategoryIconOption(icon: Icons.wallpaper_outlined, label: 'Duvar Süsü'),
  CategoryIconOption(
    icon: Icons.auto_awesome_outlined,
    label: 'Süsleme / Aksesuar',
  ),
  CategoryIconOption(
    icon: Icons.emoji_objects_outlined,
    label: 'Mum / Ambiyans',
  ),
];
