class EnablePgTrgmExtension < ActiveRecord::Migration[8.0]
  def up
    # Activer l'extension pg_trgm
    enable_extension 'pg_trgm'
    puts "Extension pg_trgm activée avec succès"
  rescue ActiveRecord::StatementInvalid => e
    if e.message.include?('already exists')
      puts "Extension pg_trgm déjà activée"
    else
      puts "Erreur lors de l'activation de pg_trgm: #{e.message}"
      puts "L'extension pg_trgm n'est peut-être pas disponible sur votre serveur PostgreSQL"
      raise e
    end
  end

  def down
    disable_extension 'pg_trgm'
  end
end
