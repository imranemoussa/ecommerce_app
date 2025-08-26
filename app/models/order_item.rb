class OrderItem < ApplicationRecord
 belongs_to :order
  belongs_to :product

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :price, presence: true, numericality: { greater_than: 0 }

  def total_price
    quantity * price
  end

  def formatted_total_price
    "#{total_price.to_f} FCFA"
  end

  def formatted_unit_price
    "#{price.to_f} FCFA"
  end
end
