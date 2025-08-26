class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :carts, dependent: :destroy
  has_many :orders, dependent: :destroy

  validates :first_name, :last_name, presence: true
  
  def admin?
    admin
  end

  def name
    "#{first_name} #{last_name}"
  end

  def current_cart
    # Trouver le panier actuel ou en créer un nouveau
    carts.where(user: self).last || carts.create
  end
end