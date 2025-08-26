class Order < ApplicationRecord
  belongs_to :user, optional: true # Permettre les commandes sans utilisateur connecté
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :total, presence: true, numericality: { greater_than: 0 }
  validates :delivery_address, :phone, presence: true
  validates :status, inclusion: { in: %w[pending confirmed processing shipped delivered cancelled] }
  
  # Valider le nom et email pour les clients non connectés
  validates :customer_name, presence: true, unless: :user_id?
  validates :customer_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, unless: :user_id?

  before_create :generate_order_number

  enum :status, {
    pending: 'pending',
    confirmed: 'confirmed',
    processing: 'processing', 
    shipped: 'shipped',
    delivered: 'delivered',
    cancelled: 'cancelled'
  }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) }

  def can_be_cancelled?
    %w[pending confirmed].include?(status)
  end

  def formatted_total
    "#{total.to_f} FCFA"
  end

  def customer_name
    # Retourner le nom du client s'il est connecté, sinon le nom saisi
    user_id? ? user.full_name : read_attribute(:customer_name)
  end

  def customer_email
    # Retourner l'email du client s'il est connecté, sinon l'email saisi
    user_id? ? user.email : read_attribute(:customer_email)
  end

  def total_items
    order_items.sum(:quantity)
  end

  def guest_order?
    user_id.nil?
  end

  private

  def generate_order_number
    self.order_number = "CMD-#{Date.current.strftime('%Y%m%d')}-#{SecureRandom.hex(4).upcase}"
  end
end