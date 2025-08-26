class Category < ApplicationRecord
  include PgSearch::Model
  
  has_many :products, dependent: :destroy
  
  validates :name, presence: true, uniqueness: true
  
  multisearchable against: [:name, :description]
  
  # Configuration SANS order_within_rank
  pg_search_scope :search_by_name,
    against: [:name, :description],
    using: {
      tsearch: {
        prefix: true,
        any_word: true,
        dictionary: "french"
      }
    }
  
  scope :search_simple, ->(query) {
    return all if query.blank?
    
    where("categories.name ILIKE ? OR categories.description ILIKE ?", 
          "%#{query}%", "%#{query}%")
  }
  
  # SOLUTION: Scope corrigé sans GROUP BY pour éviter le conflit avec pg_search
  scope :with_products, -> { 
    where(id: Product.active.select(:category_id).distinct)
  }
  
  # Alternative si vous avez besoin de compter les produits
  scope :with_products_count, -> {
    select('categories.*, COUNT(products.id) as products_count')
      .left_joins(:products)
      .where(products: { active: true })
      .group('categories.id')
  }
  
  after_save :update_pg_search_document
  
  def to_param
    "#{id}-#{name.parameterize}"
  end
  
  # Méthode d'instance pour obtenir le nombre de produits actifs
  def active_products_count
    products.active.count
  end
  
  private
  
  def update_pg_search_document
    PgSearch::Multisearch.rebuild(self) if persisted?
  rescue => e
    Rails.logger.error "Erreur mise à jour pg_search pour Category #{id}: #{e.message}"
  end
end