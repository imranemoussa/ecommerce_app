# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# db/seeds.rb

puts "🌱 Début du seeding..."

# Nettoyer les données existantes
puts "Nettoyage des données existantes..."
OrderItem.destroy_all
Order.destroy_all
CartItem.destroy_all
Cart.destroy_all
ProductImage.destroy_all
Product.destroy_all
Category.destroy_all
User.destroy_all

puts "✅ Données nettoyées"

# Créer les catégories
puts "Création des catégories..."
categories_data = [
  {
    name: "Électronique",
    description: "Smartphones, ordinateurs, accessoires électroniques et gadgets high-tech"
  },
  {
    name: "Mode & Vêtements", 
    description: "Vêtements homme, femme, enfant, chaussures et accessoires de mode"
  },
  {
    name: "Maison & Jardin",
    description: "Meubles, décoration, électroménager et outils de jardinage"
  },
  {
    name: "Beauté & Santé",
    description: "Cosmétiques, soins du corps, parfums et produits de bien-être"
  },
  {
    name: "Sport & Loisirs",
    description: "Équipements sportifs, fitness, jeux et loisirs créatifs"
  },
  {
    name: "Automobile",
    description: "Pièces détachées, accessoires auto et équipements véhicules"
  },
  {
    name: "Alimentation",
    description: "Produits alimentaires, boissons et spécialités locales"
  },
  {
    name: "Livres & Média",
    description: "Livres, magazines, films, musique et contenus éducatifs"
  }
]

categories = categories_data.map do |cat_data|
  Category.create!(cat_data)
end

puts "✅ #{categories.count} catégories créées"

# Créer les utilisateurs
puts "Création des utilisateurs..."

# Admin
admin = User.create!(
  email: "admin@ecommercepro.com",
  password: "password",
  password_confirmation: "password",
  first_name: "Admin",
  last_name: "EcommercePro",
  phone: "+227 20 12 34 56",
  address: "123 Avenue du Commerce, Niamey, Niger",
  admin: true
)

# Utilisateurs normaux
users_data = [
  {
    email: "marie.diallo@email.com",
    first_name: "Marie",
    last_name: "Diallo",
    phone: "+227 96 12 34 56",
    address: "Quartier Plateau, Niamey, Niger"
  },
  {
    email: "ibrahim.moussa@email.com", 
    first_name: "Ibrahim",
    last_name: "Moussa",
    phone: "+227 97 65 43 21",
    address: "Zone Industrielle, Niamey, Niger"
  },
  {
    email: "fatima.hassan@email.com",
    first_name: "Fatima", 
    last_name: "Hassan",
    phone: "+227 98 11 22 33",
    address: "Quartier Goudel, Niamey, Niger"
  },
  {
    email: "amadou.sani@email.com",
    first_name: "Amadou",
    last_name: "Sani", 
    phone: "+227 99 44 55 66",
    address: "Cite Caisse, Niamey, Niger"
  }
]

users = users_data.map do |user_data|
  User.create!(
    user_data.merge(
      password: "password",
      password_confirmation: "password"
    )
  )
end

users << admin
puts "✅ #{users.count} utilisateurs créés"

# Créer les produits
puts "Création des produits..."

