class Product < ApplicationRecord
  include PgSearch::Model
  
  belongs_to :category
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :destroy
  has_many_attached :images
  
  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :sku, uniqueness: true, allow_blank: true
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }
  
  # Configuration pg_search SANS order_within_rank pour éviter les conflits
  multisearchable against: [:name, :description, :sku]
  
  pg_search_scope :search_by_full_text,
    against: {
      name: 'A',
      description: 'B',
      sku: 'C'
    },
    associated_against: {
      category: [:name, :description]
    },
    using: {
      tsearch: {
        prefix: true,
        any_word: true,
        dictionary: "french"
      }
    }
    # ORDER BY supprimé pour éviter le conflit avec DISTINCT
  
  # Scope de recherche simple sans DISTINCT problématique
  scope :search_simple, ->(query) {
    return all if query.blank?
    
    left_joins(:category).where(
      "products.name ILIKE ? OR products.description ILIKE ? OR products.sku ILIKE ? OR categories.name ILIKE ?", 
      "%#{query}%", "%#{query}%", "%#{query}%", "%#{query}%"
    )
  }
  
  scope :active, -> { where(active: true) }
  scope :featured, -> { where(featured: true) }
  scope :in_stock, -> { where('stock_quantity > 0') }
  scope :by_category, ->(category) { where(category: category) }
  scope :price_range, ->(min, max) { where(price: min..max) }
  scope :sort_by_price_asc, -> { order(:price) }
  scope :sort_by_price_desc, -> { order(price: :desc) }
  scope :sort_by_name, -> { order(:name) }
  scope :sort_by_newest, -> { order(created_at: :desc) }
  
  # Scope pour recherche avec catégories SANS distinct
  scope :with_categories_search, ->(query) {
    return all if query.blank?
    
    includes(:category).where(
      "products.name ILIKE ? OR products.description ILIKE ? OR products.sku ILIKE ? OR categories.name ILIKE ?", 
      "%#{query}%", "%#{query}%", "%#{query}%", "%#{query}%"
    ).references(:category)
  }
  
  before_validation :generate_sku, if: -> { sku.blank? }
  after_save :update_pg_search_document
  
  def to_param
    "#{id}-#{name.parameterize}"
  end
  
  def in_stock?
    stock_quantity > 0
  end
  
  def out_of_stock?
    !in_stock?
  end
  
  def main_image
    images.attached? ? images.first : nil
  end
  
  def formatted_price
    "#{price.to_f} FCFA"
  end
  
  private
  
  def generate_sku
    self.sku = "PRD-#{SecureRandom.hex(4).upcase}"
  end
  
  def update_pg_search_document
    PgSearch::Multisearch.rebuild(self) if persisted?
  rescue => e
    Rails.logger.error "Erreur mise à jour pg_search pour Product #{id}: #{e.message}"
  end
end