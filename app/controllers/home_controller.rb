class HomeController < ApplicationController
  def index
    @featured_products = Product.active.featured.includes(:category, images_attachments: :blob).limit(8)
    @categories = Category.with_products.limit(6)
  end
end