products_data = [
  # Électronique
  {
    category: categories[0], # Électronique
    products: [
      {
        name: "iPhone 15 Pro Max 256GB",
        description: "Le dernier iPhone avec puce A17 Pro, appareil photo professionnel 48MP, écran Super Retina XDR 6,7 pouces. Design en titane premium avec USB-C.",
        price: 850000,
        stock_quantity: 15,
        sku: "IPHONE15PM256",
        featured: true
      },
      {
        name: "Samsung Galaxy S24 Ultra",
        description: "Smartphone premium avec S Pen intégré, écran Dynamic AMOLED 6,8 pouces, zoom optique 10x, batterie 5000mAh.",
        price: 750000,
        stock_quantity: 12,
        sku: "GALAXYS24U",
        featured: true
      },
      {
        name: "MacBook Air M3 13 pouces",
        description: "Ordinateur portable ultra-fin avec puce M3, 16GB RAM, SSD 512GB, autonomie jusqu'à 18h. Parfait pour la productivité.",
        price: 1200000,
        stock_quantity: 8,
        sku: "MACBOOKAIRM3",
        featured: true
      },
      {
        name: "AirPods Pro 3ème génération",
        description: "Écouteurs sans fil avec réduction de bruit active, son spatial, résistants à l'eau IPX4.",
        price: 185000,
        stock_quantity: 25,
        sku: "AIRPODSPRO3"
      },
      {
        name: "iPad Air 11 pouces M2",
        description: "Tablette haute performance avec puce M2, écran Liquid Retina, compatible Apple Pencil Pro.",
        price: 450000,
        stock_quantity: 10,
        sku: "IPADAIRM2"
      }
    ]
  },
  
  # Mode & Vêtements
  {
    category: categories[1], # Mode & Vêtements
    products: [
      {
        name: "Chemise en coton bio - Bleu ciel",
        description: "Chemise élégante 100% coton biologique, coupe moderne, idéale pour le bureau ou les occasions spéciales.",
        price: 25000,
        stock_quantity: 30,
        sku: "CHEMISE-BIO-BLEU"
      },
      {
        name: "Robe africaine Wax Premium",
        description: "Magnifique robe en tissu wax authentique, motifs traditionnels, coupe flatteuse. Tailles S à XL disponibles.",
        price: 45000,
        stock_quantity: 20,
        sku: "ROBE-WAX-PREM",
        featured: true
      },
      {
        name: "Costume 3 pièces - Noir",
        description: "Costume élégant veste, pantalon, gilet. Tissu premium, coupe moderne. Parfait pour les événements formels.",
        price: 85000,
        stock_quantity: 12,
        sku: "COSTUME-3P-NOIR"
      },
      {
        name: "Sneakers Lifestyle - Blanc/Rouge",
        description: "Baskets tendance en cuir synthétique, semelle confortable, design moderne. Unisexe du 36 au 45.",
        price: 35000,
        stock_quantity: 40,
        sku: "SNEAKER-WR"
      },
      {
        name: "Sac à main cuir véritable",
        description: "Sac élégant en cuir naturel, plusieurs compartiments, bandoulière amovible. Parfait pour le quotidien.",
        price: 55000,
        stock_quantity: 18,
        sku: "SAC-CUIR-NAT"
      }
    ]
  },

  # Maison & Jardin
  {
    category: categories[2], # Maison & Jardin
    products: [
      {
        name: "Canapé 3 places - Tissu Gris",
        description: "Canapé confortable en tissu déperlant, structure bois massif, coussins déhoussables. Style moderne scandinave.",
        price: 195000,
        stock_quantity: 5,
        sku: "CANAPE-3P-GRIS",
        featured: true
      },
      {
        name: "Table basse ronde - Bois de manguier",
        description: "Table basse authentique en bois de manguier massif, finition naturelle, pieds métal noir industriel.",
        price: 75000,
        stock_quantity: 8,
        sku: "TABLE-BASSE-MANGUIER"
      },
      {
        name: "Réfrigérateur 2 portes 350L",
        description: "Réfrigérateur éco-énergétique classe A++, technologie No Frost, compartiment fruits/légumes optimisé.",
        price: 285000,
        stock_quantity: 6,
        sku: "FRIGO-2P-350L"
      },
      {
        name: "Ensemble de jardin 6 places",
        description: "Table extensible + 6 chaises en aluminium et textilène, résistant aux intempéries, facile d'entretien.",
        price: 165000,
        stock_quantity: 4,
        sku: "JARDIN-6P-ALU"
      },
      {
        name: "Aspirateur sans fil 2-en-1",
        description: "Aspirateur balai et à main, batterie 35min, filtre HEPA, multiple surfaces. Léger et maniable.",
        price: 95000,
        stock_quantity: 15,
        sku: "ASPIR-2EN1-SF"
      }
    ]
  },

  # Beauté & Santé  
  {
    category: categories[3], # Beauté & Santé
    products: [
      {
        name: "Crème hydratante visage Karité Bio",
        description: "Crème nourrissante au beurre de karité du Burkina Faso, peaux sèches, 100% naturelle et bio.",
        price: 15000,
        stock_quantity: 35,
        sku: "CREME-KARITE-BIO",
        featured: true
      },
      {
        name: "Parfum Homme - Essence d'Afrique",
        description: "Fragrance masculine aux notes boisées et épicées, flacon 100ml, tenue longue durée.",
        price: 45000,
        stock_quantity: 22,
        sku: "PARFUM-H-AFRIQUE"
      },
      {
        name: "Kit manucure professionnel",
        description: "Set complet 12 pièces en acier inoxydable, étui en cuir, outils de qualité salon.",
        price: 28000,
        stock_quantity: 20,
        sku: "KIT-MANUCURE-PRO"
      },
      {
        name: "Huile de Moringa Pure 50ml",
        description: "Huile végétale 100% pure de graines de Moringa, anti-âge naturel, cheveux et peau.",
        price: 18000,
        stock_quantity: 30,
        sku: "HUILE-MORINGA-50ML"
      }
    ]
  },

  # Sport & Loisirs
  {
    category: categories[4], # Sport & Loisirs
    products: [
      {
        name: "Tapis de yoga antidérapant",
        description: "Tapis premium 6mm d'épaisseur, matériau écologique TPE, parfait grip, sac de transport inclus.",
        price: 22000,
        stock_quantity: 25,
        sku: "TAPIS-YOGA-PREMIUM"
      },
      {
        name: "Ballon de football FIFA Quality",
        description: "Ballon officiel en cuir synthétique, taille 5, parfait rebond et contrôle, résistant à l'usure.",
        price: 18000,
        stock_quantity: 40,
        sku: "BALLON-FOOT-FIFA",
        featured: true
      },
      {
        name: "Vélo VTT 21 vitesses",
        description: "VTT adulte cadre aluminium, freins à disque, suspension avant, roues 26 pouces. Idéal tout-terrain.",
        price: 185000,
        stock_quantity: 7,
        sku: "VTT-21V-26P"
      },
      {
        name: "Haltères ajustables 2x20kg", 
        description: "Paire d'haltères réglables de 5 à 20kg chacun, plaques en fonte, poignées antidérapantes.",
        price: 85000,
        stock_quantity: 12,
        sku: "HALTERES-ADJ-40KG"
      }
    ]
  },

  # Automobile
  {
    category: categories[5], # Automobile
    products: [
      {
        name: "Pneu 205/55 R16 91V",
        description: "Pneu tourisme haute qualité, excellent grip sur route sèche et mouillée, faible résistance au roulement.",
        price: 65000,
        stock_quantity: 20,
        sku: "PNEU-205-55-R16"
      },
      {
        name: "Kit d'outils auto 120 pièces",
        description: "Mallette complète avec clés, douilles, tournevis, pinces. Indispensable pour l'entretien automobile.",
        price: 55000,
        stock_quantity: 15,
        sku: "KIT-OUTILS-120P"
      },
      {
        name: "Batterie auto 12V 70Ah",
        description: "Batterie de démarrage haute performance, technologie plomb-calcium, 3 ans de garantie.",
        price: 85000,
        stock_quantity: 10,
        sku: "BATTERIE-12V-70AH"
      }
    ]
  },

  # Alimentation
  {
    category: categories[6], # Alimentation
    products: [
      {
        name: "Riz parfumé du Niger - 5kg",
        description: "Riz de qualité premium cultivé localement, grains longs parfumés, idéal pour tous vos plats.",
        price: 8500,
        stock_quantity: 50,
        sku: "RIZ-NIGER-5KG",
        featured: true
      },
      {
        name: "Miel de brousse pur - 500g",
        description: "Miel artisanal récolté dans la brousse nigérienne, 100% naturel, riche en saveurs authentiques.",
        price: 12000,
        stock_quantity: 30,
        sku: "MIEL-BROUSSE-500G"
      },
      {
        name: "Épices mélange Sahel - 200g",
        description: "Mélange traditionnel d'épices du Sahel, parfait pour vos plats mijotés et grillades.",
        price: 5500,
        stock_quantity: 40,
        sku: "EPICES-SAHEL-200G"
      }
    ]
  },

  # Livres & Média
  {
    category: categories[7], # Livres & Média
    products: [
      {
        name: "Histoire du Niger - Édition 2024",
        description: "Ouvrage complet sur l'histoire du Niger, des origines à nos jours. 450 pages richement illustrées.",
        price: 15000,
        stock_quantity: 25,
        sku: "LIVRE-HIST-NIGER"
      },
      {
        name: "Cahier d'apprentissage Hausa",
        description: "Méthode progressive pour apprendre le Hausa, avec CD audio inclus. Niveau débutant à intermédiaire.",
        price: 8000,
        stock_quantity: 30,
        sku: "CAHIER-HAUSA-CD"
      }
    ]
  }
]

