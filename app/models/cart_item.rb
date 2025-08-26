class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validate :product_available
  validate :sufficient_stock

  def total_price
    quantity * product.price
  end

  def formatted_total_price
    "#{total_price.to_f} FCFA"
  end

  private

  def product_available
    errors.add(:product, 'n\'est pas disponible') unless product&.active?
  end

  def sufficient_stock
    return unless product && quantity

    if quantity > product.stock_quantity
      errors.add(:quantity, "dépasse le stock disponible (#{product.stock_quantity})")
    end
  end
end
