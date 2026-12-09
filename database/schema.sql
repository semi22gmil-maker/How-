-- Waleed & Brothers store schema. MySQL 5.7+/MariaDB 10.3+
CREATE DATABASE IF NOT EXISTS waleed_store CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE waleed_store;

CREATE TABLE IF NOT EXISTS admins (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('owner','manager') NOT NULL DEFAULT 'owner',
  active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS settings (
  setting_key VARCHAR(100) PRIMARY KEY,
  setting_value TEXT NOT NULL
) ENGINE=InnoDB;
INSERT IGNORE INTO settings (setting_key,setting_value) VALUES
('store_name','وليد مشعل وإخوانه للذهب والإلكترونيات'),
('store_name_en','Waleed & Brothers Gold & Electronics'),
('address','الشارع العام، جوار أمن ريدة، ريدة'),
('phone_primary','777447272'),('phone_secondary','771927801'),('whatsapp','777447272'),
('hours','يومياً من 8 صباحاً حتى 10 مساءً'),('currency','YER'),('delivery_fee','0'),('tax_percent','0'),
('exchange_USD','0'),('exchange_SAR','0');
CREATE TABLE IF NOT EXISTS categories (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(160) NOT NULL,
  name_en VARCHAR(160) NULL,
  slug VARCHAR(180) NOT NULL UNIQUE,
  section ENUM('gold','electronics','general') NOT NULL DEFAULT 'electronics',
  description TEXT NULL,
  image VARCHAR(255) NULL,
  sort_order INT NOT NULL DEFAULT 0,
  active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS products (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(80) NOT NULL UNIQUE,
  category_id BIGINT UNSIGNED NULL,
  name VARCHAR(220) NOT NULL,
  name_en VARCHAR(220) NULL,
  description TEXT NULL,
  price DECIMAL(14,2) NOT NULL DEFAULT 0,
  old_price DECIMAL(14,2) NULL,
  currency CHAR(3) NOT NULL DEFAULT 'YER',
  quantity INT UNSIGNED NOT NULL DEFAULT 0,
  condition_label VARCHAR(80) NULL,
  warranty VARCHAR(160) NULL,
  is_gold TINYINT(1) NOT NULL DEFAULT 0,
  featured TINYINT(1) NOT NULL DEFAULT 0,
  active TINYINT(1) NOT NULL DEFAULT 1,
  views INT UNSIGNED NOT NULL DEFAULT 0,
  sold INT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
  INDEX idx_products_active_price (active,price), INDEX idx_products_category (category_id),
  FULLTEXT INDEX ft_products (name,name_en,description,sku)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS product_images (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT UNSIGNED NOT NULL,
  image_path VARCHAR(255) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  CONSTRAINT fk_image_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS product_attributes (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id BIGINT UNSIGNED NOT NULL,
  attribute_name VARCHAR(120) NOT NULL,
  attribute_value VARCHAR(255) NOT NULL,
  CONSTRAINT fk_attr_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  INDEX idx_attr_lookup(attribute_name,attribute_value)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS gold_details (
  product_id BIGINT UNSIGNED PRIMARY KEY,
  karat TINYINT UNSIGNED NOT NULL,
  weight_grams DECIMAL(10,3) NOT NULL,
  size_label VARCHAR(80) NULL,
  making_charge DECIMAL(14,2) NOT NULL DEFAULT 0,
  gold_color VARCHAR(80) NULL,
  CONSTRAINT fk_gold_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS gold_prices (
  karat TINYINT UNSIGNED PRIMARY KEY,
  price_per_gram DECIMAL(14,2) NOT NULL DEFAULT 0,
  making_default DECIMAL(14,2) NOT NULL DEFAULT 0,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;
INSERT IGNORE INTO gold_prices (karat,price_per_gram,making_default) VALUES (24,0,0),(21,0,0),(18,0,0),(14,0,0);
CREATE TABLE IF NOT EXISTS currencies (
  code CHAR(3) PRIMARY KEY, name VARCHAR(80) NOT NULL, symbol VARCHAR(12) NOT NULL
) ENGINE=InnoDB;
INSERT IGNORE INTO currencies VALUES ('YER','Yemeni Rial','ر.ي'),('USD','US Dollar','$'),('SAR','Saudi Riyal','ر.س');
CREATE TABLE IF NOT EXISTS exchange_rates (
  code CHAR(3) PRIMARY KEY, yer_per_unit DECIMAL(14,4) NOT NULL DEFAULT 0,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;
INSERT IGNORE INTO exchange_rates (code,yer_per_unit) VALUES ('USD',0),('SAR',0);
CREATE TABLE IF NOT EXISTS customers (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(160) NOT NULL, phone VARCHAR(40) NOT NULL, address TEXT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, UNIQUE KEY uniq_customer_phone(phone)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS orders (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_number VARCHAR(32) NOT NULL UNIQUE,
  customer_id BIGINT UNSIGNED NULL,
  customer_name VARCHAR(160) NOT NULL, phone VARCHAR(40) NOT NULL, address TEXT NOT NULL,
  notes TEXT NULL, subtotal DECIMAL(14,2) NOT NULL, delivery_fee DECIMAL(14,2) NOT NULL DEFAULT 0,
  tax_amount DECIMAL(14,2) NOT NULL DEFAULT 0, total DECIMAL(14,2) NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'YER', status ENUM('new','accepted','rejected','processing','completed','cancelled') NOT NULL DEFAULT 'new',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
  INDEX idx_order_status(status,created_at)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS order_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT UNSIGNED NOT NULL, product_id BIGINT UNSIGNED NULL,
  product_name VARCHAR(220) NOT NULL, sku VARCHAR(80) NOT NULL,
  quantity INT UNSIGNED NOT NULL, unit_price DECIMAL(14,2) NOT NULL, line_total DECIMAL(14,2) NOT NULL,
  CONSTRAINT fk_item_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_item_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS inventory_movements (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, product_id BIGINT UNSIGNED NOT NULL,
  change_qty INT NOT NULL, note VARCHAR(255) NULL, admin_id BIGINT UNSIGNED NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_move_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  CONSTRAINT fk_move_admin FOREIGN KEY (admin_id) REFERENCES admins(id) ON DELETE SET NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS activity_logs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, admin_id BIGINT UNSIGNED NULL,
  action VARCHAR(160) NOT NULL, details TEXT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_log_admin FOREIGN KEY (admin_id) REFERENCES admins(id) ON DELETE SET NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS contact_messages (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, name VARCHAR(160) NOT NULL, phone VARCHAR(40) NULL,
  email VARCHAR(190) NULL, message TEXT NOT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS discounts (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, product_id BIGINT UNSIGNED NOT NULL,
  old_price DECIMAL(14,2) NOT NULL, new_price DECIMAL(14,2) NOT NULL,
  starts_at DATETIME NULL, ends_at DATETIME NULL,
  CONSTRAINT fk_discount_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS product_reviews (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, product_id BIGINT UNSIGNED NOT NULL,
  customer_name VARCHAR(160) NOT NULL, rating TINYINT UNSIGNED NOT NULL, review TEXT NULL,
  approved TINYINT(1) NOT NULL DEFAULT 0, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS roles (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, name VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS permissions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, code VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS role_permissions (
  role_id BIGINT UNSIGNED NOT NULL, permission_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY(role_id,permission_id),
  CONSTRAINT fk_rp_role FOREIGN KEY(role_id) REFERENCES roles(id) ON DELETE CASCADE,
  CONSTRAINT fk_rp_permission FOREIGN KEY(permission_id) REFERENCES permissions(id) ON DELETE CASCADE
) ENGINE=InnoDB;