all_products = []

products_data.each do |category_data|
  category = category_data[:category]
  puts "  Création des produits pour #{category.name}..."
  
  category_data[:products].each do |product_data|
    product = Product.create!(
      name: product_data[:name],
      description: product_data[:description], 
      price: product_data[:price],
      stock_quantity: product_data[:stock_quantity],
      sku: product_data[:sku],
      featured: product_data.fetch(:featured, false),
      category: category,
      active: true,
      meta_title: "#{product_data[:name]} - EcommercePro",
      meta_description: product_data[:description][0..155]
    )
    all_products << product
  end
end

puts "✅ #{all_products.count} produits créés"

# Créer quelques paniers pour les utilisateurs
puts "Création des paniers de test..."

users.first(3).each_with_index do |user, index|
  next if user.admin? # Skip admin
  
  cart = Cart.create!(user: user)
  
  # Ajouter quelques produits aléatoires au panier
  sample_products = all_products.sample(rand(2..4))
  sample_products.each do |product|
    CartItem.create!(
      cart: cart,
      product: product,
      quantity: rand(1..3)
    )
  end
  
  puts "  Panier créé pour #{user.full_name} (#{cart.cart_items.count} articles)"
end



puts ""
puts "🎉 Seeding terminé avec succès !"
puts ""
puts "📊 Résumé des données créées :"
puts "  • #{Category.count} catégories"
puts "  • #{User.count} utilisateurs (dont 1 admin)"
puts "  • #{Product.count} produits" 
puts "  • #{Cart.count} paniers"
puts "  • #{CartItem.count} articles dans les paniers"
puts "  • #{Order.count} commandes"
puts "  • #{OrderItem.count} articles commandés"
puts ""
puts "🔑 Compte administrateur :"
puts "  Email: admin@ecommercepro.com"
puts "  Mot de passe: password"
puts ""
puts "👤 Comptes utilisateurs test :"
users.reject(&:admin?).each do |user|
  puts "  Email: #{user.email} | Mot de passe: password"
end
puts ""
puts "✨ Vous pouvez maintenant tester votre application !"